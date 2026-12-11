import 'dart:math' as math;

import '../../calendar/calendar_sync_service.dart' show kAppSeedColor;
import '../calendar/calendar_auto_sync.dart';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/accessibility.dart';
import '../../core/web_language.dart';
import '../../l10n/l10n.dart';
import 'notification_service.dart';
import 'drawer_items.dart' show isWebProvider;
import 'router.dart';
import 'update_check.dart';
import 'whats_new.dart';

const _seed = kAppSeedColor;

/// Pure black/white scheme for high-contrast mode: every foreground role is
/// [fg], every background role [bg].
ColorScheme monochromeScheme(Brightness b) {
  final light = b == Brightness.light;
  final fg = light ? Colors.black : Colors.white;
  final bg = light ? Colors.white : Colors.black;
  return ColorScheme(
    brightness: b,
    primary: fg,
    onPrimary: bg,
    primaryContainer: bg,
    onPrimaryContainer: fg,
    secondary: fg,
    onSecondary: bg,
    secondaryContainer: bg,
    onSecondaryContainer: fg,
    tertiary: fg,
    onTertiary: bg,
    tertiaryContainer: bg,
    onTertiaryContainer: fg,
    error: fg,
    onError: bg,
    errorContainer: bg,
    onErrorContainer: fg,
    surface: bg,
    onSurface: fg,
    onSurfaceVariant: fg,
    surfaceDim: bg,
    surfaceBright: bg,
    surfaceContainerLowest: bg,
    surfaceContainerLow: bg,
    surfaceContainer: bg,
    surfaceContainerHigh: bg,
    surfaceContainerHighest: bg,
    outline: fg,
    outlineVariant: fg,
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: fg,
    onInverseSurface: bg,
    inversePrimary: bg,
    surfaceTint: Colors.transparent,
  );
}

/// Turns everything still drawn in color (school colors, avatars, …) gray.
const _grayscale = ColorFilter.matrix(<double>[
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0, 0, 0, 1, 0, //
]);

const _identity = ColorFilter.matrix(<double>[
  1, 0, 0, 0, 0, //
  0, 1, 0, 0, 0, //
  0, 0, 1, 0, 0, //
  0, 0, 0, 1, 0, //
]);

class BetterUntisApp extends ConsumerWidget {
  const BetterUntisApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textScale = ref.watch(
      accessibilityProvider.select((a) => a.textScale),
    );
    final contrast = ref.watch(accessibilityProvider.select((a) => a.contrast));
    ThemeData theme(Brightness b) {
      if (contrast == ContrastMode.off) {
        return ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: b),
          useMaterial3: true,
        );
      }
      final cs = monochromeScheme(b);
      return ThemeData(
        colorScheme: cs,
        useMaterial3: true,
        dividerColor: cs.onSurface,
        // Filled fields and chips would vanish on a same-colored background.
        inputDecorationTheme: InputDecorationTheme(
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: cs.onSurface),
          ),
        ),
      );
    }

    final router = ref.watch(routerProvider);
    // Web: the language picked in Settings (null: the browser's).
    final code = ref.watch(isWebProvider)
        ? ref.watch(webLanguageProvider)
        : null;
    final locale = code == null ? null : Locale(code);
    appLocaleOverride = locale;
    return MaterialApp.router(
      title: 'BetterBetterUntis',
      debugShowCheckedModeBanner: false,
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      themeMode: switch (contrast) {
        ContrastMode.off => ThemeMode.system,
        ContrastMode.light => ThemeMode.light,
        ContrastMode.dark => ThemeMode.dark,
      },
      routerConfig: router,
      locale: locale,
      scaffoldMessengerKey: appScaffoldMessengerKey,
      builder: (context, child) {
        syncIntlLocale(Localizations.maybeLocaleOf(context));
        // Accessibility text size multiplies the system's.
        final mq = MediaQuery.of(context);
        // Always wrapped (identity when off), so toggling the mode keeps
        // the widget tree and the open screens.
        return MediaQuery(
          data: mq.copyWith(
            textScaler: AppTextScaler(mq.textScaler, textScale),
          ),
          child: ColorFiltered(
            colorFilter: contrast == ContrastMode.off ? _identity : _grayscale,
            child: UpdateChecker(
              navigatorKey: router.routerDelegate.navigatorKey,
              child: WhatsNewChecker(
                navigatorKey: router.routerDelegate.navigatorKey,
                child: CalendarAutoSync(
                  child: NotificationAutoCheck(
                    child: child ?? const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      // The phone's language (incl. the per-app language of Android 13+ and
      // iOS) or, on the web, the chosen or the browser's language picks one
      // of these, English when none matches.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}

/// Makes intl's default locale the app's, so a `DateFormat` built without
/// a locale (e.g. `DateFormat.yMd()`) formats in the language the UI shows.
/// The date symbols for it are loaded by [GlobalMaterialLocalizations].
/// Machine formats (API dates, file names) use fixed numeric patterns like
/// `yyyy-MM-dd`, which come out the same in every locale.
void syncIntlLocale(Locale? locale) {
  if (locale == null) return;
  final tag = Intl.canonicalizedLocale(locale.toLanguageTag());
  if (Intl.defaultLocale != tag) Intl.defaultLocale = tag;
}

/// The system's text scaler (non-linear on Android 14+: big text grows less)
/// times the app's own text size, capped at [maxScale] times the font size:
/// beyond that, single words no longer fit beside a switch on a phone.
@immutable
class AppTextScaler extends TextScaler {
  const AppTextScaler(this.system, this.factor);

  static const maxScale = 2.5;

  final TextScaler system;
  final double factor;

  @override
  double scale(double fontSize) =>
      math.min(system.scale(fontSize) * factor, fontSize * maxScale);

  @override
  // ignore: deprecated_member_use
  double get textScaleFactor =>
      math.min(system.scale(14) / 14 * factor, maxScale);

  @override
  bool operator ==(Object other) =>
      other is AppTextScaler &&
      other.system == system &&
      other.factor == factor;

  @override
  int get hashCode => Object.hash(system, factor);
}
