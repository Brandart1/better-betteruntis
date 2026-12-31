# Test helpers

Shared fakes and fixtures. Tests import these, never another `*_test.dart`
(`tool/check.sh` fails on that).

## Closing an `AppDatabase` in widget tests

Close it at the end of the test body with

```dart
await tester.runAsync(db.close);
```

not with `addTearDown(db.close)`: drift's close runs on real async I/O, which
never completes inside the fake async zone of `testWidgets`, so the teardown
hangs until the test times out. Examples: `test/app_test.dart`,
`test/ui/settings/web_language_test.dart`.
