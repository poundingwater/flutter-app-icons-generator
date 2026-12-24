✅
# 1. Split pipeline_runner.dart

**Depends on:** 02-tests-and-fixtures/todo_2, 02-tests-and-fixtures/todo_3

## Summary

`pipeline_runner.dart` has 337 lines. Extract steps so `PipelineRunner` only sequences them, as the pipeline pattern in root `AGENTS.md` requires. No behavior change.

## Files

- lib/src/cli/pipeline_runner.dart
- lib/src/cli/pipeline_step.dart (new)
- lib/src/cli/flavor_platform_configurator.dart (new, from `_configureFlavorPlatformSettings`)
- lib/src/cli/platform_processor.dart (new, from `_processPlatform`)

## Steps

- [x] Define the `PipelineStep` interface.
- [x] Extract each responsibility to its own class.
- [x] Reduce `PipelineRunner.run` to sequencing steps and mapping results to an exit code.
- [x] Touch tests only for imports.

## Acceptance

- Every resulting file is under 200 lines.
- Integration and idempotency tests pass unchanged.
