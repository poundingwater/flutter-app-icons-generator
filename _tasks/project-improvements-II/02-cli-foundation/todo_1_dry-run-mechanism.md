# 1. Decide and build the dry-run mechanism
**Depends on:** 01-foundation/todo_2.
## Summary
`--dry-run` must list every file that would change without writing. About 45 files in `lib/` use `File` or `Directory` directly. Choose the mechanism before more generators are written, so new code follows it.
## Files
- lib/src/cli/pipeline_runner.dart
- lib/src/cli/platform_processor.dart
- lib/src/cli/source_path_resolver.dart
- lib/src/cli/git_status_step.dart
- lib/src/cli/dry_run/project_sandbox.dart (new)
- lib/src/cli/dry_run/sandbox_differ.dart (new)
- test/cli/dry_run/ (new)
## Steps
- [ ] Count the files that touch `File` or `Directory` (`grep -rlE "File\(|Directory\(" lib`) and record the number.
- [ ] Decide and record. Option A (recommended): run the real pipeline on a temporary copy of the project (skip `.git`, `.dart_tool`, `build`, `Pods`, `node_modules`; link large read-only assets instead of copying) and diff the copy against the original. Generators stay unchanged, so the preview matches a real run. Option B: inject a `FileSystem` abstraction (for example `package:file`) into all 45 files. It is exact by construction but touches every generator and every test.
- [ ] Implement the chosen option: `ProjectSandbox` (create, run, always delete in `finally`) and `SandboxDiffer` (added, modified, removed, with paths relative to the project root).
- [ ] Make `GitStatusStep` and `SourcePathResolver` use the real root for reads that must not move.
- [ ] Tests: the original tree is byte-identical after a run, the diff lists a known set of files, and the sandbox is removed after an exception.
- [ ] Run `make verify`.
## Acceptance
- A function exists that returns the file changes a run would make and writes nothing to the project.
- The decision and the reason are recorded here.
- `make verify` passes.
