# 2. pubspec metadata and pub.dev score

**Depends on:** 01-stabilize/todo_4, 09-release-readiness/todo_1

## Summary

Maximize the pub.dev score and make the package page correct. `pubspec.yaml` URLs point to `github.com/poundingwater/flutter-app-icons-generator`, which matches the git remote; confirm the repository is public and the URLs resolve. The description is 148 characters (pub.dev wants 60 to 180).

## Files

- pubspec.yaml
- LICENSE
- example/example.dart
- .github/workflows/verify.yml

## Steps

- [ ] Verify `homepage`, `repository`, `issue_tracker` return HTTP 200 for an anonymous user.
- [ ] Add `topics:` (at most 5, for example `flutter`, `icons`, `cli`, `splash-screen`, `flavors`) and `screenshots:` if useful. Check the current pubspec spec at https://dart.dev/tools/pub/pubspec.
- [ ] Add `platforms:` only if needed for the package listing; for a CLI the default is fine.
- [ ] Run `dart pub global activate pana && dart pub global run pana .`; record the score and fix every deduction.
- [ ] Confirm `dart pub publish --dry-run` reports 0 warnings.
- [ ] Confirm `example/example.dart` runs and compiles with `dart analyze example`.
- [ ] Confirm the licence is OSI-approved and named in `LICENSE`.

## Acceptance

- pana score is 160/160, or each missing point is explained here.
- `make publish-dry-run` has 0 warnings.
