import 'package:better_betteruntis/core/interfaces.dart';
import 'package:better_betteruntis/core/providers.dart';
import 'package:better_betteruntis/dev/fake_accounts.dart';
import 'package:better_betteruntis/l10n/l10n.dart';
import 'package:better_betteruntis/ui/login/login_flow.dart';
import 'package:better_betteruntis/ui/login/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/viewport.dart';

void main() {
  testWidgets('the login screen renders in German under Locale("de")', (
    tester,
  ) async {
    setViewport(tester, const Size(1200, 2400), devicePixelRatio: 2);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          untisApiProvider.overrideWithValue(
            FakeUntisApi(latency: Duration.zero),
          ),
          accountRepositoryProvider.overrideWithValue(
            InMemoryAccountRepository(),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('de'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final text in [
      'Willkommen bei',
      'BetterBetterUntis',
      'Schule finden',
      'QR-Code scannen',
      'Daten manuell eingeben',
      'Demo ausprobieren',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('Find your school'), findsNothing);
    expect(find.byTooltip('Barrierefreiheit'), findsOneWidget);
    expect(find.textContaining('unabhängige App'), findsOneWidget);
  });

  test('login errors are translated; unknown codes keep the server text', () {
    final de = l10nFor(const [Locale('de')]);
    expect(
      friendlyLoginError(
        const UntisException(UntisException.invalidPassword, 'bad'),
        de,
      ),
      'Benutzername und Passwort passen nicht zusammen. Bitte prüfen und '
      'erneut versuchen.',
    );
    expect(
      friendlyLoginError(const UntisException(-8998, 'Server says no'), de),
      'Anmeldung fehlgeschlagen (-8998). Server says no',
    );
    // Without localizations: English, as before.
    expect(
      friendlyLoginError(const UntisException(0, 'HTTP 502')),
      "Couldn't reach the server. Check your internet connection and try "
      'again.',
    );
  });
}
