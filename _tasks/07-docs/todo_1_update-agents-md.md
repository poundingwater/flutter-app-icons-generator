# 1. Update root AGENTS.md

**Depends on:** 02-tooling/todo_1, 02-tooling/todo_2, 04-file-size-refactors/todo_4

## Summary

Align the root `AGENTS.md` with the repo and with decisions from earlier phases.

## Files

- AGENTS.md

## Steps

- [ ] Put section D (Testing) before E (Native File Modification Policy), or rename the letters.
- [ ] Verify the path to the pbxproj migration doc is `_tasks/06-pbxproj-structural-parsing/migrate-pbxproj-to-structural-parsing.md`.
- [ ] Add to the directory tree: `shared/xcode/` and `shared/podfile/` contents, the `*_updater.dart` files, `test/fixtures/`, `test/helpers/`, `CHANGELOG.md`, `CONTRIBUTING.md`, `.github/`.
- [ ] Add an interim pbxproj rule: bug fixes in existing patchers are allowed, new regex operations are not.
- [ ] Extend the native file policy to `AndroidManifest.xml` (`package:xml`). State that Gradle, `.rc` and `.cc` files are text-based and need idempotency tests.
- [ ] Add: platform path constants live in `platforms/<x>/`; idempotency requirement; `--dry-run` support for new writers; fixture-based tests for native files; changelog entry per user-visible change; single-test command `dart test <path> -n "<name>"`.
- [ ] Say the 2 to 3 bullet limit applies to routine edits, not audits or reviews.
- [ ] Sync the lint list, dependency list and test line-limit decision with phases 02 and 04.

## Acceptance

- Every path and command in `AGENTS.md` exists or runs.
