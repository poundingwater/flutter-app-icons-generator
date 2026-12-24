✅
# 2. Validate flavor names
**Depends on:** None.
## Summary
`FlavorParser.parseFlavors` accepts any YAML key as a flavor name. `FlavorDartGenerator` writes the name into `lib/flavors.dart` as an enum value and into the file name `lib/main_<flavor>.dart`, so `my-flavor` or `1st` produces Dart that does not compile. Found while writing `test/flavors/flavor_parser_test.dart` (`02-tests-and-fixtures/todo_3`).
## Files
- lib/src/flavors/flavor_parser.dart
- lib/src/config/config_validator.dart
- test/flavors/flavor_parser_test.dart
## Steps
- [x] Reject flavor names that do not match `^[a-z][a-zA-Z0-9]*$` with a `ConfigParseException` that names the flavor.
- [x] Reject names that are Dart reserved words (`default`, `class`, ...).
- [x] Remove the `skip:` from the matching tests in `flavor_parser_test.dart`.
## Acceptance
- Invalid names fail at config parsing with a clear message.
- `make verify` passes.
