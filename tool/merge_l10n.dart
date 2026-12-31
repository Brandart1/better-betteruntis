/// Merges the per-area ARB fragments in `lib/l10n/parts/` into the ARB files
/// gen-l10n reads (`lib/l10n/app_<locale>.arb`) and regenerates
/// `lib/l10n/gen/` with `flutter gen-l10n` when they changed (docs/L10N.md).
///
///   dart tool/merge_l10n.dart           # merge (+ gen-l10n if changed)
///   dart tool/merge_l10n.dart --force   # merge + always gen-l10n
///   dart tool/merge_l10n.dart --check   # exit 1 if app_*.arb are stale
///
/// One pair of fragments per area — `<area>_en.arb` (messages + `@key`
/// metadata) and `<area>_de.arb` (messages only) — so agents translating
/// different areas never edit the same file. Fails (exit 1, nothing
/// written) when a key lacks the area prefix, is defined twice, has no
/// German translation (or German has a key English lacks), is empty, or
/// when the German text uses a placeholder English doesn't have, or when
/// an `@key`'s `placeholders` differ from those its English text uses. The output
/// is deterministic: keys sorted, each followed by its metadata.
/// tool/check.sh runs it before analyzing; test/l10n/l10n_test.dart fails
/// when the committed merged files are stale.
library;

import 'dart:convert';
import 'dart:io';

const partsDir = 'lib/l10n/parts';
const arbDir = 'lib/l10n';
const genFile = 'lib/l10n/gen/app_localizations.dart';

/// Template (fallback) locale first.
const locales = ['en', 'de'];
const templateLocale = 'en';

final _partName = RegExp(r'^([a-z][a-z0-9]*)_([a-z]{2})\.arb$');

class L10nError implements Exception {
  L10nError(this.problems);
  final List<String> problems;
  @override
  String toString() => problems.join('\n');
}

/// Placeholder names used in [message]: `{name}` and the argument of
/// `{name, plural|select|…, …}`. The branch bodies of plural/select
/// (`one{…}`, `teacher{Lehrkraft}`) are messages themselves and are
/// searched for placeholders, but their selectors and plain words are not
/// placeholders.
Set<String> placeholdersIn(String message) => (_Icu(message)..run()).found;

class _Icu {
  _Icu(this.m);
  final String m;
  final found = <String>{};
  var i = 0;
  static final _ident = RegExp(r'[A-Za-z_][A-Za-z0-9_]*');

  int get n => m.length;

  void run() {
    while (i < n) {
      text();
      if (i < n) i++; // stray '}'
    }
  }

  void skipSpace() {
    while (i < n && m[i].trim().isEmpty) {
      i++;
    }
  }

  /// Text up to an unmatched '}' (or the end); stops at that '}'.
  void text() {
    while (i < n) {
      final c = m[i];
      if (c == "'" && i + 1 < n && (m[i + 1] == '{' || m[i + 1] == '}')) {
        // ICU quoting: '{…}' is literal text.
        final end = m.indexOf("'", i + 1);
        i = end < 0 ? n : end + 1;
      } else if (c == '{') {
        i++;
        argument();
      } else if (c == '}') {
        return;
      } else {
        i++;
      }
    }
  }

  /// After '{': `name}`, `name, type…}` or `name, plural|select, branches}`.
  void argument() {
    skipSpace();
    final id = _ident.matchAsPrefix(m, i);
    if (id == null) {
      text();
      if (i < n) i++;
      return;
    }
    found.add(id.group(0)!);
    i = id.end;
    skipSpace();
    if (i < n && m[i] == '}') {
      i++;
      return;
    }
    if (i < n && m[i] == ',') i++;
    skipSpace();
    final type = _ident.matchAsPrefix(m, i);
    final kind = type?.group(0) ?? '';
    if (type != null) i = type.end;
    skipSpace();
    if (kind == 'plural' || kind == 'select' || kind == 'selectordinal') {
      if (i < n && m[i] == ',') i++;
      // Branches: a selector (=0, one, teacher, other, offset:1), then {body}.
      while (i < n && m[i] != '}') {
        if (m[i] == '{') {
          i++;
          text();
          if (i < n) i++; // the body's '}'
        } else {
          i++;
        }
      }
      if (i < n) i++;
      return;
    }
    // Other typed arguments ({n, number}, {d, date, …}): skip the rest.
    var depth = 0;
    while (i < n) {
      final c = m[i++];
      if (c == '{') depth++;
      if (c == '}') {
        if (depth == 0) return;
        depth--;
      }
    }
  }
}

