import 'package:better_betteruntis/app/routing_api.dart';
import 'package:better_betteruntis/core/providers.dart';
import 'package:better_betteruntis/core/settings.dart';
import 'package:better_betteruntis/core/web_language.dart';
import 'package:better_betteruntis/data/data_providers.dart';
import 'package:better_betteruntis/data/db/database.dart';
import 'package:better_betteruntis/data/secret_store.dart';
import 'package:better_betteruntis/dev/fake_accounts.dart';
import 'package:better_betteruntis/l10n/l10n.dart';
import 'package:better_betteruntis/ui/settings/timetable_settings_screen.dart';
import 'package:better_betteruntis/ui/shell/app.dart';
import 'package:better_betteruntis/ui/shell/drawer_items.dart'
    show isWebProvider;
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/viewport.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  tearDown(() => appLocaleOverride = null);

  group('language tile', () {
    Future<MemorySettingsStore> pump(WidgetTester tester, bool web) async {
      setViewport(tester, const Size(400 * 3, 1600 * 3), devicePixelRatio: 3);
      final store = MemorySettingsStore();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsStoreProvider.overrideWithValue(store),
            isWebProvider.overrideWithValue(web),
          ],
          child: const MaterialApp(home: TimetableSettingsScreen()),
        ),
      );
      await tester.pumpAndSettle();
      return store;
    }

    testWidgets('only in the web version', (tester) async {
      await pump(tester, false);
      expect(find.byKey(const ValueKey('web-language')), findsNothing);
      expect(find.text('Language'), findsNothing);
    });

    testWidgets('web: pick a language, back to the browser language', (
      tester,
    ) async {
      final store = await pump(tester, true);
      final tile = find.byKey(const ValueKey('web-language'));
      expect(tile, findsOneWidget);
      expect(
        find.descendant(of: tile, matching: find.text('Browser language')),
        findsOneWidget,
      );

      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Deutsch'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('web-language-de')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: tile, matching: find.text('Deutsch')),
        findsOneWidget,
      );
      expect(store.values[WebLanguageNotifier.storeKey], 'de');

      await tester.tap(tile);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('web-language-browser')));
      await tester.pumpAndSettle();
      expect(store.values[WebLanguageNotifier.storeKey], isNull);
    });
  });

  group('app locale', () {
    late AppDatabase db;

    /// Unmounts, then closes the database with real async time (as in
    /// test/app_test.dart).
    Future<void> finish(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
      }
      await tester.runAsync(db.close);
      await tester.pump(const Duration(seconds: 1));
    }

    Future<ProviderContainer> pumpApp(WidgetTester tester, bool web) async {
      setViewport(tester, const Size(1080, 2340), devicePixelRatio: 2.75);
      final fake = FakeUntisApi(latency: Duration.zero);
      db = AppDatabase(NativeDatabase.memory());
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            untisApiProvider.overrideWithValue(
              RoutingUntisApi(real: fake, demo: fake),
            ),
            ...dataOverrides(database: db, secrets: MemorySecretStore()),
            settingsStoreProvider.overrideWithValue(MemorySettingsStore()),
            isWebProvider.overrideWithValue(web),
          ],
          child: const BetterUntisApp(),
        ),
      );
      await tester.pumpAndSettle();
      return ProviderScope.containerOf(
        tester.element(find.byType(BetterUntisApp)),
      );
    }

    testWidgets('web: the choice switches the UI language right away', (
      tester,
    ) async {
      final c = await pumpApp(tester, true);
      expect(find.text('Try the demo'), findsOneWidget);
      expect(systemL10n().localeName, 'en');

      c.read(webLanguageProvider.notifier).set('de');
      await tester.pumpAndSettle();
      expect(find.text('Demo ausprobieren'), findsOneWidget);
      expect(find.text('Try the demo'), findsNothing);
      // Texts built outside widgets follow the choice too.
      expect(systemL10n().localeName, 'de');

      c.read(webLanguageProvider.notifier).set(null);
      await tester.pumpAndSettle();
      expect(find.text('Try the demo'), findsOneWidget);
      expect(systemL10n().localeName, 'en');
      await finish(tester);
    });

    testWidgets('native: a stored choice is ignored', (tester) async {
      final c = await pumpApp(tester, false);
      c.read(webLanguageProvider.notifier).set('de');
      await tester.pumpAndSettle();
      expect(find.text('Try the demo'), findsOneWidget);
      expect(systemL10n().localeName, 'en');
      await finish(tester);
    });
  });
}
