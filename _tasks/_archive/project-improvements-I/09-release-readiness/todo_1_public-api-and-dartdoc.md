✅

# 1. Public API surface and dartdoc

**Depends on:** 03-file-size-refactors/todo_4, 04-tooling/todo_2

## Summary

`lib/flutter_app_icons_generator.dart` exports 20 files, including internals such as `CliRunner`, printers and `LaunchJsonGenerator`. After 1.0.0, every exported symbol is a compatibility promise. Decide the public surface now and document it. Narrowing exports is a breaking change, so get explicit approval before applying it (root `AGENTS.md` forbids public API changes without it).

## Files

- lib/flutter_app_icons_generator.dart
- lib/src/ (doc comments)
- bin/flutter_app_icons_generator.dart

## Steps

- [x] List every exported symbol and classify it: needed by library users, or CLI-internal.
- [x] Present the proposed export list to the user and get approval. Record the decision here.
- [x] Apply: remove CLI-internal exports (the executable imports from `src/` directly), or keep them and accept the promise.
- [x] Document every remaining public member (`public_member_api_docs` is enabled in `04-tooling/todo_2`).
- [x] Run `dart doc` and fix all warnings (broken references, unresolved `[Name]` links).
- [x] Remove the deprecated `library flutter_app_icons_generator;` directive if the analyzer flags it.

## Decision (approved)

Kept: config models, `ConfigParser`, `YamlConfigParser` (added so the parser interface is usable), exceptions, `Platform` only (size tables made internal), `Logger` (used by config models and `AssetCleaner`), `IconGenerator`, `SplashGenerator`, `AssetCleaner`, `ImageProcessor`, `ImageOptimizer`, `PlatformUpdater`, `FlavorConfig`, `FlavorParser`.
Removed: `CliRunner`, `ConfigPrinter`/`YamlConfigPrinter`, `FlavorPrinter`, `LaunchJsonGenerator`, `FlavorDartGenerator`/`FlavorDartResult`, and the `*Sizes` classes.
`example/example.dart` now uses `YamlConfigParser`. Unresolved dartdoc references fixed. `dart doc --dry-run`: 0 warnings.

## Acceptance

- `dart doc` finishes with 0 warnings.
- The export list is approved and recorded.
- `make verify` passes.
