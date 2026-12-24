# 2. Resolve unused dev dependencies

**Depends on:** 01-stabilize/todo_1

## Summary

`mockito` and `build_runner` are declared, but no test references `Mock` and no `*.mocks.dart` exists, so `make generate` does nothing. Keep each only if used.

## Files

- pubspec.yaml
- scripts/build.mk
- .gitignore
- AGENTS.md

## Steps

- [ ] Decide `mockito`: use it for `ImageProcessor`, `ImageOptimizer` and `PlatformUpdater` doubles, or remove it and write fakes by hand (no codegen).
- [ ] If `mockito` is removed, remove `build_runner`, the `generate` target in `scripts/build.mk`, and the `*.mocks.dart` ignore line.
- [ ] Record the decision at the bottom of this file.
- [ ] Run `dart pub get` and `make verify`.

## Acceptance

- Every declared dependency is imported somewhere, or the decision to keep it is written here.
