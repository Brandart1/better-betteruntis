// The web app reaches WebUntis only through the Worker's relay
// (worker/src/proxy.ts), which refuses HTTP methods it doesn't list. A
// method the app starts using but the relay lacks works on Android/iOS and
// fails only on the web (deleting absences did, before 0.5.21). This test
// keeps the two in step.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// HTTP methods the app's WebUntis code uses: method names as string
/// literals ('DELETE') and dio shorthands (`_dio.get<…>(`).
Map<String, Set<String>> _methodsUsed() {
  final literal = RegExp(r"'(GET|POST|PUT|PATCH|DELETE|HEAD|OPTIONS)'");
  final shorthand = RegExp(r'\b\w*[dD]io\.(get|post|put|patch|delete|head)\b');
  final out = <String, Set<String>>{};
  for (final f in Directory('lib').listSync(recursive: true)) {
    if (f is! File || !f.path.endsWith('.dart')) continue;
    // The sync client talks to the Worker's own /api/sync, not the relay.
    if (f.path.contains(
      '${Platform.pathSeparator}sync${Platform.pathSeparator}',
    )) {
      continue;
    }
    final src = f.readAsStringSync();
    for (final m in literal.allMatches(src)) {
      out.putIfAbsent(m[1]!, () => {}).add(f.path);
    }
    for (final m in shorthand.allMatches(src)) {
      out.putIfAbsent(m[1]!.toUpperCase(), () => {}).add(f.path);
    }
  }
  return out;
}

Set<String> _relayAllows() {
  final src = File('worker/src/proxy.ts').readAsStringSync();
  final m = RegExp(r'ALLOWED_METHODS\s*=\s*new Set\(\[([^\]]*)\]\)')
      .firstMatch(src);
  expect(m, isNotNull, reason: 'ALLOWED_METHODS not found in proxy.ts');
  return {for (final x in RegExp(r'"([A-Z]+)"').allMatches(m![1]!)) x[1]!};
}

void main() {
  test('every HTTP method the app sends to WebUntis passes the web relay', () {
    final used = _methodsUsed();
    final allowed = _relayAllows();
    expect(used.keys, containsAll(['GET', 'POST']), reason: 'scan broken?');
    final missing = {
      for (final e in used.entries)
        if (!allowed.contains(e.key)) e.key: e.value,
    };
    expect(
      missing,
      isEmpty,
      reason:
          'Add these to ALLOWED_METHODS in worker/src/proxy.ts (and its '
          'tests), or the web app fails on them',
    );
  });
}
