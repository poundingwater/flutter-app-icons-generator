# 2. Parser foundation: section parser and object model (M1)

**Depends on:** 1

## Summary

Add the section parser and the object model on top of the tokenizer, so every object in a pbxproj is addressable by ID with its source span. Round-trip stays byte-identical.

## Files

- lib/src/shared/xcode/pbxproj_section_parser.dart (new)
- lib/src/shared/xcode/pbxproj_object.dart (new)
- lib/src/shared/xcode/pbxproj_serializer.dart (new, unmodified-output path only)
- test/shared/xcode/pbxproj_section_parser_test.dart (new)
- test/shared/xcode/pbxproj_round_trip_test.dart
- lib/src/shared/exceptions.dart
- test/fixtures/variants/{ios,macos}/ (new real-world fixtures)

## Steps

- [ ] Write `pbxproj_object.dart`: `PbxObject` with `id`, `comment`, `isa`, `fields`, and the source span.
- [ ] Write `pbxproj_section_parser.dart`: parse `Begin/End X section` blocks into objects. Handle quoted strings with spaces, backslashes and unicode, arrays with and without trailing commas, and single-line objects.
- [ ] Write `pbxproj_serializer.dart` for unmodified documents. Switch the round-trip test to parse then serialize.
- [ ] Add real-world pbxproj fixtures under `test/fixtures/variants/{ios,macos}/` (CocoaPods-integrated, Swift Package Manager, older `objectVersion`, extension targets). Use files from projects whose license allows it, or sanitized copies. Add them to the round-trip test.
- [ ] Make parse failures fail closed: throw a typed exception from `lib/src/shared/exceptions.dart` with the file path and position, never return a partial model. Test with truncated and malformed inputs.
- [ ] Add parser tests on single-target, multi-target, extension and flavored fixtures.
- [ ] Keep every file under 200 lines.

## Acceptance

- Parse then serialize is byte-identical on all 8 fixtures.
- Round-trip is green on the real-world fixtures too.
- Malformed input throws the typed exception and no partial result escapes.
- Tests assert object counts and `isa` values for each fixture.
- `make verify` passes.
