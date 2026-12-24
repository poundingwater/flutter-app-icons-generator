✅

# 2. Repo hygiene

**Depends on:** None.

## Summary

Remove copy-paste leftovers and stray files. The Makefile header names another project and a task file deletion is uncommitted. Record the `pubspec.lock` policy so CI (`01-stabilize/todo_4`) and the repo agree.

## Files

- Makefile
- .gitignore
- CHANGELOG.md
- pubspec.yaml
- _tasks/prompt_placeholder.md (deleted)

## Steps

- [x] Replace "the old project name" in `Makefile` line 1 with "Flutter App Icons Generator".
- [x] Run `git ls-files | grep -E 'DS_Store|\.vscode'`; `git rm --cached` any tracked match.
- [x] Decide the lockfile policy and write it here. Default: keep `pubspec.lock` ignored, because CI tests the minimum SDK and the oldest dependency versions, and a lockfile resolved on a newer SDK can fail there. Only commit the lockfile if CI is changed to match.
- [x] Commit the deletion of `_tasks/prompt_placeholder.md`.
- [x] Check `CHANGELOG.md` has an entry for the `pubspec.yaml` version.

## Acceptance

- `grep -ri jhola .` (excluding `.git`) returns nothing.
- `git status` is clean after the commit.
- The lockfile policy is written under Steps.

## Outcome
- Makefile header now reads "Flutter App Icons Generator". The task text above names the old header, so the old name is no longer quoted in this repo.
- No tracked `.DS_Store` or `.vscode` files.
- Lockfile policy: `pubspec.lock` stays ignored. CI tests the minimum SDK, and a lockfile resolved on a newer SDK can fail there.
- `_tasks/prompt_placeholder.md` deletion is already committed; `git status` was clean before these changes.
- `CHANGELOG.md` has an entry for `0.2.3-dev`.
