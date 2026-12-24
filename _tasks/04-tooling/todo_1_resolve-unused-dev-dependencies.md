# 1. Resolve unused dev dependencies

**Depends on:** 02-tests-and-fixtures/todo_4

## Summary

`mockito` and `build_runner` are declared, but no test references `Mock` and no `*.mocks.dart` exists, so `make generate` does nothing. After the new tests exist, keep each package only if it is used.

## Files

- pubspec.yaml
- scripts/build.mk
- .gitignore
- AGENTS.md

## Steps

- [ ] Run `grep -rn "mockito\|Mock\b" test`. If the phase 02 tests used hand-written fakes, remove `mockito`.
- [ ] If `mockito` is removed, remove `build_runner`, the `generate` target in `scripts/build.mk`, and the `*.mocks.dart` ignore line.
- [ ] Remove the matching lines from `AGENTS.md` sections 1, 4.D and 6.
- [ ] Record the decision at the bottom of this file.
- [ ] Run `dart pub get` and `make verify`.

## Acceptance

- Every declared dependency is imported somewhere, or the decision to keep it is written here.
