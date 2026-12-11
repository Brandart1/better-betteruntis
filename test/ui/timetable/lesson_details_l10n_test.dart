import 'package:better_betteruntis/calendar/device_calendar.dart';
import 'package:better_betteruntis/core/lesson_notes.dart';
import 'package:better_betteruntis/core/models.dart';
import 'package:better_betteruntis/core/settings.dart';
import 'package:better_betteruntis/dev/fake_timetable.dart';
import 'package:better_betteruntis/l10n/l10n.dart';
import 'package:better_betteruntis/ui/timetable/lesson_details_sheet.dart';
import 'package:better_betteruntis/ui/timetable/lesson_layout.dart';
import 'package:better_betteruntis/ui/timetable/timetable_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../calendar/fake_device_calendar.dart';
import '../../helpers/viewport.dart';

/// The lesson details in German (docs/L10N.md): labels, chips, dates and the
/// note dialog.
void main() {
  final period = applyLessonNotes(
    [
      Period(
        id: 1,
        lessonId: 7,
        start: DateTime(2026, 11, 16, 8),
        end: DateTime(2026, 11, 16, 8, 50),
        elements: const [
          ElementRef(type: ElementType.subject, id: DemoIds.m, orgId: 0),
          ElementRef(
            type: ElementType.teacher,
            id: DemoIds.mue,
            orgId: DemoIds.mue,
          ),
          ElementRef(type: ElementType.room, id: DemoIds.r101, orgId: 0),
        ],
        flags: const {PeriodFlag.cancelled},
      ),
    ],
    'acc',
    const {},
  ).single;

  test('German date patterns get the day dot', () {
    expect(germanDayDots('EEE d MMM'), 'EEE d. MMM');
    expect(germanDayDots('EEEE, d MMMM'), 'EEEE, d. MMMM');
    expect(germanDayDots('d'), 'd.');
    expect(germanDayDots('dd.MM.yyyy'), 'dd.MM.yyyy');
    expect(germanDayDots("d. MMM 'd'"), "d. MMM 'd'");
  });

  testWidgets('lesson details in German', (tester) async {
    setViewport(tester, const Size(800, 1600));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsStoreProvider.overrideWithValue(MemorySettingsStore()),
          deviceCalendarProvider.overrideWithValue(FakeDeviceCalendar()),
        ],
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: LessonDetailsSheet(
              blocks: [
                LessonBlock([period]),
              ],
              names: FakeNameResolver(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lehrkräfte'), findsOneWidget);
    expect(find.text('Räume'), findsOneWidget);
    expect(find.text('Entfällt'), findsOneWidget);
    expect(find.textContaining('Mo. 16. Nov. · 08:00 – 08:50'), findsOneWidget);
    expect(find.text('Details hinzufügen'), findsOneWidget);
    expect(find.text('Hausaufgabe hinzufügen'), findsOneWidget);
    expect(find.text('Als Prüfung markieren'), findsOneWidget);
    expect(find.text('Teachers'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('lesson-homework-edit')));
    await tester.pumpAndSettle();
    expect(find.text('Hausaufgabe hinzufügen'), findsNWidgets(2));
    expect(find.text('z. B. S. 12, Aufgaben 3–5'), findsOneWidget);
    expect(
      find.text('Nur für dich, wird nicht an die Schule gesendet.'),
      findsOneWidget,
    );
    expect(find.text('Abbrechen'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('lesson-details-field')),
      'S. 12',
    );
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    expect(find.text('Eigene Hausaufgabe'), findsOneWidget);
    expect(find.text('Hausaufgabe bearbeiten'), findsOneWidget);
  });
}
