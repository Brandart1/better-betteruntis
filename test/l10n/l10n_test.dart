import 'dart:convert';
import 'dart:io';

import 'package:better_betteruntis/app/app_update.dart';
import 'package:better_betteruntis/core/info.dart';
import 'package:better_betteruntis/core/providers.dart';
import 'package:better_betteruntis/core/settings.dart';
import 'package:better_betteruntis/dev/fake_accounts.dart';
import 'package:better_betteruntis/dev/fake_info.dart';
import 'package:better_betteruntis/l10n/l10n.dart';
import 'package:better_betteruntis/ui/shell/app.dart' show syncIntlLocale;
import 'package:better_betteruntis/ui/shell/app_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import '../../tool/merge_l10n.dart' as merge;
import '../helpers/accounts.dart';
import '../helpers/viewport.dart';

Map<String, dynamic> _arb(String locale) =>
    jsonDecode(File(merge.arbPath(locale)).readAsStringSync())
        as Map<String, dynamic>;

Set<String> _messages(Map<String, dynamic> arb) =>
    arb.keys.where((k) => !k.startsWith('@')).toSet();

void main() {
  group('ARB files', () {
    test('lib/l10n/app_*.arb are up to date with lib/l10n/parts/', () {
      final expected = merge.mergeParts(Directory(merge.partsDir));
      expect(
        merge.staleLocales(expected),
        isEmpty,
        reason: 'Run `dart tool/merge_l10n.dart` and commit lib/l10n/.',
      );
    });

    test('German has exactly the English keys', () {
      expect(_messages(_arb('de')), _messages(_arb('en')));
    });

    test('the merge rejects a missing German key and a foreign prefix', () {
      final dir = Directory.systemTemp.createTempSync('l10n_parts');
      addTearDown(() => dir.deleteSync(recursive: true));
      File('${dir.path}/demo_en.arb')
          .writeAsStringSync('{"demoA": "A", "demoB": "B {n}", "otherC": "C"}');
      File('${dir.path}/demo_de.arb')
          .writeAsStringSync('{"demoA": "A", "otherC": "C {x}"}');
      expect(
        () => merge.mergeParts(dir),
        throwsA(
          isA<merge.L10nError>().having(
            (e) => e.problems.join('\n'),
            'problems',
            allOf(
              contains('"demoB" is missing'),
              contains('"otherC" must start with "demo"'),
              contains('{x}'),
            ),
          ),
        ),
      );
    });

    test('the merge rejects @key placeholders that differ from the text', () {
      final dir = Directory.systemTemp.createTempSync('l10n_parts');
      addTearDown(() => dir.deleteSync(recursive: true));
      File('${dir.path}/demo_en.arb').writeAsStringSync(
        '{"demoA": "A {date}", "@demoA": {"placeholders": {"day": {}}},'
        ' "demoB": "B {n}", "@demoB": {"placeholders": {"n": {}}}}',
      );
      File('${dir.path}/demo_de.arb')
          .writeAsStringSync('{"demoA": "A {date}", "demoB": "B {n}"}');
      expect(
        () => merge.mergeParts(dir),
        throwsA(
          isA<merge.L10nError>().having(
            (e) => e.problems.join('\n'),
            'problems',
            allOf(
              contains('"@demoA" placeholders don\'t match'),
              contains('used but not declared: {date}'),
              contains('declared but not used: day'),
              isNot(contains('demoB')),
            ),
          ),
        ),
      );
    });
  });

  group('placeholdersIn', () {
    test('finds arguments, not words inside plural/select branches', () {
      expect(merge.placeholdersIn('Hi {name}!'), {'name'});
      expect(
        merge.placeholdersIn(
          '{kind, select, teacher{Lehrkraft} room{Raum {room}} other{Klasse}}',
        ),
        {'kind', 'room'},
      );
      expect(
        merge.placeholdersIn('{n, plural, =0{Aus} one{1 Tag} other{{n} Tage}}'),
        {'n'},
      );
      expect(merge.placeholdersIn("Literal '{x}' here"), isEmpty);
      expect(merge.placeholdersIn('{count, number} items'), {'count'});
    });
  });

  group('lookup', () {
    test('picks German for any German locale, else English', () {
      expect(
        l10nFor(const [Locale('de', 'AT')]).shellSettings,
        'Einstellungen',
      );
      expect(l10nFor(const [Locale('fr'), Locale('de')]).localeName, 'de');
      expect(l10nFor(const [Locale('fr')]).localeName, 'en');
      expect(l10nFor(const []).localeName, 'en');
    });

    testWidgets('context.l10n is English without the delegate', (tester) async {
      late String text;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              text = context.l10n.shellSettings;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(text, 'Settings');
    });

    test('syncIntlLocale makes DateFormat follow the UI language', () {
      final before = Intl.defaultLocale;
      addTearDown(() => Intl.defaultLocale = before);
      syncIntlLocale(const Locale('en'));
      expect(Intl.defaultLocale, 'en');
    });
  });

  testWidgets('the side menu renders in German under Locale("de")', (
    tester,
  ) async {
    setViewport(tester, const Size(800, 2400));
    final scaffold = GlobalKey<ScaffoldState>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsStoreProvider.overrideWithValue(MemorySettingsStore()),
          isWebProvider.overrideWithValue(false),
          infoCenterRepositoryProvider.overrideWithValue(
            FakeInfoCenterRepository(),
          ),
          appVersionProvider.overrideWith(
            (ref) async => const AppVersion('0.5.20', '233'),
          ),
          accountRepositoryProvider.overrideWithValue(
            InMemoryAccountRepository(initial: [demoAccountWith()]),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(key: scaffold, drawer: const AppDrawer()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    scaffold.currentState!.openDrawer();
    await tester.pumpAndSettle();

    for (final text in [
      'Mein Stundenplan',
      'Nachrichten',
      'Stundenpläne durchsuchen',
      'Einstellungen',
      'Mehr',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('My timetable'), findsNothing);
    expect(find.byTooltip('Menü bearbeiten'), findsOneWidget);
  });
}
