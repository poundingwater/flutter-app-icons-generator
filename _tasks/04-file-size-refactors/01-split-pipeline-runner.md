# 04.01 Split `cli/pipeline_runner.dart` (337 lines)

- [ ] Status: not started

## Goal
`PipelineRunner` becomes an orchestrator of discrete steps (the pattern `AGENTS.md` requires).

## Steps
1. Read the file and list its responsibilities (config load, validation, flavor setup, per-platform processing, summary).
2. Define `PipelineStep` interface in `cli/` and extract one class per responsibility, e.g. `flavor_platform_configurator.dart` (from `_configureFlavorPlatformSettings`) and `platform_processor.dart` (from `_processPlatform`).
3. `PipelineRunner.run` only sequences steps and maps results to an exit code.

## Acceptance criteria
- Each file under 200 lines. Integration tests unchanged and green.
