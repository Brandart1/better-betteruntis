import 'package:better_betteruntis/data/secret_store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records reads and writes; everything else is unused here.
class _FakeStorage implements FlutterSecureStorage {
  final values = <String, String>{};
  final writes = <String>[];

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => values[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    writes.add(key);
    if (value != null) values[key] = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('iOS keychain items are readable after the first unlock', () {
    expect(
      SecureSecretStore.iosOptions.toMap()['accessibility'],
      'first_unlock',
    );
  });

  test('iOS: an existing secret is re-saved once per run (moves it to the '
      'new keychain level); Android: never', () async {
    final fake = _FakeStorage()..values['account_secret_a'] = 's';
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final store = SecureSecretStore(fake);
    expect(await store.read('a'), 's');
    expect(await store.read('a'), 's');
    expect(fake.writes, ['account_secret_a']);
    expect(await store.read('missing'), isNull);
    expect(fake.writes, hasLength(1));

    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final android = _FakeStorage()..values['account_secret_a'] = 's';
    expect(await SecureSecretStore(android).read('a'), 's');
    expect(android.writes, isEmpty);
  });
}
