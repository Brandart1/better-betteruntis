#!/bin/sh
# Format, analyze and test with short output (only failures and a summary),
# so a check doesn't flood an agent's context.
#
# Output is streamed: every step announces itself when it starts and prints
# failures as they happen, so a slow run and a hung one look different. The
# last line is always "CHECK: ok" or "CHECK: FAILED (<failed steps>)", so a
# `tail` still shows why. Analyzer errors stop the run before the tests
# (warnings and infos don't); long test runs print a progress line every 100
# passed tests.
#
#   tool/check.sh          changed files only: format them, analyze, then the
#                          tests that import a changed lib file (plus changed
#                          tests)
#   tool/check.sh full     the same, then the whole test suite
#
# "Changed" = differs from HEAD, plus untracked files. Only changed files are
# formatted (formatting all of lib/ and test/ touches unrelated files).
set -u
cd "$(dirname "$0")/.."
export PATH=/opt/flutter/bin:$PATH
# The tools' "running as root" banner is noise here.
export BOT=true CI=true

changed=$( (git diff --name-only HEAD; git ls-files --others --exclude-standard) \
  | sort -u | grep '\.dart$' | while read -r f; do [ -f "$f" ] && echo "$f"; done)

status=0
failed=""  # names of the failed steps, repeated on the last line
if [ -n "$changed" ]; then
  # shellcheck disable=SC2086
  dart format $changed | grep -v '^Formatted [0-9]* files' | sed 's/^/format: /'
fi

# Tests share fakes through test/helpers/, never by importing another test.
if bad=$(grep -rn --include='*.dart' "^import '[^:']*_test\.dart'" test); then
  echo "$bad" | sed 's/^/test imports a test (move the shared part to test\/helpers\/): /'
  status=1 failed="$failed test-imports"
fi

# Version (warnings only, docs: one +N counter across main and teacher; the
# teacher's X.Y.Z stays above main's). Compares with the pushed branches.
ver_of() { git show "$1:pubspec.yaml" 2>/dev/null | sed -n 's/^version: *//p'; }
cur=$(sed -n 's/^version: *//p' pubspec.yaml)
if [ -n "$(git status --porcelain)" ]; then
  top=0
  for b in origin/main origin/teacher; do
    n=$(ver_of "$b" | sed 's/.*+//')
    [ -n "$n" ] && [ "$n" -gt "$top" ] && top=$n
  done
  if [ "${cur##*+}" -le "$top" ]; then
    echo "version: WARNING $cur is not above the highest pushed build +$top: bump to +$((top + 1)) before committing"
  fi
fi
if [ "$(git rev-parse --abbrev-ref HEAD)" = teacher ]; then
  main_name=$(ver_of origin/main | sed 's/+.*//')
  cur_name=${cur%%+*}
  if [ -n "$main_name" ] && [ "$(printf '%s\n%s\n' "$cur_name" "$main_name" | sort -V | tail -1)" = "$main_name" ]; then
    echo "version: WARNING teacher $cur_name is not above main's $main_name (merge conflict resolved the wrong way?)"
  fi
fi

# Translations: merge lib/l10n/parts/ into lib/l10n/app_*.arb and regenerate
# lib/l10n/gen/ when they changed (docs/L10N.md). Broken parts (missing
# German, duplicate keys, …) stop the run: the code would use stale strings.
if ! out=$(dart tool/merge_l10n.dart 2>&1); then
  echo "$out" | grep -v '^Running build hooks' | head -40
  echo "CHECK: FAILED (l10n)"
  exit 1
fi
echo "$out" | grep '^l10n:'

echo "ANALYZE: running..."
if ! out=$(flutter analyze 2>&1); then
  echo "$out" | grep -E '^\s*(error|warning|info) ' | head -40
  echo "ANALYZE: issues found"
  status=1 failed="$failed analyze"
  # Errors mean the tests won't compile either: don't wait for them.
  if echo "$out" | grep -qE '^\s*error '; then
    echo "TESTS: skipped (analyzer errors)"
    echo "CHECK: FAILED (analyze errors)"
    exit 1
  fi
else
  echo "ANALYZE: ok"
fi

# Prints failing tests (name, expectation, our stack line) as they fail, then
# the summary. Returns 0 only if all tests passed.
run_tests() {
  log=$(mktemp)
  # A hung test fails after 120 s instead of blocking the run.
  flutter test -r expanded --timeout 120s "$@" 2>&1 | awk '
    /\[E\]$/ { print; fflush(); fail=1; n=0; next }
    fail && /(Expected|Actual|Which|Error|Exception|test\/[^ ]*\.dart [0-9]+:[0-9]+)/ { print "    " $0; fflush(); if (++n > 12) fail=0; next }
    /^[0-9:]+ \+[0-9]+.*: (Some tests failed|All tests passed)/ { print; fflush(); fail=0; next }
    # Progress every 100 passed tests, so a long run shows it is moving.
    match($0, /^[0-9:]+ \+[0-9]+/) {
      p = substr($0, RSTART, RLENGTH); sub(/^[0-9:]+ \+/, "", p)
      if (p + 0 >= next_p + 100) { next_p = p - p % 100; print "  ... " p " passed"; fflush() }
    }
    /No tests ran|Compilation failed/ { print; fflush() }
  ' | tee "$log"
  grep -q 'All tests passed' "$log"; rc=$?
  # Repeat the failed tests' names after the summary, so a `tail` shows them.
  if grep -q '\[E\]$' "$log"; then
    echo "FAILED TESTS:"
    grep '\[E\]$' "$log" | sed -E 's/^[0-9:]+ \+[0-9]+( ~[0-9]+)?( -[0-9]+)?: //; s/ \[E\]$//; s/^/  /' | sort -u
  fi
  rm -f "$log"
  return $rc
}

tests=$(echo "$changed" | grep '^test/.*_test\.dart$' || true)
for f in $(echo "$changed" | grep '^lib/' || true); do
  rel=${f#lib/}
  tests="$tests
$(grep -rl --include='*_test.dart' -e "package:better_betteruntis/$rel'" -e "/$(basename "$f")'" test 2>/dev/null)"
done
tests=$(echo "$tests" | grep . | sort -u | while read -r t; do [ -f "$t" ] && echo "$t"; done)

if [ -n "$tests" ]; then
  echo "TESTS (affected, $(echo "$tests" | wc -l) files):"
  # shellcheck disable=SC2086
  run_tests $tests || { status=1 failed="$failed affected-tests"; }
fi

if [ "${1:-}" = full ]; then
  echo "TESTS (full suite):"
  run_tests || { status=1 failed="$failed full-suite"; }
fi

[ $status = 0 ] && echo "CHECK: ok" || echo "CHECK: FAILED (${failed# })"
exit $status
