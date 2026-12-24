# 1. Final sync of root AGENTS.md

**Depends on:** 04-tooling/todo_1, 04-tooling/todo_2, 05-dry-run/todo_3, 06-structured-file-hardening/todo_2, 07-pbxproj-structural-parsing/todo_3

## Summary

Bring the root `AGENTS.md` in line with decisions made during execution. The interim edits were made in `01-stabilize/todo_3`.

## Files

- AGENTS.md

## Steps

- [ ] Verify the migration doc path is `_tasks/07-pbxproj-structural-parsing/migrate-pbxproj-to-structural-parsing.md`.
- [ ] Update the directory tree: new `core/` writer files, `config/models/`, split `cli/` and `android/` files, `shared/xcode/` and `shared/podfile/` contents, `test/fixtures/`, `test/helpers/`, `test/cli/`, `test/flavors/`, `CHANGELOG.md`, `CONTRIBUTING.md`, `.github/`.
- [ ] Sync the lint list with `04-tooling/todo_2`, the dependency list with `04-tooling/todo_1`, and the test line-limit decision with `03-file-size-refactors/todo_4`.
- [ ] Add the accepted regex exceptions from `06-structured-file-hardening/todo_2`.
- [ ] Add: platform path constants live in `platforms/<x>/`; writers must go through `FileWriter` and support `--dry-run`; changelog entry per user-visible change; single-test command `dart test <path> -n "<name>"`.
- [ ] Say the 2 to 3 bullet limit applies to routine edits, not audits or reviews.
- [ ] Update the pbxproj policy once phase 07 is done (remove "once migrated").

## Acceptance

- Every path and command in `AGENTS.md` exists or runs.
