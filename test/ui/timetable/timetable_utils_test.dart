import 'package:better_betteruntis/ui/timetable/timetable_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('isoWeekNumber', () {
    expect(isoWeekNumber(DateTime(2026, 12, 28)), 53);
    expect(isoWeekNumber(DateTime(2027, 1, 4)), 1);
    expect(isoWeekNumber(DateTime(2025, 12, 29)), 1);
    expect(isoWeekNumber(DateTime(2021, 1, 3)), 53);
  });

  group('weekMonthLabels', () {
    Future<List<String>> labels(
      WidgetTester tester,
      DateTime first,
      DateTime last,
    ) async {
      late List<String> out;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              out = weekMonthLabels(context, first, last);
              return const SizedBox();
            },
          ),
        ),
      );
      return out;
    }

    testWidgets('same month', (tester) async {
      final l = await labels(
        tester,
        DateTime(2026, 12, 7),
        DateTime(2026, 12, 11),
      );
      expect(l, ['December 2026', 'Dec 2026', 'Dec']);
    });

    testWidgets('across months, same year', (tester) async {
      final l = await labels(
        tester,
        DateTime(2026, 11, 30),
        DateTime(2026, 12, 4),
      );
      expect(l, ['Nov – Dec 2026', 'Nov – Dec']);
    });

    testWidgets('across years', (tester) async {
      final l = await labels(
        tester,
        DateTime(2026, 12, 28),
        DateTime(2027, 1, 1),
      );
      expect(l, ['Dec 2026 – Jan 2027', 'Dec – Jan']);
    });
  });
}
