import 'package:better_betteruntis/core/info.dart';
import 'package:better_betteruntis/core/interfaces.dart';
import 'package:better_betteruntis/core/providers.dart';
import 'package:better_betteruntis/dev/fake_info.dart';
import 'package:better_betteruntis/dev/fake_timetable.dart';
import 'package:better_betteruntis/l10n/l10n.dart';
import 'package:better_betteruntis/ui/infocenter/absences_by_subject_screen.dart';
import 'package:better_betteruntis/ui/infocenter/absences_tab.dart';
import 'package:better_betteruntis/ui/infocenter/exams_tab.dart';
import 'package:better_betteruntis/ui/infocenter/info_providers.dart';
import 'package:better_betteruntis/ui/infocenter/info_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/accounts.dart';
import '../../helpers/viewport.dart';

void main() {
  final de = lookupAppLocalizations(const Locale('de'));

  late GoRouter router;

  Future<void> pump(WidgetTester tester, String location) async {
    setViewport(tester, const Size(420, 1800));
    router = GoRouter(initialLocation: location, routes: infoRoutes());
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          infoCenterRepositoryProvider.overrideWithValue(
            FakeInfoCenterRepository(),
          ),
          activeAccountProvider.overrideWith(
            (ref) => Stream.value(demoAccountWith()),
          ),
          nameResolverProvider.overrideWith(
            (ref) => Stream<NameResolver>.value(FakeNameResolver()),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('de'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the messages screen renders in German', (tester) async {
    await pump(tester, '/info/messages');
    expect(find.widgetWithText(AppBar, 'Nachrichten'), findsOneWidget);
    expect(find.text('Heute'), findsOneWidget);
    expect(find.text('Posteingang'), findsOneWidget);
    expect(find.byTooltip('Vorheriger Tag'), findsOneWidget);
    expect(find.text('Inbox'), findsNothing);
  });

  testWidgets('the absences and homework screens render in German', (
    tester,
  ) async {
    await pump(tester, '/info/absences');
    expect(find.widgetWithText(AppBar, 'Abwesenheiten'), findsOneWidget);
    expect(find.text('Nur nicht entschuldigte'), findsOneWidget);
    expect(find.text('Neueste zuerst'), findsOneWidget);
    expect(find.text('Nach Fach'), findsOneWidget);
    expect(find.text('Schuljahr'), findsOneWidget);
    expect(find.text('Gesamt'), findsOneWidget);
    expect(find.text('Only unexcused'), findsNothing);

    router.go('/info/homework');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Hausaufgaben'), findsOneWidget);
    expect(find.text('Diese Woche'), findsOneWidget);
    expect(find.text('Letzte 4 Wochen'), findsOneWidget);
  });

  test('numbers, counts and dates follow the language', () {
    expect(formatHours(de, 2.5), '2,5 h');
    expect(formatHours(englishL10n, 2.5), '2.5 h');
    expect(formatPercent(de, 97.5), '97,5 %');
    expect(formatPercent(englishL10n, 97.5), '97.5 %');
    expect(AbsenceRange.days30.labelOf(de), '30 Tage');
    expect(de.infocenterPartialDay(2, 6), 'Teilweise · 2 von 6 Stunden');
    final now = DateTime(2026, 11, 10);
    expect(examCountdown(de, DateTime(2026, 11, 13), now), 'in 3 Tagen');
    expect(
      describeInfoError(de, const UntisException(0, 'x')),
      'Keine Verbindung.',
    );
  });
}
