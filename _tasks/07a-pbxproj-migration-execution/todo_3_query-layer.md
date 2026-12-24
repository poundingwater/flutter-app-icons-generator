# 3. Query layer in PbxprojFile (M2)

**Depends on:** 2

## Summary

Add `PbxprojFile` with the query methods from the migration doc, independent of section ordering.

## Files

- lib/src/shared/xcode/pbxproj_file.dart (new)
- lib/src/shared/xcode/pbxproj_runner_reader.dart (fold into `PbxprojFile` or delegate)
- test/shared/xcode/pbxproj_file_query_test.dart (new)

## Steps

- [ ] Implement `load`, `findNativeTarget(productType:)`, `findNativeTargetByName`, `resourcesBuildPhase`, `sourcesBuildPhase`, `findFileReference(path:)`, `findBuildFile(fileRefId:)`, `section`, `getField`.
- [ ] Test each method on all 8 fixtures, including a copy with sections reordered.
- [ ] Confirm `findNativeTarget` returns Runner, not RunnerTests or an extension.
- [ ] Keep every file under 200 lines.

## Acceptance

- Query tests green on all fixtures.
- `make verify` passes.