/// The merged ARB file contents (locale → JSON text) built from the
/// fragments in [parts]. Throws [L10nError] listing every problem.
Map<String, String> mergeParts(Directory parts) {
  final problems = <String>[];
  // area → locale → decoded fragment
  final byArea = <String, Map<String, Map<String, dynamic>>>{};
  final files = parts.listSync().whereType<File>().toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  for (final f in files) {
    final name = f.uri.pathSegments.last;
    if (!name.endsWith('.arb')) continue;
    final m = _partName.firstMatch(name);
    if (m == null || !locales.contains(m.group(2))) {
      problems.add(
        '$name: expected <area>_<locale>.arb with locale in $locales',
      );
      continue;
    }
    final text = f.readAsStringSync();
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException catch (e) {
      problems.add('$name: invalid JSON (${e.message})');
      continue;
    }
    if (json is! Map<String, dynamic>) {
      problems.add('$name: not a JSON object');
      continue;
    }
    // jsonDecode keeps the last of two equal keys: count them in the text.
    for (final key in json.keys) {
      final n = RegExp('"${RegExp.escape(key)}"\\s*:').allMatches(text).length;
      if (n > 1) problems.add('$name: "$key" is defined $n times');
    }
    (byArea[m.group(1)!] ??= {})[m.group(2)!] = json;
  }

  final merged = {for (final l in locales) l: <String, dynamic>{}};
  final keyArea = <String, String>{};
  for (final area in byArea.keys.toList()..sort()) {
    final perLocale = byArea[area]!;
    for (final l in locales) {
      if (!perLocale.containsKey(l)) {
        problems.add('${area}_$l.arb is missing (every area needs $locales)');
      }
    }
    final en = perLocale[templateLocale] ?? const <String, dynamic>{};
    final prefix = RegExp('^$area[A-Z0-9]');
    final messages = [
      for (final k in en.keys)
        if (!k.startsWith('@')) k,
    ];
    for (final k in en.keys.where((k) => k.startsWith('@'))) {
      if (k.startsWith('@@') || !en.containsKey(k.substring(1))) {
        problems.add('${area}_en.arb: "$k" is metadata without a message');
      } else if (en[k] is! Map) {
        problems.add('${area}_en.arb: "$k" must be an object');
      } else if ((en[k] as Map)['placeholders'] is Map &&
          en[k.substring(1)] is String) {
        // Declared placeholders must be the ones the English text uses: a
        // typo on either side would make gen-l10n invent an Object argument
        // or keep one the text never shows.
        final declared = ((en[k] as Map)['placeholders'] as Map).keys
            .cast<String>()
            .toSet();
        final used = placeholdersIn(en[k.substring(1)] as String);
        final undeclared = used.difference(declared);
        final unused = declared.difference(used);
        if (undeclared.isNotEmpty || unused.isNotEmpty) {
          problems.add(
            '${area}_en.arb: "$k" placeholders don\'t match the text'
            '${undeclared.isEmpty ? '' : ' (used but not declared: ${undeclared.map((p) => '{$p}').join(', ')})'}'
            '${unused.isEmpty ? '' : ' (declared but not used: ${unused.join(', ')})'}',
          );
        }
      }
    }
    for (final k in messages) {
      if (!prefix.hasMatch(k)) {
        problems.add(
          '${area}_en.arb: "$k" must start with "$area" + an upper-case '
          'letter (e.g. ${area}Title)',
        );
      }
      final other = keyArea[k];
      if (other != null) {
        problems.add('"$k" is in both ${other}_en.arb and ${area}_en.arb');
      }
      keyArea[k] = area;
    }
    for (final l in locales) {
      final part = perLocale[l];
      if (part == null) continue;
      for (final entry in part.entries) {
        final k = entry.key;
        if (k.startsWith('@')) {
          if (l != templateLocale) {
            problems.add(
              '${area}_$l.arb: "$k": metadata belongs in ${area}_en.arb only',
            );
          }
          continue;
        }
        final v = entry.value;
        if (v is! String || v.trim().isEmpty) {
          problems.add('${area}_$l.arb: "$k" must be a non-empty string');
          continue;
        }
        if (l != templateLocale) {
          if (!en.containsKey(k)) {
            problems.add('${area}_$l.arb: "$k" is not in ${area}_en.arb');
            continue;
          }
          final enText = en[k];
          final meta = en['@$k'];
          final allowed = {
            if (enText is String) ...placeholdersIn(enText),
            if (meta is Map && meta['placeholders'] is Map)
              ...(meta['placeholders'] as Map).keys.cast<String>(),
          };
          final unknown = placeholdersIn(v).difference(allowed);
          if (unknown.isNotEmpty) {
            problems.add(
              '${area}_$l.arb: "$k" uses ${unknown.map((p) => '{$p}')} '
              'which English doesn\'t have',
            );
          }
        }
        merged[l]![k] = v;
        if (l == templateLocale && en.containsKey('@$k')) {
          merged[l]!['@$k'] = en['@$k'];
        }
      }
      if (l != templateLocale) {
        for (final k in messages) {
          if (!part.containsKey(k)) {
            problems.add('${area}_$l.arb: "$k" is missing (translate it)');
          }
        }
      }
    }
  }
  if (problems.isNotEmpty) throw L10nError(problems);

  const encoder = JsonEncoder.withIndent('  ');
  String encode(String locale, Map<String, dynamic> m) {
    final keys = m.keys.where((k) => !k.startsWith('@')).toList()..sort();
    final out = <String, dynamic>{'@@locale': locale};
    for (final k in keys) {
      out[k] = m[k];
      if (m.containsKey('@$k')) out['@$k'] = m['@$k'];
    }
    return '${encoder.convert(out)}\n';
  }

  return {for (final l in locales) l: encode(l, merged[l]!)};
}

