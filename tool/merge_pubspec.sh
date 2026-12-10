#!/bin/sh
# Git merge driver for pubspec.yaml: a normal three-way merge, except that the
# `version:` line always stays as on the branch being merged into. Merging main
# into teacher then keeps teacher's 0.6.0+N instead of conflicting on it.
#
# One-time setup per clone (git doesn't store driver commands in the repo):
#   git config merge.pubspec-version.name "keep our pubspec version"
#   git config merge.pubspec-version.driver "sh tool/merge_pubspec.sh %O %A %B"
# Without that setup, git falls back to its normal merge.
#
# Usage by git: merge_pubspec.sh BASE OURS THEIRS (result is written to OURS).
set -eu
base=$1 ours=$2 theirs=$3
ours_version=$(grep -m1 '^version:' "$ours" || true)
if [ -n "$ours_version" ]; then
  for f in "$base" "$theirs"; do
    tmp=$(mktemp)
    awk -v v="$ours_version" '/^version:/ && !done { print v; done = 1; next } { print }' "$f" > "$tmp"
    cat "$tmp" > "$f"
    rm -f "$tmp"
  done
fi
exec git merge-file -L ours -L base -L theirs "$ours" "$base" "$theirs"
