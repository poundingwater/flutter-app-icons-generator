✅

# 1. Resolve source images against the project root

**Depends on:** None.

## Summary

Found in `09-release-readiness/todo_4`. With `--project-root <dir>` run from another directory, every source image fails with `Source image not found: assets/...`, because `PlatformProcessor.process` builds `File(resolvedIcon.foregroundPath!)` relative to the CWD. The run still exits 0 ("Generated 0 files"), and `FlavorPlatformConfigurator` still patches `build.gradle.kts`, both `project.pbxproj` files, `Info.plist` and `lib/main.dart`, leaving the project half-configured with no icons.

## Files

- lib/src/cli/platform_processor.dart
- lib/src/cli/generate_assets_step.dart
- lib/src/cli/pipeline_runner.dart
- lib/src/core/default_image_processor.dart
- lib/src/core/splash_generator.dart
- test/cli/pipeline_runner_test.dart
- test/integration/pipeline_test.dart
- CHANGELOG.md

## Steps

- [x] Resolve relative `foreground`, `background` and splash `image` paths against `projectRoot` (absolute paths unchanged), in one place, before validation and before the image processor reads them.
- [x] Record a missing source as an error in `context.errors` so the exit code is non-zero.
- [x] Stop the pipeline before `FlavorPlatformConfigurator` when any source is missing, so native files are not patched.
- [x] Integration test: run the pipeline with `projectRoot` set to a temp dir while the CWD is elsewhere; icons are generated.
- [x] Test: a missing source returns a non-zero exit code and leaves native files unchanged.
- [x] CHANGELOG entry.

## Acceptance

- `dart run flutter_app_icons_generator -p /path/to/app` from any directory gives the same output as running inside the app.
- A missing source image exits non-zero and changes no files.
- `make verify` passes.
