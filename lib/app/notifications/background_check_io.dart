/// Background check while the app is closed: a periodic task of the
/// workmanager package that runs the same [ChangeChecker] as the app, in a
/// background isolate, with the stored credentials.
///
/// - Android: a WorkManager periodic task, woken every 15 minutes (later in
///   Doze / battery saver).
/// - iOS: a BGTaskScheduler app refresh task (BGAppRefreshTask). Its id is
///   listed in ios/Runner/Info.plist (BGTaskSchedulerPermittedIdentifiers)
///   and registered in ios/Runner/AppDelegate.swift. iOS decides when (and
///   whether) it runs: at the earliest 15 minutes after the last one,
///   usually rarer, depending on how often the app is used; never after the
///   app was swiped away or with Background App Refresh off. It also gives
///   the task only about 30 seconds, see [backgroundCheckTimeoutFor].
///   Account secrets are in the keychain as "when unlocked" (the
///   flutter_secure_storage default), so a run while the phone is locked
///   can't log in; it fails quietly and the next run tries again.
library;

import 'dart:async';
import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import '../../api/untis_api_impl.dart';
import '../../core/change_sources.dart';
import '../../core/daily_notifications.dart';
import '../../core/lesson_notes.dart';
import '../../core/notifications.dart';
import '../../data/substitution_planning_repository_impl.dart';
import '../../data/account_repository_impl.dart';
import '../../data/db/database.dart';
import '../../data/info_center_repository_impl.dart';
import '../../data/timetable_repository_impl.dart';
import '../../dev/fake_accounts.dart';
import '../platform/platform_services.dart';
import '../routing_api.dart';
import 'local_notifiers.dart';

/// Unique WorkManager name of the periodic check on Android.
const backgroundCheckName = 'bbu-change-check';

/// BGTaskScheduler id of the periodic check on iOS. Must match
/// BGTaskSchedulerPermittedIdentifiers in ios/Runner/Info.plist and the
/// registration in ios/Runner/AppDelegate.swift (a test checks both). A
/// fixed string, not derived from the bundle id, because AltStore /
/// SideStore change the bundle id when they sign the app.
const iosBackgroundTaskId =
    'io.github.brandart1.betterBetteruntis.change-check';

/// How often the task is woken at most (Android: WorkManager may delay it,
/// e.g. in Doze; 15 minutes is the minimum it allows. iOS: the earliest
/// start of the next run, see AppDelegate.swift). Outside school hours most
/// wake-ups skip the check, see [backgroundMinIntervalAt].
const backgroundCheckInterval = Duration(minutes: 15);

/// Whether [platform] (not the web) has the background check.
bool backgroundChecksSupportedOn(TargetPlatform platform, {bool web = false}) =>
    !web &&
    (platform == TargetPlatform.android || platform == TargetPlatform.iOS);

bool get backgroundChecksSupported =>
    backgroundChecksSupportedOn(defaultTargetPlatform, web: kIsWeb);

/// The task id on [platform] (the unique name passed to workmanager).
String backgroundTaskIdFor(TargetPlatform platform) =>
    platform == TargetPlatform.iOS ? iosBackgroundTaskId : backgroundCheckName;

/// How long one background check may take. iOS gives an app refresh task
/// about 30 seconds in all (starting the Flutter engine included) and
/// throttles apps that overrun, so it stops well before; Android allows
/// up to 10 minutes per run.
Duration backgroundCheckTimeoutFor(TargetPlatform platform) =>
    platform == TargetPlatform.iOS
    ? const Duration(seconds: 20)
    : const Duration(minutes: 8);

Future<void>? _initialized;

Future<void> _ensureInitialized() =>
    _initialized ??= Workmanager().initialize(notificationCallbackDispatcher);

/// Schedules ([enabled]) or cancels the periodic check. No-op where
/// [backgroundChecksSupported] is false. Never throws.
Future<void> scheduleBackgroundChecks({required bool enabled}) async {
  if (!backgroundChecksSupported) return;
  final platform = defaultTargetPlatform;
  final id = backgroundTaskIdFor(platform);
  try {
    await _ensureInitialized();
    if (enabled) {
      await Workmanager().registerPeriodicTask(
        id,
        id,
        frequency: backgroundCheckInterval,
        // iOS: the app checks on start / resume anyway, so the first
        // background run can wait (registration happens on every start).
        // Android: keep WorkManager's schedule as it is.
        initialDelay: platform == TargetPlatform.iOS
            ? backgroundCheckInterval
            : null,
        constraints: Constraints(networkType: NetworkType.connected),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
      );
    } else {
      await Workmanager().cancelByUniqueName(id);
    }
  } catch (e) {
    debugPrint('Background check scheduling failed: $e');
  }
}

/// Entry point of the background isolate.
@pragma('vm:entry-point')
void notificationCallbackDispatcher() {
  Workmanager().executeTask((task, input) async {
    try {
      await runBackgroundCheck();
    } catch (e) {
      debugPrint('Background check failed: $e');
    }
    // Always "success": a failed check is simply retried next period.
    return true;
  });
}

/// Builds the data layer like main.dart (same database, secrets, settings)
/// and runs one check over all accounts with notifications on.
Future<void> runBackgroundCheck() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  final settings = await openSettingsStore();
  final prefs = NotificationPrefs.fromJson(
    await settings.read(NotificationPrefs.storeKey),
  );
  if (!prefs.anyEnabled) return;

  final api = RoutingUntisApi(
    real: UntisApiImpl(
      isIos: defaultTargetPlatform == TargetPlatform.iOS,
      interceptors: platformInterceptors(),
    ),
    demo: FakeUntisApi(),
  );
  final db = AppDatabase.open();
  try {
    final accounts = AccountRepositoryImpl(db, createSecretStore());
    final timetables = TimetableRepositoryImpl(
      api: api,
      db: db,
      accounts: accounts,
    );
    final info = InfoCenterRepositoryImpl(api: api, db: db, accounts: accounts);
    final checker = ChangeChecker(
      sources: defaultChangeSources(
        timetables: timetables,
        info: info,
        substitution: SubstitutionPlanningRepositoryImpl(
          api: api,
          accounts: accounts,
          timetables: timetables,
        ),
      ),
      daily: RepositoryDailyPlanner(
        timetables: timetables,
        info: info,
        notes: () async => LessonNotesNotifier.decode(
          await settings.read(LessonNotesNotifier.storeKey),
        ),
      ),
      stateStore: createNotificationStateStore(),
      notifier: PluginLocalNotifier(),
    );
    final list = await accounts.watchAccounts().first;
    final schoolDays = await knownSchoolWeekdays(timetables, [
      for (final a in list)
        if (prefs.of(a.id).enabled) a,
    ]);
    await checker
        .run(
          list,
          prefs,
          minInterval: backgroundMinIntervalAt(
            DateTime.now(),
            prefs,
            schoolDays: schoolDays,
          ),
        )
        .timeout(backgroundCheckTimeoutFor(defaultTargetPlatform));
    await timetables.dispose();
  } finally {
    await db.close();
  }
}
