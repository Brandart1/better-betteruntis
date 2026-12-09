import 'package:better_betteruntis/core/models.dart';
import 'package:better_betteruntis/core/providers.dart';
import 'package:better_betteruntis/dev/fake_timetable.dart';
import 'package:better_betteruntis/ui/shell/app_drawer.dart' show isWebProvider;
import 'package:better_betteruntis/ui/timetable/open_element.dart';
import 'package:better_betteruntis/ui/timetable/timetable_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const target = TimetableTarget(ElementType.teacher, 1);

  group('elementLocation / parseElementDate', () {
    test('no date gives the bare path', () {
      expect(elementLocation(target), '/timetable/TEACHER/1');
      expect(elementLocation(target, day: true), '/timetable/TEACHER/1');
    });

    test('date and day view', () {
      final d = DateTime(2026, 3, 5);
      expect(
        elementLocation(target, date: d),
        '/timetable/TEACHER/1?date=2026-03-05',
      );
      expect(
        elementLocation(target, date: d, day: true),
        '/timetable/TEACHER/1?date=2026-03-05&view=day',
      );
    });

    test('round trip', () {
      final d = DateTime(2027, 11, 30, 13, 45);
      final uri = Uri.parse(elementLocation(target, date: d));
      expect(
        parseElementDate(uri.queryParameters['date']),
        DateTime(2027, 11, 30),
      );
    });

    test('invalid input gives null', () {
      expect(parseElementDate(null), isNull);
      expect(parseElementDate(''), isNull);
      expect(parseElementDate('garbage'), isNull);
      expect(parseElementDate('2026-3-5'), isNull);
      expect(parseElementDate('2026-03-05x'), isNull);
    });
  });

  group('TimetableScreen start date', () {
    Future<void> pump(
      WidgetTester tester, {
      DateTime? initialDate,
      bool dayView = false,
    }) async {
      tester.view.physicalSize = const Size(1000, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            timetableRepositoryProvider.overrideWithValue(
              FakeTimetableRepository(),
            ),
            activeAccountProvider.overrideWith(
              (ref) => Stream.value(demoAccount()),
            ),
            isWebProvider.overrideWithValue(false),
          ],
          child: MaterialApp(
            home: TimetableScreen(
              target: target,
              initialDate: initialDate,
              initialDayView: dayView,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    String text(WidgetTester tester, String key) {
      final w = tester.widget<Text>(find.byKey(ValueKey(key)));
      return w.data ?? w.textSpan!.toPlainText();
    }

    Finder todayButton() => find.widgetWithIcon(IconButton, Icons.today);
    bool todayEnabled(WidgetTester t) =>
        t.widget<IconButton>(todayButton()).onPressed != null;

    testWidgets('initialDate week: Today enabled; tapping it disables it', (
      t,
    ) async {
      await pump(t);
      final thisWeek = text(t, 'week-label');
      expect(todayEnabled(t), isFalse);

      await pump(t, initialDate: DateTime.now().add(const Duration(days: 28)));
      expect(find.byKey(const ValueKey('week-label')), findsOneWidget);
      expect(text(t, 'week-label'), isNot(thisWeek));
      expect(todayEnabled(t), isTrue);

      await t.tap(todayButton());
      await t.pumpAndSettle();
      expect(text(t, 'week-label'), thisWeek);
      expect(todayEnabled(t), isFalse);
    });

    testWidgets('initialDayView opens that day in day view', (t) async {
      var d = DateTime.now().add(const Duration(days: 14));
      while (d.weekday > 5) {
        d = d.add(const Duration(days: 1));
      }
      await pump(t, initialDate: d, dayView: true);
      expect(find.byKey(const ValueKey('day-label')), findsOneWidget);
      expect(find.byKey(const ValueKey('week-label')), findsNothing);
      expect(todayEnabled(t), isTrue);
    });
  });
}
