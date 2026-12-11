import 'package:better_betteruntis/app/app_update.dart';
import 'package:better_betteruntis/core/build_channel.dart';
import 'package:better_betteruntis/core/drawer_menu.dart';
import 'package:better_betteruntis/core/info.dart';
import 'package:better_betteruntis/core/interfaces.dart';
import 'package:better_betteruntis/core/models.dart';
import 'package:better_betteruntis/core/providers.dart';
import 'package:better_betteruntis/core/settings.dart';
import 'package:better_betteruntis/core/substitution_planning.dart';
import 'package:better_betteruntis/dev/fake_accounts.dart';
import 'package:better_betteruntis/dev/fake_info.dart';
import 'package:better_betteruntis/ui/shell/app_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/accounts.dart';
import '../../helpers/router.dart';
import '../../helpers/teacher_fixtures.dart';
import '../../helpers/viewport.dart';

void main() {
  late MemorySettingsStore store;
  late FakeInfoCenterRepository repo;

  setUp(() {
    store = MemorySettingsStore();
    repo = FakeInfoCenterRepository();
  });

  Finder key(String k) => find.byKey(ValueKey(k));
  Finder entry(String id) => key('drawer-$id');
  Finder inMore(String id) =>
      find.descendant(of: key('drawer-more-items'), matching: entry(id));

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> pump(
    WidgetTester tester, {
    Account? acct,
    bool web = false,
    SubstitutionAvailability substitution = SubstitutionAvailability.none,
  }) async {
    // Tall enough that the whole (lazily built) drawer list exists.
    setViewport(tester, const Size(800, 2400));
    final router = stubRouter(
      home: Scaffold(
        appBar: AppBar(title: const Text('home')),
        drawer: const AppDrawer(),
      ),
      stubs: const [
        'settings',
        'whats-new',
        'accessibility',
        'info/messages',
        'info/office-hours',
        'debug',
        'exams',
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsStoreProvider.overrideWithValue(store),
          isWebProvider.overrideWithValue(web),
          substitutionAvailabilityProvider.overrideWith(
            (ref) async => substitution,
          ),
          infoCenterRepositoryProvider.overrideWithValue(repo),
          appVersionProvider.overrideWith(
            (ref) async => const AppVersion('0.5.18', '218'),
          ),
          accountRepositoryProvider.overrideWithValue(
            InMemoryAccountRepository(initial: [acct ?? demoAccountWith()]),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
  }

  testWidgets('defaults: Accessibility and What\'s new under "More"', (
    tester,
  ) async {
    await pump(tester);
    for (final id in [
      'timetable',
      'info-messages',
      'info-homework',
      'info-exams',
      'info-absences',
      'info-office-hours',
      'browse',
      'calendar',
      'sync',
      'accounts',
      'settings',
    ]) {
      expect(entry(id), findsOneWidget, reason: id);
    }
    expect(entry('get-app'), findsNothing);
    expect(entry('accessibility'), findsNothing);
    expect(entry('whats-new'), findsNothing);
    expect(find.text('Info center'), findsNothing);

    await tap(tester, key('drawer-more'));
    expect(inMore('accessibility'), findsOneWidget);
    expect(inMore('whats-new'), findsOneWidget);
    expect(inMore('settings'), findsNothing);

    await tap(tester, entry('whats-new'));
    expect(find.text('page whats-new'), findsOneWidget);
  });

  testWidgets('entries open their screen', (tester) async {
    await pump(tester);
    await tap(tester, entry('info-messages'));
    expect(find.text('page info/messages'), findsOneWidget);
  });

  testWidgets('hiding an entry moves it under "More" and persists', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, key('drawer-edit'));
    expect(key('drawer-edit-done'), findsOneWidget);
    expect(key('drawer-edit'), findsNothing);
    // Edit mode lists every available entry, hidden ones too.
    expect(key('drawer-edit-whats-new'), findsOneWidget);
    expect(key('drawer-edit-get-app'), findsNothing);

    await tap(tester, key('drawer-toggle-browse'));
    await tap(tester, key('drawer-edit-done'));
    expect(entry('browse'), findsNothing);
    await tap(tester, key('drawer-more'));
    expect(inMore('browse'), findsOneWidget);

    final stored = DrawerMenuPrefs.fromJson(
      store.values[DrawerMenuNotifier.storeKey],
    );
    expect(stored.visible, {'browse': false});

    // A new start reads it back.
    await tester.pumpWidget(const SizedBox());
    await pump(tester);
    expect(entry('browse'), findsNothing);
  });

  testWidgets('Settings can be hidden and brought back', (tester) async {
    await pump(tester);
    await tap(tester, key('drawer-edit'));
    await tap(tester, key('drawer-toggle-settings'));
    await tap(tester, key('drawer-edit-done'));
    expect(entry('settings'), findsNothing);
    await tap(tester, key('drawer-more'));
    expect(inMore('settings'), findsOneWidget);

    await tap(tester, key('drawer-edit'));
    // Taps in edit mode don't navigate, they toggle.
    await tap(tester, find.text('Settings'));
    expect(find.text('page settings'), findsNothing);
    await tap(tester, key('drawer-edit-done'));
    expect(entry('settings'), findsOneWidget);
    expect(inMore('settings'), findsNothing);
  });

  testWidgets('nothing hidden: no "More"', (tester) async {
    await pump(tester);
    await tap(tester, key('drawer-edit'));
    await tap(tester, key('drawer-toggle-accessibility'));
    await tap(tester, key('drawer-toggle-whats-new'));
    await tap(tester, key('drawer-edit-done'));
    expect(key('drawer-more'), findsNothing);
    expect(entry('accessibility'), findsOneWidget);
    expect(entry('whats-new'), findsOneWidget);
    // The pencil then has a row of its own.
    expect(
      find.descendant(of: key('drawer-edit'), matching: find.text('Edit menu')),
      findsOneWidget,
    );
    await tap(tester, key('drawer-edit'));
    expect(key('drawer-edit-done'), findsOneWidget);
  });

  testWidgets('the pencil is a button beside "More", not by the accounts', (
    tester,
  ) async {
    await pump(tester);
    expect(
      find.descendant(of: key('drawer-more'), matching: key('drawer-edit')),
      findsNothing,
    );
    final more = tester.getRect(key('drawer-more'));
    final pencil = tester.getRect(key('drawer-edit'));
    expect(pencil.center.dy, closeTo(more.center.dy, 1));
    expect(pencil.left, greaterThanOrEqualTo(more.right));
    // The pencil opens edit mode; the rest of the row opens "More".
    await tap(tester, key('drawer-edit'));
    expect(key('drawer-edit-list'), findsOneWidget);
    await tap(tester, key('drawer-edit-done'));
    expect(key('drawer-more-items'), findsNothing);
    await tap(tester, find.text('More'));
    expect(key('drawer-more-items'), findsOneWidget);
  });

  testWidgets('reordering is stored', (tester) async {
    await pump(tester);
    await tap(tester, key('drawer-edit'));
    final handle = find.descendant(
      of: key('drawer-edit-settings'),
      matching: find.byIcon(Icons.drag_handle),
    );
    final top = tester.getTopLeft(key('drawer-edit-timetable')).dy;
    final start = tester.getCenter(handle);
    final gesture = await tester.startGesture(start);
    await tester.pump();
    // In steps, so the list follows the drag.
    const steps = 20;
    for (var i = 1; i <= steps; i++) {
      await gesture.moveTo(
        Offset(start.dx, start.dy + (top - start.dy) * i / steps),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(milliseconds: 500));
    await gesture.up();
    await tester.pumpAndSettle();

    final stored = DrawerMenuPrefs.fromJson(
      store.values[DrawerMenuNotifier.storeKey],
    );
    expect(stored.order.first, 'settings');
    await tap(tester, key('drawer-edit-done'));
    expect(
      tester.getTopLeft(entry('settings')).dy,
      lessThan(tester.getTopLeft(entry('timetable')).dy),
    );
  });

  testWidgets('office hours: not offered when the right is missing', (
    tester,
  ) async {
    await pump(tester, acct: demoAccountWith(rights: {'R_MY_ABSENCES'}));
    expect(entry('info-office-hours'), findsNothing);
    expect(entry('info-absences'), findsOneWidget);
    await tap(tester, key('drawer-edit'));
    expect(key('drawer-edit-info-office-hours'), findsNothing);
  });

  testWidgets('office hours: offered when the right is there', (tester) async {
    await pump(tester, acct: demoAccountWith(rights: {'R_OFFICEHOURS'}));
    expect(entry('info-office-hours'), findsOneWidget);
    expect(entry('info-absences'), findsNothing);
    await tap(tester, key('drawer-edit'));
    expect(key('drawer-edit-info-office-hours'), findsOneWidget);
  });

  testWidgets('office hours, rights unknown: only when they load', (
    tester,
  ) async {
    repo
      ..hasCache = false
      ..error = const UntisException(UntisException.noRight, 'no right')
      ..failing = {FakeInfoKind.officeHours};
    await pump(tester);
    expect(entry('info-office-hours'), findsNothing);
    expect(entry('info-homework'), findsOneWidget);
  });

  testWidgets('office hours, rights unknown, loaded: offered', (tester) async {
    await pump(tester);
    expect(entry('info-office-hours'), findsOneWidget);
  });

  testWidgets('anonymous accounts: only the messages of the info screens', (
    tester,
  ) async {
    await pump(tester, acct: demoAccountWith(anonymous: true));
    expect(entry('info-messages'), findsOneWidget);
    for (final id in ['homework', 'exams', 'absences', 'office-hours']) {
      expect(entry('info-$id'), findsNothing, reason: id);
    }
  });

  testWidgets('debug entry and version stay outside the editable list', (
    tester,
  ) async {
    await pump(tester);
    expect(
      find.text('Debug: raw API data'),
      debugToolsEnabled ? findsOneWidget : findsNothing,
    );
    expect(key('app-version'), findsOneWidget);
    await tap(tester, key('drawer-edit'));
    // Not among the entries to choose from.
    expect(find.text('Debug: raw API data'), findsNothing);
    await tap(tester, key('drawer-edit-done'));
    expect(
      find.text('Debug: raw API data'),
      debugToolsEnabled ? findsOneWidget : findsNothing,
    );
  });

  const teacherIds = [
    'classreg',
    'exams',
    'class-lead',
    'excuses',
    'substitution-requests',
    'teacher-absences',
    'book-room',
  ];

  testWidgets('teacher entries: not offered to pupils', (tester) async {
    await pump(
      tester,
      substitution: const SubstitutionAvailability(
        teacherAbsences: true,
        substitutionRequests: true,
      ),
    );
    await tap(tester, key('drawer-edit'));
    for (final id in teacherIds) {
      expect(entry(id), findsNothing, reason: id);
      expect(key('drawer-edit-$id'), findsNothing, reason: id);
    }
  });

  testWidgets('teacher entries: after "My timetable", in order, hidable', (
    tester,
  ) async {
    await pump(
      tester,
      acct: teacherAccount(leadsClasses: const [1]),
      substitution: const SubstitutionAvailability(
        teacherAbsences: true,
        substitutionRequests: true,
      ),
    );
    double y(String id) => tester.getTopLeft(entry(id)).dy;
    var last = y('timetable');
    for (final id in [...teacherIds, 'info-messages']) {
      expect(entry(id), findsOneWidget, reason: id);
      expect(y(id), greaterThan(last), reason: id);
      last = y(id);
    }

    await tap(tester, key('drawer-edit'));
    await tap(tester, key('drawer-toggle-exams'));
    await tap(tester, key('drawer-edit-done'));
    expect(entry('exams'), findsNothing);
    await tap(tester, key('drawer-more'));
    expect(inMore('exams'), findsOneWidget);
    await tap(tester, entry('exams'));
    expect(find.text('page exams'), findsOneWidget);
  });

  testWidgets('teacher entries: class and substitution ones only if offered', (
    tester,
  ) async {
    await pump(tester, acct: teacherAccount());
    for (final id in ['classreg', 'exams', 'excuses', 'book-room']) {
      expect(entry(id), findsOneWidget, reason: id);
    }
    for (final id in [
      'class-lead',
      'substitution-requests',
      'teacher-absences',
    ]) {
      expect(entry(id), findsNothing, reason: id);
    }
  });

  group('DrawerMenuPrefs', () {
    test('new entries go after their registry predecessor', () {
      const p = DrawerMenuPrefs(order: ['c', 'a']);
      expect(p.arrange(['a', 'b', 'c', 'd']), ['c', 'd', 'a', 'b']);
      expect(p.arrange(['x', 'a', 'c']), ['x', 'c', 'a']);
    });

    test('visibility: the user\'s choice, else the default', () {
      const p = DrawerMenuPrefs(visible: {'a': false});
      expect(p.isVisible('a', byDefault: true), isFalse);
      expect(p.isVisible('b', byDefault: true), isTrue);
      expect(p.isVisible('c', byDefault: false), isFalse);
    });

    test('JSON round trip; junk ignored', () {
      const p = DrawerMenuPrefs(order: ['a'], visible: {'b': true});
      final back = DrawerMenuPrefs.fromJson(p.toJson());
      expect(back.order, ['a']);
      expect(back.visible, {'b': true});
      expect(DrawerMenuPrefs.fromJson('junk').order, isEmpty);
    });
  });
}
