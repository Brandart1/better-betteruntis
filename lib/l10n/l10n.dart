/// The app's translated strings (docs/L10N.md).
///
/// In widgets: `context.l10n.shellSettings`. Outside widgets (notifications,
/// background isolate, services): `systemL10n()`, which follows the phone's
/// language (the per-app language on Android 13+/iOS included).
///
/// Strings live in `lib/l10n/parts/<area>_<locale>.arb`; never edit
/// `app_*.arb` or `gen/` by hand: `dart tool/merge_l10n.dart`.
library;

import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/widgets.dart';

import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';

/// English: the template and the fallback for unsupported languages.
final AppLocalizations englishL10n = lookupAppLocalizations(const Locale('en'));

extension L10nContext on BuildContext {
  /// The strings in the app's language. English when the widget is built
  /// without [AppLocalizations.delegate] (e.g. a test's bare MaterialApp),
  /// so tests that find widgets by English text keep working.
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ?? englishL10n;
}

/// The strings for the first of [locales] (in order of preference) the app
/// supports — by language, so de_AT and de_CH get German — else English.
AppLocalizations l10nFor(Iterable<Locale> locales) {
  for (final l in locales) {
    final language = Locale(l.languageCode);
    if (AppLocalizations.delegate.isSupported(language)) {
      return lookupAppLocalizations(language);
    }
  }
  return englishL10n;
}

/// The strings in the system's language, without a [BuildContext]: for
/// notification texts, channel names and other code outside widgets. Works
/// in a background isolate (workmanager) too: Flutter fills
/// [PlatformDispatcher.locales] from the OS for every engine, including the
/// per-app language. If the engine has no locales (yet), the result is
/// English. Cheap: call it where the text is built, don't cache it across a
/// language change.
AppLocalizations systemL10n() =>
    l10nFor([?appLocaleOverride, ...PlatformDispatcher.instance.locales]);

/// The language the user picked in the web version (Settings → Language),
/// else null; set by the app (lib/ui/shell/app.dart) so [systemL10n] follows
/// the choice like the UI does. Always null on Android/iOS.
Locale? appLocaleOverride;
