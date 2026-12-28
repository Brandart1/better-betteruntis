import 'package:better_betteruntis/core/interfaces.dart';
import 'package:better_betteruntis/core/models.dart';
import 'package:better_betteruntis/core/providers.dart';
import 'package:better_betteruntis/dev/fake_timetable.dart';
import 'package:better_betteruntis/ui/timetable/timetable_screen.dart';
import 'package:better_betteruntis/ui/timetable/timetable_utils.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/viewport.dart';

/// "This week" switches to the next week once the school week is over
/// (Saturday for Mon–Fri schools).
void main() {
  const monFri = [1, 2, 3, 4, 5];
  const monSat = [1, 2, 3, 4, 5, 6];

  group('weekShownOn', () {
    test('school days are their own week', () {
      expect(
        weekShownOn(DateTime(2026, 12, 7, 9), monFri),
        DateTime(2026, 12, 7),
      );
      expect(
        weekShownOn(DateTime(2026, 12, 11, 23, 59), monFri),
        DateTime(2026, 12, 11),
      );
    });

    test('Saturday and Sunday show the next week (Mon–Fri)', () {
      expect(
        weekShownOn(DateTime(2026, 12, 12, 0, 1), monFri),
        DateTime(2026, 12, 14),
      );
      expect(
        weekShownOn(DateTime(2026, 12, 13, 20), monFri),
        DateTime(2026, 12, 14),
      );
    });

    test('a school with Saturday lessons switches on Sunday', () {
      expect(
        weekShownOn(DateTime(2026, 12, 12, 9), monSat),
        DateTime(2026, 12, 12),
      );
      expect(
        weekShownOn(DateTime(2026, 12, 13, 9), monSat),
        DateTime(2026, 12, 14),
      );
    });

    test('across a month and year end', () {
      expect(weekShownOn(DateTime(2027, 1, 2), monFri), DateTime(2027, 1, 4));
      expect(
        weekShownOn(DateTime(2026, 10, 31), monFri),
        DateTime(2026, 11, 2),
      );
    });
  });

  group('timetable screen', () {
    Future<void> pump(WidgetTester tester, {TimeGrid? grid}) async {
      setViewport(tester, const Size(1000, 1400));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            timetableRepositoryProvider.overrideWithValue(
              FakeTimetableRepository(),
            ),
            activeAccountProvider.overrideWith(
              (ref) => Stream.value(demoAccount()),
            ),
            if (grid != null)
              nameResolverProvider.overrideWith(
                (ref) => Stream<NameResolver>.value(
                  FakeNameResolver(timeGrid: grid),
                ),
              ),
          ],
          child: const MaterialApp(home: TimetableScreen()),
        ),
      );
      await tester.pumpAndSettle();
    }

    String weekLabel(WidgetTester tester) => tester
        .widget<Semantics>(find.byKey(const ValueKey('week-range')))
        .properties
        .label!
        .split(', ')
        .first;

    String labelOf(WidgetTester tester, DateTime monday, {int days = 5}) =>
        formatWeekRange(
          tester.element(find.byType(TimetableScreen)),
          monday,
          addDays(monday, days - 1),
        );

    Finder todayButton() => find.widgetWithIcon(IconButton, Icons.today);
    bool todayEnabled(WidgetTester t) =>
        t.widget<IconButton>(todayButton()).onPressed != null;

    final saturday = DateTime(2026, 12, 12, 10);

    testWidgets('Friday opens on the current week', (tester) async {
      await withClock(Clock.fixed(DateTime(2026, 12, 11, 10)), () async {
        await pump(tester);
        expect(weekLabel(tester), labelOf(tester, DateTime(2026, 12, 7)));
        expect(todayEnabled(tester), isFalse);
      });
    });

    testWidgets('Saturday opens on the next week; Today goes there', (
      tester,
    ) async {
      await withClock(Clock.fixed(saturday), () async {
        await pump(tester);
        final next = labelOf(tester, DateTime(2026, 12, 14));
        expect(weekLabel(tester), next);
        expect(todayEnabled(tester), isFalse);

        await tester.drag(find.byType(PageView), const Offset(700, 0));
        await tester.pumpAndSettle();
        expect(weekLabel(tester), labelOf(tester, DateTime(2026, 12, 7)));
        expect(todayEnabled(tester), isTrue);

        await tester.tap(todayButton());
        await tester.pumpAndSettle();
        expect(weekLabel(tester), next);
      });
    });

    testWidgets('Saturday school stays on the current week on Saturday', (
      tester,
    ) async {
      final grid = TimeGrid({
        for (var d = 1; d <= 6; d++)
          d: const [TimeUnit(label: '1', start: 8 * 60, end: 9 * 60)],
      });
      await withClock(Clock.fixed(saturday), () async {
        await pump(tester, grid: grid);
        expect(
          weekLabel(tester),
          labelOf(tester, DateTime(2026, 12, 7), days: 6),
        );
        expect(todayEnabled(tester), isFalse);
      });
    });
  });
}
