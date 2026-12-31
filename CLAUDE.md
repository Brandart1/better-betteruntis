# CLAUDE.md

Rules for Claude working on this repo (locally and in GitHub Actions runs
started by `@claude` or the `claude` label). Architecture: docs/ARCHITECTURE.md;
Untis calls: docs/API.md; translations: docs/L10N.md.

## Every change

- **Version:** bump only the build number in `pubspec.yaml`
  (`version: X.Y.Z+N` → `+N+1`), once per commit. Never change `X.Y.Z`: it
  changes only on a release build, which the owner starts. One `+N` counter is
  shared by the branches `main` and `teacher`: the new N must be above both
  (`tool/check.sh` warns otherwise).
- **Release notes:** add one user-facing line per change to
  `.github/release-notes/next.md` (on `teacher`: `next-teacher.md`), under
  `## New in this release`, in the style of the existing `v*-beta.md` files
  ("Area: what changed, in plain words."). Never edit the `v*.md` files.
- **Checks:** `bash tool/check.sh full` must end with `CHECK: ok` before you
  commit. It formats changed files, merges translations, analyzes and tests.
  Don't `dart format` whole directories.
- **Texts:** every UI text goes into `lib/l10n/parts/<area>_en.arb` and
  `<area>_de.arb` (German per the style and glossary in docs/L10N.md), then
  `dart tool/merge_l10n.dart`. Never edit `lib/l10n/app_*.arb` or
  `lib/l10n/gen/` by hand.
- **Tests:** shared fakes live in `test/helpers/` (see its README); new
  `UntisApi` methods also go into `RoutingUntisApi` and `FakeUntisApi`.
  Screens/routes are listed in `tool/screenshots/` and
  `test/ui/large_text/large_text_test.dart`; update them on route changes.
- Commit message: `X.Y.Z+N: <what changed>`.

## Never

- Tag, create a release or start a build (`release.yml`); edit workflows,
  signing or secrets.
- Change the `X.Y.Z` part of the version, or resolve a `pubspec.yaml` merge
  conflict by taking the other branch's version (`teacher` stays `0.7.0+N`).
- Guess Untis API calls: if a fix needs a server call that docs/API.md doesn't
  describe, say so in the issue instead of inventing one.
- Add a request throttle (removed on purpose; only the 429 retry stays).
- Use 64-bit integer operations in code that runs on the web (dart2js).
- Commit `debug/`, credentials or personal data.

## In GitHub Actions

There is no access to a real Untis login, devices or signing keys: you can
only verify with the test suite. If a change can't be checked that way, say
what the owner should check on a device in the PR description.
