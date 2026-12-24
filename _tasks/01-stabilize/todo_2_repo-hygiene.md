# 2. Repo hygiene

**Depends on:** None.

## Summary

Remove copy-paste leftovers and stray files: the Makefile header names another project, `pubspec.lock` is ignored although this package ships an executable, and a task file deletion is uncommitted.

## Files

- Makefile
- .gitignore
- pubspec.lock
- CHANGELOG.md
- _tasks/prompt_placeholder.md (deleted)

## Steps

- [ ] Replace "JholaXL Development" in `Makefile` line 1 with "Flutter App Icons Generator".
- [ ] Run `git ls-files | grep -E 'DS_Store|\.vscode'`; `git rm --cached` any tracked match.
- [ ] Remove `pubspec.lock` from `.gitignore` and commit the lockfile.
- [ ] Commit the deletion of `_tasks/prompt_placeholder.md`.
- [ ] Check `CHANGELOG.md` has an entry for the `pubspec.yaml` version.

## Acceptance

- `grep -ri jhola .` (excluding `.git`) returns nothing.
- `git status` is clean after the commit.
