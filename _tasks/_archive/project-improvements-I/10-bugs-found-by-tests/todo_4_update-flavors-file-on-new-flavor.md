✅
# 4. Update lib/flavors.dart when a flavor is added
**Depends on:** None.
## Summary
`FlavorDartGenerator.generate` skips `lib/flavors.dart` when it exists. After a flavor is added to the config, the new `lib/main_<flavor>.dart` references `Flavor.<flavor>`, which the old enum does not define, so the project stops compiling. Found while writing `test/flavors/flavor_dart_generator_test.dart` ("creates only the entry point of a newly added flavor").
## Files
- lib/src/flavors/flavor_dart_generator.dart
- test/flavors/flavor_dart_generator_test.dart
## Steps
- [x] Decide the policy: regenerate `flavors.dart` only while it still matches generated output, otherwise report the missing enum values to the user.
- [x] Implement it and add a test for a user-edited `flavors.dart`.
- [x] Keep the 200-line limit (the file is already 208 lines; see `03-file-size-refactors`).
## Acceptance
- Adding a flavor and re-running never leaves an entry point that references an undefined `Flavor` value.
- `make verify` passes.
