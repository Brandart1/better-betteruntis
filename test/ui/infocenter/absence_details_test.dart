import 'package:better_betteruntis/core/info.dart';
import 'package:better_betteruntis/core/interfaces.dart';
import 'package:better_betteruntis/core/models.dart';
import 'package:better_betteruntis/dev/fake_info.dart';
import 'package:better_betteruntis/l10n/l10n.dart';
import 'package:better_betteruntis/ui/infocenter/absence_lessons.dart';
import 'package:better_betteruntis/ui/infocenter/absences_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/accounts.dart';
import '../../helpers/periods.dart';

Period lesson(int n, {bool cancelled = false}) => testPeriod(
  id: n,
  start: DateTime(2026, 11, 13, 7 + n),
  flags: {if (cancelled) PeriodFlag.cancelled},
);

final now = DateTime(2026, 11, 12, 17);
final absence = AbsenceItem(
  id: 264305,
  start: DateTime(2026, 11, 13, 7, 55),
  end: DateTime(2026, 11, 13, 17, 55),
  excused: true,
  reason: 'krank (EZB)',
  excuseStatus: 'entschuldigt',
);

AbsenceRecord record({
  bool canEdit = true,
  bool canDelete = true,
  String by = 'parent',
}) => AbsenceRecord(
  id: absence.id,
  start: absence.start,
  end: absence.end,
  canEdit: canEdit,
  canDelete: canDelete,
  createdUser: by,
  updatedUser: by,
  created: DateTime(2026, 11, 12, 16, 1),
);

