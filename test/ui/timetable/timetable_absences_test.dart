import 'package:better_betteruntis/core/info.dart';
import 'package:better_betteruntis/core/models.dart';
import 'package:better_betteruntis/core/providers.dart';
import 'package:better_betteruntis/core/settings.dart';
import 'package:better_betteruntis/calendar/device_calendar.dart';
import 'package:better_betteruntis/dev/fake_accounts.dart';
import 'package:better_betteruntis/dev/fake_info.dart';
import 'package:better_betteruntis/dev/fake_timetable.dart';
import 'package:better_betteruntis/ui/infocenter/absences_tab.dart'
    show AbsenceDetailsSheet;
import 'package:better_betteruntis/ui/infocenter/info_providers.dart';
import 'package:better_betteruntis/ui/shell/app.dart' show monochromeScheme;
import 'package:better_betteruntis/ui/timetable/lesson_card.dart';
import 'package:better_betteruntis/ui/timetable/lesson_details_sheet.dart';
import 'package:better_betteruntis/ui/timetable/lesson_layout.dart';
import 'package:better_betteruntis/ui/timetable/timetable_absences.dart';
import 'package:better_betteruntis/ui/timetable/timetable_canvas.dart';
import 'package:better_betteruntis/ui/timetable/timetable_screen.dart';
import 'package:better_betteruntis/ui/timetable/timetable_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/viewport.dart';

import '../../calendar/fake_device_calendar.dart';

Account _student({
  bool anonymous = false,
  ElementType type = ElementType.student,
  Set<String> rights = const {},
  List<AccountChild> children = const [],
  int? selectedChildId,
  int elementId = 1001,
}) => Account(
  id: 'acc',
  school: demoAccount().school,
  username: 'u',
  anonymous: anonymous,
  displayName: 'Student',
  elementType: type,
  elementId: elementId,
  rights: rights,
  children: children,
  selectedChildId: selectedChildId,
);

AbsenceItem _abs(
  int id,
  DateTime start,
  DateTime end, {
  String reason = '',
  bool excused = false,
  String text = '',
  String status = '',
}) => AbsenceItem(
  id: id,
  start: start,
  end: end,
  excused: excused,
  reason: reason,
  text: text,
  excuseStatus: status,
);

Period _period(int id, DateTime day, {int hour = 8}) => Period(
  id: id,
  lessonId: id,
  start: DateTime(day.year, day.month, day.day, hour),
  end: DateTime(day.year, day.month, day.day, hour, 50),
  elements: const [
    ElementRef(type: ElementType.subject, id: 1, orgId: 1, inlineName: 'M'),
  ],
  flags: const {PeriodFlag.regular},
);