String arbPath(String locale) => '$arbDir/app_$locale.arb';

/// Locales whose committed `app_<locale>.arb` differs from [expected].
List<String> staleLocales(Map<String, String> expected) => [
  for (final e in expected.entries)
    if (!File(arbPath(e.key)).existsSync() ||
        File(arbPath(e.key)).readAsStringSync() != e.value)
      e.key,
];

void main(List<String> args) {
  if (!File('pubspec.yaml').existsSync()) {
    stderr.writeln('merge_l10n: run from the project root');
    exit(2);
  }
  final Map<String, String> expected;
  try {
    expected = mergeParts(Directory(partsDir));
  } on L10nError catch (e) {
    for (final p in e.problems) {
      stderr.writeln('l10n: $p');
    }
    exit(1);
  }
  final stale = staleLocales(expected);
  if (args.contains('--check')) {
    if (stale.isEmpty) return;
    stderr.writeln(
      'l10n: ${stale.map(arbPath).join(', ')} out of date: run '
      '`dart tool/merge_l10n.dart`',
    );
    exit(1);
  }
  for (final l in stale) {
    File(arbPath(l)).writeAsStringSync(expected[l]!);
    stdout.writeln('l10n: wrote ${arbPath(l)}');
  }
  if (stale.isEmpty &&
      !args.contains('--force') &&
      File(genFile).existsSync()) {
    return;
  }
  final r = Process.runSync('flutter', ['gen-l10n'], runInShell: true);
  if (r.exitCode != 0) {
    stderr
      ..write(r.stdout)
      ..write(r.stderr)
      ..writeln('l10n: flutter gen-l10n failed');
    exit(1);
  }
  stdout.writeln('l10n: regenerated lib/l10n/gen/');
}
