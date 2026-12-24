✅ # 3. Remove updater downcasts in PipelineRunner
**Depends on:** None.
## Summary
With flavors configured, `PipelineRunner._configureFlavorPlatformSettings` casts `PlatformUpdater` to `AndroidUpdater`, `IosUpdater` and `MacosUpdater`. An injected fake updater throws a `TypeError`, so the flavor path cannot be tested with test doubles. This breaks the dependency-inversion rule in `AGENTS.md`. Found while writing `test/cli/cli_runner_test.dart`.
## Files
- lib/src/cli/flavor_platform_configurator.dart (the casts lived here, not in pipeline_runner.dart)
- lib/src/core/flavor_aware_updater.dart (new)
- lib/src/platforms/{android,ios,macos}/*_updater.dart
- lib/src/core/platform_updater.dart
- test/cli/cli_runner_test.dart
## Steps
- [x] Add a `FlavorAwareUpdater` interface in `core/` with `configureFlavors(projectRoot, flavors)`.
- [x] Implement it in the Android, iOS and macOS updaters and call it from the pipeline through the interface.
- [x] Switch the flavor test in `cli_runner_test.dart` to a fake updater.
## Acceptance
- No `as AndroidUpdater` / `as IosUpdater` / `as MacosUpdater` casts remain in `lib/src/cli/`.
- `make verify` passes.
