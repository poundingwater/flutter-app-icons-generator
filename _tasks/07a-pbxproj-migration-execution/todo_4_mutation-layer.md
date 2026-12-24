# 4. Mutation layer (M3)

**Depends on:** 3

## Summary

Add mutations that preserve surrounding formatting and produce files Xcode can open.

## Files

- lib/src/shared/xcode/pbxproj_file.dart
- lib/src/shared/xcode/pbxproj_serializer.dart
- lib/src/shared/xcode/pbxproj_id_generator.dart (new)
- test/shared/xcode/pbxproj_file_mutation_test.dart (new)
- test/property/pbxproj_property_test.dart (new)

## Steps

- [ ] Implement `addObject`, `removeObject`, `addToArrayField`, `removeFromArrayField`, `setField`, `save`.
- [ ] `removeObject` also removes the ID from every referencing array (no orphans).
- [ ] Create the `Begin/End X section` block when a section is missing.
- [ ] Generate unique 24-char uppercase hex IDs that do not collide with existing IDs.
- [ ] Test that a mutation followed by the inverse mutation returns the original bytes, and that applying the same mutation twice changes nothing the second time.
- [ ] Make `save()` safe: serialize, re-parse the result and compare the object count and IDs against the in-memory model, write to a temporary file in the same directory, then rename over the original. If any check fails, leave the original untouched and throw the typed exception.
- [ ] Add `glados` property tests in `test/property/`: parse then serialize is the identity, and applying any mutation twice equals applying it once.
- [ ] Keep every file under 200 lines. Split the serializer if needed.

## Acceptance

- Mutation tests green on all fixtures.
- A simulated failure during `save()` leaves the original file byte-identical.
- Property tests green.
- `make verify` passes.
