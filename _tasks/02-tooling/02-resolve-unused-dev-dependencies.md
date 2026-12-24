# 02.02 Resolve unused dev dependencies

- [ ] Status: not started

## Goal
No dependency exists without a user.

## Why
`mockito` and `build_runner` are declared, but no test references `Mock` and no generated `*.mocks.dart` exists. `make generate` is a no-op.

## Steps
1. Choose per package: use or remove.
   - `mockito`: use it for `ImageProcessor`/`ImageOptimizer`/`PlatformUpdater` doubles in the new tests of phase 03, or remove it and hand-write fakes (simpler, no codegen).
   - `build_runner`: remove if `mockito` is removed.
2. If removed: delete from `pubspec.yaml`, the `generate` target in `scripts/build.mk`, the `*.mocks.dart` ignore, and `AGENTS.md` mentions.
3. Run `dart pub get` and `make verify`.

## Acceptance criteria
- Every declared dependency is imported somewhere, or the decision to keep it is written in this file.
