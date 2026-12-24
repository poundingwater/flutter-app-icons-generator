✅
# 3. Query layer in PbxprojFile (M2)

**Depends on:** 2

## Summary

Add `PbxprojFile` with the query methods from the migration doc, independent of section ordering.

## Files

- lib/src/shared/xcode/pbxproj_file.dart (new)
- lib/src/shared/xcode/pbxproj_runner_reader.dart (fold into `PbxprojFile` or delegate)
- test/shared/xcode/pbxproj_file_query_test.dart (new)

## Steps

- [x] Implement `load`, `findNativeTarget(productType:)`, `findNativeTargetByName`, `resourcesBuildPhase`, `sourcesBuildPhase`, `findFileReference(path:)`, `findBuildFile(fileRefId:)`, `section`, `getField`.
- [x] Test each method on all 8 fixtures, including a copy with sections reordered.
- [x] Confirm `findNativeTarget` returns Runner, not RunnerTests or an extension.
- [x] Keep every file under 200 lines.

## Acceptance

- Query tests green on all fixtures.
- `make verify` passes.

## Notes

- `PbxprojFile` (109 lines) wraps `PbxprojDocument`. Extra helpers: `parse`, `objectById`, `runnerResourcesPhase()`.
- `PbxprojRunnerReader` is kept for now, because it tolerates fragments that the strict parser rejects, and the macOS linker still uses it. `PbxprojFile.runnerResourcesPhase()` returns identical offsets (tested on all fixtures). Task 5 switches the linker over.
- The two sanitized extra fixtures name the app target `App` and `cocoapods_legacy` has no Resources phase, so they get only the generic checks.
- Format, analyze and tests pass (313 tests). `make verify` itself was killed by the tool's session hangup, so the three steps were run directly.
