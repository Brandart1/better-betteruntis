/// Storage for per-account shared secrets. Secrets never touch the database.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class SecretStore {
  Future<String?> read(String accountId);
  Future<void> write(String accountId, String secret);
  Future<void> delete(String accountId);
}

/// Keychain / Keystore backed implementation.
///
/// iOS: secrets are readable after the first unlock since the phone was
/// turned on (`kSecAttrAccessibleAfterFirstUnlock`, not synced to iCloud),
/// so the background check for changes can log in while the phone is
/// locked (decided by the maintainer 2026-12-11; the default "when
/// unlocked" made most background checks fail). Before 0.6.0 secrets were
/// stored "when unlocked": the plugin still finds those (it searches every
/// level), and [read] re-saves each one once per app run so it moves to
/// the new level.
class SecureSecretStore implements SecretStore {
  SecureSecretStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage(iOptions: iosOptions);

  /// Keychain options for iOS (see the class comment).
  static const iosOptions = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock,
  );

  final FlutterSecureStorage _storage;

  /// Account ids whose secret was re-saved this run (see the class comment).
  final _resaved = <String>{};

  static String _key(String accountId) => 'account_secret_$accountId';

  @override
  Future<String?> read(String accountId) async {
    final value = await _storage.read(key: _key(accountId));
    if (value != null &&
        !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.iOS &&
        _resaved.add(accountId)) {
      // Moves a secret stored "when unlocked" (before 0.6.0) to the new
      // level; for one already there this is a plain update.
      try {
        await _storage.write(key: _key(accountId), value: value);
      } catch (_) {
        _resaved.remove(accountId); // try again next time
      }
    }
    return value;
  }

  @override
  Future<void> write(String accountId, String secret) {
    _resaved.add(accountId);
    return _storage.write(key: _key(accountId), value: secret);
  }

  @override
  Future<void> delete(String accountId) =>
      _storage.delete(key: _key(accountId));
}

/// In-memory implementation for tests and demo mode.
class MemorySecretStore implements SecretStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String accountId) async => values[accountId];

  @override
  Future<void> write(String accountId, String secret) async =>
      values[accountId] = secret;

  @override
  Future<void> delete(String accountId) async => values.remove(accountId);
}
