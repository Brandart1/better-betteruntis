/// Settings → Notifications: per account on/off (asks for the permission
/// when turned on), which kinds, how many school days ahead, the daily
/// summary with its time, and reminders before tests and homework.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/substitution_planning.dart';
import '../../core/class_register.dart';
import '../../core/notifications.dart';
import '../../core/providers.dart';
import '../../l10n/l10n.dart';
import '../common/large_text.dart';
import '../shell/notification_service.dart';

class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen> {
  bool _asking = false;

  Future<void> _setEnabled(String accountId, bool on) async {
    final prefs = ref.read(notificationPrefsProvider.notifier);
    if (!on) {
      prefs.update(accountId, (s) => s.copyWith(enabled: false));
      return;
    }
    setState(() => _asking = true);
    bool granted;
    try {
      granted = await ref.read(localNotifierProvider).requestPermission();
    } catch (_) {
      granted = false;
    }
    if (!mounted) return;
    setState(() => _asking = false);
    if (!granted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.settingsNotifNotAllowed)),
        );
      return;
    }
    prefs.update(accountId, (s) => s.copyWith(enabled: true));
    // First run: only records what is there now (no notification).
    unawaited(ref.read(notificationServiceProvider).check());
  }

  bool? _exact;

  @override
  void initState() {
    super.initState();
    unawaited(_loadExact());
  }

  Future<void> _loadExact() async {
    bool allowed;
    try {
      allowed = await ref.read(localNotifierProvider).exactTimeAllowed();
    } catch (_) {
      allowed = true;
    }
    if (mounted) setState(() => _exact = allowed);
  }

  Future<void> _pickTime(String accountId, int minute) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
      helpText: context.l10n.settingsNotifTimePickerTitle,
    );
    if (picked == null || !mounted) return;
    ref
        .read(notificationPrefsProvider.notifier)
        .update(
          accountId,
          (c) => c.copyWith(dailyMinute: picked.hour * 60 + picked.minute),
        );
  }

  static String _time(int minute) =>
      '${(minute ~/ 60).toString().padLeft(2, '0')}:'
      '${(minute % 60).toString().padLeft(2, '0')}';

  static String _reminderLabel(AppLocalizations l, int n) =>
      n == 0 ? l.settingsNotifOff : l.settingsNotifReminder(n);

  Widget _reminderTile({
    required AppLocalizations l,
    required Key key,
    required String title,
    required int value,
    required bool enabled,
    required ValueChanged<int> onChanged,
  }) => ListTile(
    key: key,
    enabled: enabled,
    title: Text(title),
    subtitle: Text(_reminderLabel(l, value)),
    trailing: DropdownButton<int>(
      value: value,
      onChanged: enabled
          ? (v) {
              if (v != null) onChanged(v);
            }
          : null,
      items: [
        for (var i = 0; i <= NotificationSettings.maxReminderDays; i++)
          DropdownMenuItem(
            value: i,
            child: Text(i == 0 ? l.settingsNotifOff : '$i'),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(activeAccountProvider).value;
    final theme = Theme.of(context);
    final l = context.l10n;
    final background = ref.watch(backgroundChecksSupportedProvider);
    if (account == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.settingsNotifications)),
        body: Center(child: Text(l.settingsNotifNoAccount)),
      );
    }
    final s = ref.watch(
      notificationPrefsProvider.select((p) => p.of(account.id)),
    );
    final prefs = ref.read(notificationPrefsProvider.notifier);
    final how = kIsWeb
        ? l.settingsNotifHowWeb
        : background && defaultTargetPlatform == TargetPlatform.iOS
        ? l.settingsNotifHowIos
        : background
        ? l.settingsNotifHowAndroid
        : l.settingsNotifHowForeground;
    final daily = s.enabled && !account.anonymous;
    final summaryNote = kIsWeb ? l.settingsNotifSummaryWebNote : null;

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsNotifications)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              l.settingsNotifForAccount(account.label),
              style: theme.textTheme.titleSmall,
            ),
          ),
          AdaptiveSwitchTile(
            key: const ValueKey('notifications-enabled'),
            title: Text(l.settingsNotifEnabled),
            subtitle: Text(l.settingsNotifEnabledHint),
            value: s.enabled,
            onChanged: _asking ? null : (v) => _setEnabled(account.id, v),
          ),
          AdaptiveSwitchTile(
            key: const ValueKey('notifications-timetable'),
            title: Text(l.settingsNotifTimetable),
            subtitle: Text(l.settingsNotifTimetableHint),
            value: s.timetable,
            onChanged: s.enabled
                ? (v) =>
                      prefs.update(account.id, (c) => c.copyWith(timetable: v))
                : null,
          ),
          AdaptiveSwitchTile(
            key: const ValueKey('notifications-messages'),
            title: Text(l.settingsNotifMessages),
            subtitle: Text(l.settingsNotifMessagesHint),
            value: s.messages,
            onChanged: s.enabled && !account.anonymous
                ? (v) =>
                      prefs.update(account.id, (c) => c.copyWith(messages: v))
                : null,
          ),
          if (hasClassRegister(account) &&
              (ref
                      .watch(substitutionAvailabilityProvider)
                      .value
                      ?.substitutionRequests ??
                  false))
            AdaptiveSwitchTile(
              key: const ValueKey('notifications-substitution-requests'),
              title: const Text('Substitution requests'),
              subtitle: const Text('Requests to cover a colleague\'s lesson'),
              value: s.substitutionRequests,
              onChanged: s.enabled
                  ? (v) => prefs.update(
                      account.id,
                      (c) => c.copyWith(substitutionRequests: v),
                    )
                  : null,
            ),
          ListTile(
            key: const ValueKey('notifications-days'),
            enabled: s.enabled && s.timetable,
            title: Text(l.settingsNotifDaysAhead),
            subtitle: Text(l.settingsNotifDaysAheadValue(s.daysAhead)),
            trailing: DropdownButton<int>(
              value: s.daysAhead,
              onChanged: s.enabled && s.timetable
                  ? (v) {
                      if (v != null) {
                        prefs.update(
                          account.id,
                          (c) => c.copyWith(daysAhead: v),
                        );
                      }
                    }
                  : null,
              items: [
                for (var i = 0; i <= NotificationSettings.maxDaysAhead; i++)
                  DropdownMenuItem(value: i, child: Text('$i')),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              l.settingsNotifEveryDay,
              style: theme.textTheme.titleSmall,
            ),
          ),
          AdaptiveSwitchTile(
            key: const ValueKey('notifications-daily-summary'),
            title: Text(l.settingsNotifDailySummary),
            subtitle: Text(
              '${l.settingsNotifDailySummaryHint(_time(s.dailyMinute))}'
              '${summaryNote == null ? '' : ' $summaryNote'}',
            ),
            value: s.dailySummary,
            onChanged: daily
                ? (v) => prefs.update(
                    account.id,
                    (c) => c.copyWith(dailySummary: v),
                  )
                : null,
          ),
          ListTile(
            key: const ValueKey('notifications-daily-time'),
            enabled: daily,
            leading: const Icon(Icons.schedule),
            title: Text(l.settingsNotifTime),
            subtitle: Text(l.settingsNotifTimeHint),
            trailing: Text(
              _time(s.dailyMinute),
              style: theme.textTheme.titleMedium,
            ),
            onTap: daily ? () => _pickTime(account.id, s.dailyMinute) : null,
          ),
          _reminderTile(
            key: const ValueKey('notifications-exam-reminder'),
            l: l,
            title: l.settingsNotifTests,
            value: s.examReminderDays,
            enabled: daily,
            onChanged: (v) => prefs.update(
              account.id,
              (c) => c.copyWith(examReminderDays: v),
            ),
          ),
          _reminderTile(
            key: const ValueKey('notifications-homework-reminder'),
            l: l,
            title: l.settingsNotifHomework,
            value: s.homeworkReminderDays,
            enabled: daily,
            onChanged: (v) => prefs.update(
              account.id,
              (c) => c.copyWith(homeworkReminderDays: v),
            ),
          ),
          if (_exact == false && s.hasDaily)
            ListTile(
              key: const ValueKey('notifications-exact-time'),
              leading: const Icon(Icons.alarm),
              title: Text(l.settingsNotifExactTime),
              subtitle: Text(l.settingsNotifExactTimeHint),
              trailing: const Icon(Icons.open_in_new),
              onTap: () async {
                try {
                  await ref.read(localNotifierProvider).requestExactTime();
                } catch (_) {}
                await _loadExact();
                // Scheduled again with the new mode.
                unawaited(ref.read(notificationServiceProvider).check());
              },
            ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              '$how\n\n${l.settingsNotifPrivacy}',
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
