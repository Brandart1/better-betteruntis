import 'package:better_betteruntis/calendar/calendar_sync.dart';
import 'package:better_betteruntis/calendar/calendar_sync_service.dart';
import 'package:better_betteruntis/calendar/device_calendar.dart';
import 'package:better_betteruntis/core/settings.dart';
import 'package:better_betteruntis/export/export_model.dart';
import 'package:better_betteruntis/l10n/l10n.dart';
import 'package:better_betteruntis/ui/settings/timetable_settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/viewport.dart';

void main() {
  testWidgets('the settings screen renders in German under Locale("de")', (
    tester,
  ) async {
    setViewport(tester, const Size(400 * 3, 2400 * 3), devicePixelRatio: 3);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsStoreProvider.overrideWithValue(MemorySettingsStore()),
        ],
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const TimetableSettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final text in [
      'Einstellungen',
      'Alle zurücksetzen',
      'Vorschau',
      'Benachrichtigungen',
      'Stundenfarben',
      'Fachfarben',
      'Schulfarben',
      'Text zentrieren',
      'Entfallene Stunden anzeigen',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    // Lesson states: in the preview and as colour rows.
    expect(find.text('Vertretung'), findsNWidgets(2));
    // Fill/border: irregular, cancelled, exam, supervision, room booking.
    expect(find.text('Füllung'), findsNWidgets(5));
    expect(find.text('Aufsicht'), findsNWidgets(2));
    expect(find.text('Raumbuchung'), findsNWidgets(2));
    expect(find.text('Settings'), findsNothing);
    expect(find.text('Lesson colors'), findsNothing);
  });

  test('calendar texts follow the given language; English is unchanged', () {
    final de = l10nFor(const [Locale('de', 'AT')]);
    expect(
      defaultCalendarName('10a', LessonStatus.substitution, de),
      '10a – Vertretungen',
    );
    expect(
      defaultCalendarName('10a', LessonStatus.cancelled, englishL10n),
      '10a – Cancelled',
    );
    const counts = SyncCounts(created: 3, deleted: 1);
    expect(counts.describe(de), '3 hinzugefügt, 1 entfernt');
    expect('$counts', '3 added, 1 removed');
    expect(const SyncCounts().describe(de), 'Kalender ist aktuell');
    const denied = CalendarAccessException(
      'No calendar access. Allow it in the system settings.',
      reason: CalendarAccessReason.noAccess,
    );
    expect(
      calendarErrorText(denied, de),
      'Kein Zugriff auf den Kalender. In den Systemeinstellungen erlauben.',
    );
    expect(calendarErrorText(denied, englishL10n), denied.message);
  });
}