void main() {
  final mon = DateTime(2026, 11, 16);

  group('spans', () {
    test('within one day', () {
      final a = _abs(
        1,
        DateTime(2026, 11, 16, 8),
        DateTime(2026, 11, 16, 9, 30),
      );
      final s = absenceSpansOn([a], mon).single;
      expect(s.startMinute, 480);
      expect(s.endMinute, 570);
      expect(absenceSpansOn([a], addDays(mon, 1)), isEmpty);
      expect(absenceSpansOn([a], addDays(mon, -1)), isEmpty);
    });

    test('multi-day absence is clipped to the day', () {
      final a = _abs(1, DateTime(2026, 11, 16, 10), DateTime(2026, 11, 18, 12));
      final first = absenceSpansOn([a], mon).single;
      expect((first.startMinute, first.endMinute), (600, 1440));
      final mid = absenceSpansOn([a], addDays(mon, 1)).single;
      expect((mid.startMinute, mid.endMinute), (0, 1440));
      final last = absenceSpansOn([a], addDays(mon, 2)).single;
      expect((last.startMinute, last.endMinute), (0, 720));
      expect(absenceSpansOn([a], addDays(mon, 3)), isEmpty);
    });

    test('sorted by start', () {
      final late = _abs(
        1,
        DateTime(2026, 11, 16, 12),
        DateTime(2026, 11, 16, 13),
      );
      final early = _abs(
        2,
        DateTime(2026, 11, 16, 8),
        DateTime(2026, 11, 16, 9),
      );
      final ids = absenceSpansOn([late, early], mon).map((s) => s.absence.id);
      expect(ids, [2, 1]);
    });

    test('covers', () {
      final a = _abs(1, DateTime(2026, 11, 16, 8), DateTime(2026, 11, 16, 9));
      final s = absenceSpansOn([a], mon).single;
      expect(
        s.covers(DateTime(2026, 11, 16, 8, 30), DateTime(2026, 11, 16, 9, 20)),
        isTrue,
      );
      expect(
        s.covers(DateTime(2026, 11, 16, 7), DateTime(2026, 11, 16, 8)),
        isFalse,
      );
      expect(
        s.covers(DateTime(2026, 11, 16, 9), DateTime(2026, 11, 16, 10)),
        isFalse,
      );
    });

    test('absencesDuring', () {
      final a = _abs(1, DateTime(2026, 11, 16, 8), DateTime(2026, 11, 16, 9));
      final b = _abs(2, DateTime(2026, 11, 17, 8), DateTime(2026, 11, 17, 9));
      final got = absencesDuring(
        [a, b],
        DateTime(2026, 11, 16, 8, 30),
        DateTime(2026, 11, 16, 9, 20),
      );
      expect(got.map((x) => x.id), [1]);
      expect(
        absencesDuring(
          [a],
          DateTime(2026, 11, 16, 9),
          DateTime(2026, 11, 16, 10),
        ),
        isEmpty,
      );
    });

    test('absenceLabel', () {
      final t = DateTime(2026, 11, 16, 8);
      expect(absenceLabel(_abs(1, t, t)), 'Absent');
      expect(absenceLabel(_abs(1, t, t, reason: '  ')), 'Absent');
      expect(
        absenceLabel(_abs(1, t, t, reason: 'Illness')),
        'Absent · Illness',
      );
    });
  });

  group('eligibility and query', () {
    test('showsOwnAbsences', () {
      expect(showsOwnAbsences(_student()), isTrue);
      expect(showsOwnAbsences(_student(anonymous: true)), isFalse);
      expect(showsOwnAbsences(_student(type: ElementType.teacher)), isFalse);
      expect(showsOwnAbsences(_student(type: ElementType.klasse)), isFalse);
      expect(
        showsOwnAbsences(
          _student(
            type: ElementType.unknown,
            elementId: 2001,
            children: FakeUntisApi.demoChildren,
          ),
        ),
        isTrue,
      );
      expect(
        showsOwnAbsences(_student(type: ElementType.unknown, elementId: 2001)),
        isFalse,
        reason: 'parent without children',
      );
      expect(showsOwnAbsences(_student(rights: {'R_FOO'})), isFalse);
      expect(
        showsOwnAbsences(_student(rights: {'R_FOO', 'R_MY_ABSENCES'})),
        isTrue,
      );
    });

    test('absenceQueryFor', () {
      final now = DateTime(2026, 11, 18);
      final inYear = absenceQueryFor(_student(), mon, now)!;
      expect(inYear.start, DateTime(2026, 9, 1));
      expect(inYear.end, DateTime(2027, 8, 31));
      // Same query as the Info center's default: one cache entry.
      expect(
        inYear,
        InfoQuery(
          _student(),
          start: DateTime(2026, 9, 1),
          end: DateTime(2027, 8, 31),
        ),
      );

      final outside = DateTime(2025, 3, 3);
      final q = absenceQueryFor(_student(), outside, now)!;
      expect(q.start, outside);
      expect(q.end, DateTime(2025, 3, 9));

      expect(absenceQueryFor(_student(anonymous: true), mon, now), isNull);
    });

    test('InfoQuery differs by selected child', () {
      final a = _student(selectedChildId: 1001);
      final b = _student(selectedChildId: 1002);
      expect(InfoQuery(a), isNot(InfoQuery(b)));
      expect(InfoQuery(a), InfoQuery(_student(selectedChildId: 1001)));
      expect(
        InfoQuery(a).hashCode,
        InfoQuery(_student(selectedChildId: 1001)).hashCode,
      );
    });
  });

  group('canvas', () {
    final absence = _abs(
      5,
      DateTime(2026, 11, 16, 8),
      DateTime(2026, 11, 16, 9),
      reason: 'Illness',
    );

    Future<void> pumpCanvas(
      WidgetTester tester, {
      ValueChanged<AbsenceItem>? onTap,
      List<Period>? monday,
    }) async {
      setViewport(tester, const Size(800, 1200));
      final tue = addDays(mon, 1);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsStoreProvider.overrideWithValue(MemorySettingsStore()),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: TimetableCanvas(
                days: [
                  DayColumnData(
                    mon,
                    layoutDay(monday ?? [_period(1, mon)]),
                    null,
                    absences: absenceSpansOn([absence], mon),
                  ),
                  DayColumnData(tue, layoutDay([_period(2, tue)]), null),
                ],
                names: FakeNameResolver(),
                startMinute: 7 * 60,
                endMinute: 16 * 60,
                timeColumnWidth: 40,
                onAbsenceTap: onTap,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('strip with reason, covered lesson moves aside, tap', (
      tester,
    ) async {
      AbsenceItem? tapped;
      await pumpCanvas(tester, onTap: (a) => tapped = a);
      final strip = find.byKey(const ValueKey('absence-strip-5-1'));
      expect(strip, findsOneWidget);
      expect(
        find.descendant(of: strip, matching: find.text('Absent · Illness')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('absence-strip-5-2')), findsNothing);

      final covered = tester.getRect(find.byKey(const ValueKey('lesson-1')));
      final free = tester.getRect(find.byKey(const ValueKey('lesson-2')));
      expect(covered.width, lessThan(free.width));
      expect(
        covered.left,
        greaterThanOrEqualTo(tester.getRect(strip).right - 0.01),
        reason: 'the card starts right of the strip',
      );
      expect(covered.right, closeTo(covered.left + covered.width, 0.01));

      await tester.tap(strip);
      expect(tapped?.id, 5);
    });

    testWidgets('parallel lessons beside the strip share the rest evenly', (
      tester,
    ) async {
      await pumpCanvas(tester, monday: [_period(1, mon), _period(3, mon)]);
      final strip = tester.getRect(
        find.byKey(const ValueKey('absence-strip-5-1')),
      );
      final a = tester.getRect(find.byKey(const ValueKey('lesson-1')));
      final b = tester.getRect(find.byKey(const ValueKey('lesson-3')));
      expect(a.width, closeTo(b.width, 0.01));
      final (left, right) = a.left < b.left ? (a, b) : (b, a);
      expect(left.left, greaterThanOrEqualTo(strip.right - 0.01));
      expect(right.left, greaterThan(left.right));
    });
  });

  group('details sheet', () {
    final p = _period(1, mon);

    Future<void> pumpSheet(
      WidgetTester tester,
      List<AbsenceItem> a, {
      ValueChanged<AbsenceItem>? onOpenAbsence,
    }) async {
      setViewport(tester, const Size(800, 1600));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsStoreProvider.overrideWithValue(MemorySettingsStore()),
            deviceCalendarProvider.overrideWithValue(FakeDeviceCalendar()),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: LessonDetailsSheet(
                blocks: [
                  LessonBlock([p]),
                ],
                names: FakeNameResolver(),
                absences: a,
                onOpenAbsence: onOpenAbsence,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('absence during the lesson is noted', (tester) async {
      await pumpSheet(tester, [
        _abs(
          7,
          DateTime(2026, 11, 16, 7, 45),
          DateTime(2026, 11, 16, 9),
          reason: 'Illness',
          text: 'Flu',
        ),
      ]);
      final note = find.byKey(const ValueKey('details-absence-7'));
      expect(note, findsOneWidget);
      expect(
        find.descendant(of: note, matching: find.text('Absent · Illness')),
        findsOneWidget,
      );
      expect(find.textContaining('Unexcused'), findsOneWidget);
      expect(find.textContaining('Flu'), findsOneWidget);
    });

    testWidgets('tapping the absence opens it', (tester) async {
      AbsenceItem? opened;
      await pumpSheet(tester, [
        _abs(7, DateTime(2026, 11, 16, 7, 45), DateTime(2026, 11, 16, 9)),
      ], onOpenAbsence: (a) => opened = a);
      await tester.tap(find.byKey(const ValueKey('details-absence-7')));
      expect(opened?.id, 7);
    });

    testWidgets('absence at another time is not', (tester) async {
      await pumpSheet(tester, [
        _abs(7, DateTime(2026, 11, 16, 10), DateTime(2026, 11, 16, 11)),
        _abs(8, DateTime(2026, 11, 17, 8), DateTime(2026, 11, 17, 9)),
      ]);
      expect(find.byKey(const ValueKey('details-absence-7')), findsNothing);
      expect(find.byKey(const ValueKey('details-absence-8')), findsNothing);
    });
  });

  group('timetable screen', () {
    final weekStart = demoShownMonday(DateTime.now());
    final absence = _abs(
      9,
      DateTime(weekStart.year, weekStart.month, weekStart.day, 8),
      DateTime(weekStart.year, weekStart.month, weekStart.day, 10),
      reason: 'Illness',
    );

    Future<void> pumpScreen(
      WidgetTester tester, {
      TimetableTarget? target,
    }) async {
      setViewport(tester, const Size(1000, 1400));
      final info = FakeInfoCenterRepository(absences: [absence]);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            timetableRepositoryProvider.overrideWithValue(
              FakeTimetableRepository(),
            ),
            infoCenterRepositoryProvider.overrideWithValue(info),
            activeAccountProvider.overrideWith(
              (ref) => Stream.value(_student()),
            ),
          ],
          child: MaterialApp(home: TimetableScreen(target: target)),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('own timetable shows the strip', (tester) async {
      await pumpScreen(tester);
      expect(
        find.byKey(ValueKey('absence-strip-9-${weekStart.weekday}')),
        findsOneWidget,
      );
    });

    testWidgets('the banner in the lesson sheet opens the absence', (
      tester,
    ) async {
      await pumpScreen(tester);
      final strip = tester.getRect(
        find.byKey(ValueKey('absence-strip-9-${weekStart.weekday}')),
      );
      final lesson = find.byType(LessonCard).evaluate().firstWhere((e) {
        final r = tester.getRect(find.byWidget(e.widget));
        return r.left >= strip.right - 0.01 &&
            r.left < strip.right + 20 &&
            r.top < strip.bottom &&
            r.bottom > strip.top;
      });
      await tester.tap(find.byWidget(lesson.widget));
      await tester.pumpAndSettle();
      final banner = find.byKey(const ValueKey('details-absence-9'));
      expect(banner, findsOneWidget);
      await tester.tap(banner);
      await tester.pumpAndSettle();
      expect(find.byType(LessonDetailsSheet), findsNothing);
      expect(find.byType(AbsenceDetailsSheet), findsOneWidget);
    });

    testWidgets('browsed timetable shows none', (tester) async {
      await pumpScreen(
        tester,
        target: const TimetableTarget(ElementType.student, 1002),
      );
      expect(find.byType(AbsenceStrip), findsNothing);
    });
  });

  group('colours', () {
    final excused = AbsenceItem(
      id: 1,
      start: DateTime(2026, 12, 7, 8),
      end: DateTime(2026, 12, 7, 9),
      excused: true,
    );
    final unexcused = AbsenceItem(
      id: 2,
      start: DateTime(2026, 12, 7, 8),
      end: DateTime(2026, 12, 7, 9),
      excused: false,
    );

    Future<List<({Color bg, Color fg})>> colorsIn(
      WidgetTester tester,
      ThemeData theme,
    ) async {
      late List<({Color bg, Color fg})> result;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) {
              result = [
                absenceColors(context, excused),
                absenceColors(context, unexcused),
              ];
              return const SizedBox();
            },
          ),
        ),
      );
      return result;
    }

    testWidgets('excused and unexcused differ normally', (tester) async {
      final c = await colorsIn(tester, ThemeData());
      expect(c[0].bg, isNot(c[1].bg));
    });

    for (final b in Brightness.values) {
      testWidgets('high contrast ($b): black and white only', (tester) async {
        final cs = monochromeScheme(b);
        final c = await colorsIn(tester, ThemeData(colorScheme: cs));
        for (final x in c) {
          expect(x.bg, cs.surface);
          expect(x.fg, cs.onSurface);
        }
      });
    }
  });
}