void main() {
  late FakeInfoCenterRepository repo;
  late bool? result;
  late List<Period>? lessons;
  late bool fromTimetable;
  late List<String> pushed;

  setUp(() {
    repo = FakeInfoCenterRepository();
    repo.absenceItems = [absence];
    result = null;
    lessons = null;
    fromTimetable = false;
    pushed = [];
  });

  Future<void> open(WidgetTester tester, Account account) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async => result = await showAbsenceDetails(
                  context,
                  account,
                  absence,
                  now,
                  showAllAbsences: fromTimetable,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/info/absences',
          builder: (_, _) {
            pushed.add('/info/absences');
            return const Scaffold(body: Text('absences screen'));
          },
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          infoCenterRepositoryProvider.overrideWithValue(repo),
          absenceLessonsProvider.overrideWith((ref, q) => lessons),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  test('describeAbsenceUser: you, another parent, a teacher', () {
    final a = parentAccount();
    expect(describeAbsenceUser(englishL10n, 'Parent', a), 'You');
    expect(
      describeAbsenceUser(englishL10n, 'mum@example.com', a),
      'Parent (mum@example.com)',
    );
    expect(describeAbsenceUser(englishL10n, 'Fch', a), 'Teacher (Fch)');
    expect(describeAbsenceUser(englishL10n, ' ', a), isNull);
  });

  testWidgets('parent: shows who entered it and deletes after confirming', (
    tester,
  ) async {
    repo.records = {absence.id: record()};
    await open(tester, parentAccount());
    expect(find.text('krank (EZB)'), findsOneWidget);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.textContaining('You · 12 Nov 2026'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('absence-delete')));
    await tester.pumpAndSettle();
    expect(find.text('Delete this absence?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('absence-delete-confirm')));
    await tester.pumpAndSettle();
    expect(repo.deleted, [absence.id]);
    expect(result, isTrue);
    expect(find.byKey(const ValueKey('absence-details')), findsNothing);
  });

  testWidgets('cancel keeps the absence', (tester) async {
    repo.records = {absence.id: record()};
    await open(tester, parentAccount());
    await tester.tap(find.byKey(const ValueKey('absence-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repo.deleted, isEmpty);
    expect(find.byKey(const ValueKey('absence-details')), findsOneWidget);
  });

  testWidgets('teacher entry: no delete, says why', (tester) async {
    repo.records = {absence.id: record(canEdit: false, by: 'Fch')};
    await open(tester, parentAccount());
    expect(find.textContaining('Teacher (Fch)'), findsOneWidget);
    expect(find.byKey(const ValueKey('absence-delete')), findsNothing);
    expect(find.textContaining("doesn't let you change"), findsOneWidget);
  });

  testWidgets('hidden unless the school allows deleting', (tester) async {
    repo.records = {absence.id: record(canDelete: false)};
    await open(tester, parentAccount());
    expect(find.byKey(const ValueKey('absence-record')), findsOneWidget);
    expect(find.byKey(const ValueKey('absence-delete')), findsNothing);
  });

  testWidgets('delete failure is shown in the sheet', (tester) async {
    repo.records = {absence.id: record()};
    repo.deleteError = const UntisException(-1, 'Too late');
    await open(tester, parentAccount());
    await tester.tap(find.byKey(const ValueKey('absence-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('absence-delete-confirm')));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't delete: Too late"), findsOneWidget);
    expect(find.byKey(const ValueKey('absence-details')), findsOneWidget);
  });

  testWidgets('record lookup failing still shows the details', (tester) async {
    repo.recordError = const UntisException(0, 'offline');
    await open(tester, parentAccount());
    expect(find.text('krank (EZB)'), findsOneWidget);
    expect(find.textContaining("Couldn't load who entered"), findsOneWidget);
  });

  testWidgets('pupil with rights: looks the record up and may delete', (
    tester,
  ) async {
    repo.rights = const AbsenceRights(canReport: true, canDelete: true);
    repo.records = {absence.id: record(by: 'pupil')};
    await open(tester, pupilAccount());
    expect(find.byKey(const ValueKey('absence-delete')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('absence-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('absence-delete-confirm')));
    await tester.pumpAndSettle();
    expect(repo.deleted, [absence.id]);
    expect(result, isTrue);
  });

  testWidgets('pupil: no delete without canEdit or without canDelete', (
    tester,
  ) async {
    repo.rights = const AbsenceRights(canReport: true, canDelete: true);
    repo.records = {absence.id: record(canEdit: false)};
    await open(tester, pupilAccount());
    expect(find.byKey(const ValueKey('absence-record')), findsOneWidget);
    expect(find.byKey(const ValueKey('absence-delete')), findsNothing);
  });

  testWidgets('pupil whose school says no: nothing is looked up', (
    tester,
  ) async {
    repo.records = {absence.id: record()};
    await open(tester, pupilAccount());
    expect(find.byKey(const ValueKey('absence-record')), findsNothing);
    expect(find.byKey(const ValueKey('absence-delete')), findsNothing);
  });

  testWidgets('shows how many lessons were missed (plural)', (tester) async {
    // Absence 7:55-17:55: lessons at 8:00, 9:00, 10:00 are all inside;
    // a cancelled one does not count.
    lessons = [lesson(1), lesson(2), lesson(3), lesson(4, cancelled: true)];
    await open(tester, parentAccount());
    final row = find.byKey(const ValueKey('absence-missed-lessons'));
    expect(row, findsOneWidget);
    expect(
      find.descendant(of: row, matching: find.text('3 lessons')),
      findsOneWidget,
    );
  });

  testWidgets('singular for one lesson', (tester) async {
    lessons = [lesson(1)];
    await open(tester, parentAccount());
    expect(find.text('1 lesson'), findsOneWidget);
  });

  testWidgets('no missed-lessons row when the timetable is unavailable', (
    tester,
  ) async {
    lessons = null;
    await open(tester, parentAccount());
    expect(find.byKey(const ValueKey('absence-missed-lessons')), findsNothing);
    expect(find.text('Duration'), findsOneWidget);
  });

  testWidgets('"All absences" only from the timetable, and it navigates', (
    tester,
  ) async {
    await open(tester, parentAccount());
    expect(find.byKey(const ValueKey('absence-all')), findsNothing);
  });

  testWidgets('"All absences" closes the sheet and opens the list', (
    tester,
  ) async {
    fromTimetable = true;
    await open(tester, parentAccount());
    await tester.tap(find.byKey(const ValueKey('absence-all')));
    await tester.pumpAndSettle();
    expect(pushed, ['/info/absences']);
    expect(find.text('absences screen'), findsOneWidget);
    expect(find.byKey(const ValueKey('absence-details')), findsNothing);
    expect(result, isFalse);
  });
}
