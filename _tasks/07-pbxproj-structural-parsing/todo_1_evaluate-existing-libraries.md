✅

# 1. Evaluate existing pbxproj libraries

**Depends on:** 02-tests-and-fixtures/todo_1

## Summary

Decide whether to adopt a library or build the parser described in `migrate-pbxproj-to-structural-parsing.md` (about 1,200 lines) before writing any parser code.

## Files

- \_tasks/07-pbxproj-structural-parsing/todo_1_evaluate-existing-libraries.md (this file, decision recorded)
- test/fixtures/ (pbxproj fixtures)

## Steps

- [x] Search pub.dev and GitHub for Dart pbxproj parsers. Check licence, Dart 3 support, maintenance and whether they preserve formatting and comments on write.
- [x] Run each candidate on the fixtures: parse, serialize unchanged, assert byte-identical output.
- [x] Record the decision and evidence under a "Decision" heading at the bottom.

## Acceptance

- Decision recorded: adopt library X, or build the parser from the migration doc.

## Decision

**Build the parser described in `migrate-pbxproj-to-structural-parsing.md`. Adopt no library.**

Tested against the 8 fixtures in `test/fixtures/variants/{ios,macos}/` (`default`, `flavored`, `with_extension`, `with_runner_tests`). Each fixture was parsed, serialized unchanged and compared byte for byte. The scratch project was `/tmp/eval` and is not committed. Package metadata comes from the pub.dev API.

| Package          | Version | Licence     | Dart / dependencies                                                                                     | Byte-identical round trip          |
| ---------------- | ------- | ----------- | ------------------------------------------------------------------------------------------------------- | ---------------------------------- |
| `xcode_parser`   | 2.1.0   | MIT         | `^3.4.0`, only `collection`                                                                             | 3 of 8 (all iOS except `flavored`) |
| `dart_xcodeproj` | 0.4.0   | MIT         | `>=3.11.0`, 7 dependencies including `args`, `mason_logger`, `yaml_writer`, `propertylistserialization` | 0 of 8                             |
| `xcodeproj`      | 0.2.4+3 | MIT         | `>=3.0.0`, requires `xml ^6`                                                                            | Not run                            |
| `xcodeproj_plus` | 0.3.5   | MIT         | `>=3.0.0`, last release 2024-04                                                                         | Not run                            |
| `xcode_parser1`  | 1.2.1   | not checked | Fork of `xcode_parser`, last release 2024-10, 0 likes                                                   | Not run                            |

Findings:

- `xcode_parser` (949 lines, the closest fit) fails on 5 of 8 fixtures.
  - On all four macOS fixtures, serialization drops the `PBXProject` section and misplaces a closing `};`. This corrupts the project. macOS is where `macos_pbxproj_patcher.dart` needs the migration.
  - On iOS `flavored`, it drops blank lines between entries.
- `dart_xcodeproj` regenerates the file from its object model, so a plain open and save changes it.
  - It deletes empty sections such as `PBXContainerItemProxy` and `PBXTargetDependency`.
  - It rewrites comments. For example, `XCLocalSwiftPackageReference "Flutter/ephemeral/Packages/FlutterGeneratedPluginSwiftPackage"` became `"FlutterGeneratedPluginSwiftPackage"`.
  - It takes the project name in comments from the directory name (`PBXProject "Runner"` became `"R"` in my temp directory).
  - These diffs would land in users' projects and break the idempotency and minimal-diff goals in `AGENTS.md` section 4D.
  - It is a 0.x API with a heavy dependency tree for a CLI.
- `xcodeproj` and `xcodeproj_plus` were rejected without a fixture run.
  - `xcodeproj` needs `xml ^6`, this project uses `xml ^7`, and pub could not resolve both together.
  - `xcodeproj_plus` is a fork of `xcodeproj` that has not been updated since 2024-04. Its design is the same.
- The requirement is to edit a few nodes (`buildSettings`, build phases, configuration lists) and leave every other byte untouched. No candidate provides a lossless syntax tree that preserves comments and whitespace.

Next: `todo_2_update-migration-doc.md` proceeds with the build-it-ourselves plan. Test the new parser with the same 8-fixture byte-identical round trip.
