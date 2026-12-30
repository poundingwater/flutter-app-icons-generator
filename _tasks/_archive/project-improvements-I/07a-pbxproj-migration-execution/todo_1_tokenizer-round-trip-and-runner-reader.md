✅

# 1. Tokenizer, round-trip test and Runner Resources reader (M0)

**Depends on:** 07-pbxproj-structural-parsing/todo_2, 02-tests-and-fixtures/todo_4, 05-git-safety-check/todo_1

## Summary

Build the pbxproj tokenizer and a lossless round-trip test, then a read-only reader for the Runner target's `PBXResourcesBuildPhase`. Use the reader in `macos_asset_catalog_linker.dart` to fix the wrong-target bug. Review the plan for the remaining milestones at the end (see Acceptance).

## Files

- _tasks/07-pbxproj-structural-parsing/migrate-pbxproj-to-structural-parsing.md
- lib/src/shared/xcode/pbxproj_tokenizer.dart (new)
- lib/src/shared/xcode/pbxproj_runner_reader.dart (new)
- lib/src/platforms/macos/macos_asset_catalog_linker.dart
- test/shared/xcode/pbxproj_round_trip_test.dart (new)
- test/platforms/macos_asset_catalog_linker_test.dart
- test/fixtures/variants/{ios,macos}/*.pbxproj (read only)

## Steps

- [x] Write `pbxproj_tokenizer.dart`: tokens for `{ } ( ) = ; ,`, bare and quoted strings, `/* */` and `//` comments, with whitespace kept so concatenating tokens reproduces the input.
- [x] Write `pbxproj_round_trip_test.dart`: tokenize then join gives byte-identical output on all 8 fixtures.
- [x] Write `pbxproj_runner_reader.dart`: find the target with `productType = "com.apple.product-type.application"`, follow its `buildPhases` IDs, return the `PBXResourcesBuildPhase` with its source span.
- [x] Use the reader in `macos_asset_catalog_linker.dart` to pick the phase. Remove the first-match phase regex.
- [x] Add regression tests on macOS `with_runner_tests` and `with_extension`: the build file lands only in the Runner phase, including when the phase order in the file is swapped.
- [x] Keep every new file under 200 lines.
- [x] Tick the M0 boxes in the migration doc and record any plan changes in its Status section.

## Acceptance

- Round-trip test is green on all 8 fixtures.
- Existing `macos_asset_catalog_linker_test.dart` cases pass unchanged, plus the new regression tests.
- `make verify` passes.
- The migration doc records whether the plan for M1 to M5 still holds.
