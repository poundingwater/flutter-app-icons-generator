# 01.02 Repo hygiene

- [ ] Status: not started

## Goal
Remove copy-paste leftovers and stray files.

## Steps
1. `Makefile` line 1: replace "JholaXL Development" with "Flutter App Icons Generator".
2. Confirm `.DS_Store` and `.vscode/` are untracked (`git ls-files | grep -E 'DS_Store|\.vscode'`); `git rm --cached` any that are tracked.
3. Decide on `pubspec.lock`: this package ships an executable, so remove it from `.gitignore` and commit it (pub.dev guidance).
4. Commit the deletion of `_tasks/prompt_placeholder.md`.
5. Verify `CHANGELOG.md` has an entry matching `version` in `pubspec.yaml` (`0.2.3-dev`).

## Acceptance criteria
- `git status` is clean after commit.
- No reference to another project name remains (`grep -ri jhola .`).
