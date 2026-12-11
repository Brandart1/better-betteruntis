/// The app's language in the web version (Settings → Language): the
/// browser's language (default) or one the user picked. Android and iOS
/// always follow the system (incl. the per-app language), so the choice is
/// only shown and used on the web. The optional sync carries it between web
/// versions only (lib/sync/synced_settings.dart, `web.language`).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'settings.dart';

/// Language codes the user can pick; null = the browser's language.
const List<String> webLanguageCodes = ['en', 'de'];

/// [raw] if it is a language the user can pick, else null.
String? parseWebLanguage(Object? raw) =>
    raw is String && webLanguageCodes.contains(raw) ? raw : null;

final webLanguageProvider = NotifierProvider<WebLanguageNotifier, String?>(
  WebLanguageNotifier.new,
);

class WebLanguageNotifier extends Notifier<String?> {
  static const storeKey = 'webLanguage';
  bool _changed = false;
  Future<void> _loading = Future.value();

  @override
  String? build() {
    final store = ref.watch(settingsStoreProvider);
    final cached = store.peek(storeKey);
    if (cached != null) {
      _loading = Future.value();
      return parseWebLanguage(cached);
    }
    _loading = _load(store);
    return null;
  }

  /// Completes once the stored choice is loaded (or found missing).
  Future<void> get ready => _loading;

  Future<void> _load(SettingsStore store) async {
    try {
      final raw = await store.read(storeKey);
      if (!ref.mounted || _changed || raw == null) return;
      state = parseWebLanguage(raw);
    } catch (_) {
      // Unreadable: the browser's language.
    }
  }

  /// Picks [code] ('en' / 'de'; null or anything else: the browser's
  /// language).
  void set(String? code) {
    final value = parseWebLanguage(code);
    _changed = true;
    state = value;
    unawaited(
      ref.read(settingsStoreProvider).write(storeKey, value).catchError((_) {}),
    );
  }
}
