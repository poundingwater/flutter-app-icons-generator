# 4. Improve CI

**Depends on:** 01-stabilize/todo_1, 01-stabilize/todo_2

## Summary

CI runs only on Ubuntu with the stable SDK and bypasses `make verify`. Later phases refactor iOS and macOS code, so CI must run on macOS and on the minimum SDK before those changes start.

## Files

- .github/workflows/verify.yml
- pubspec.yaml
- scripts/test.mk

## Steps

- [x] Add matrix `os: [ubuntu-latest, macos-latest]`.
- [x] Add matrix `sdk: ['3.0.0', stable]`. If 3.0.0 fails to resolve (`xml ^7`, `image ^4.9` may need a newer SDK), raise the `pubspec.yaml` SDK constraint to the real minimum and record it here.
- [x] Replace the three separate steps with `make verify`.
- [x] Add a `make publish-dry-run` step (stable SDK, Ubuntu only).
- [x] Add a `make test-coverage` step and upload the report (no threshold yet).

## Acceptance

- The workflow passes on a PR for every matrix cell.
- The minimum SDK recorded in this file equals `pubspec.yaml`.

## Outcome
- Workflow rewritten: matrix `os` x `sdk`, `make verify`, `make publish-dry-run` (Ubuntu, stable), `make test-coverage` with artifact upload.
- Minimum SDK: `xml ^7.0.1` requires Dart `^3.11.0` (checked on pub.dev), so 3.0.0 cannot resolve. `pubspec.yaml` and the matrix now use 3.11.0.
- Not verified: the workflow has not run on GitHub. The acceptance check (all matrix cells pass on a PR) is still open.
