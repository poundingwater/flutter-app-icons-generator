# 1. Evaluate existing pbxproj libraries

**Depends on:** 02-tests-and-fixtures/todo_1

## Summary

Decide whether to adopt a library or build the parser described in `migrate-pbxproj-to-structural-parsing.md` (about 1,200 lines) before writing any parser code.

## Files

- _tasks/07-pbxproj-structural-parsing/todo_1_evaluate-existing-libraries.md (this file, decision recorded)
- test/fixtures/ (pbxproj fixtures)

## Steps

- [ ] Search pub.dev and GitHub for Dart pbxproj parsers. Check licence, Dart 3 support, maintenance and whether they preserve formatting and comments on write.
- [ ] Run each candidate on the fixtures: parse, serialize unchanged, assert byte-identical output.
- [ ] Record the decision and evidence under a "Decision" heading at the bottom.

## Acceptance

- Decision recorded: adopt library X, or build the parser from the migration doc.
