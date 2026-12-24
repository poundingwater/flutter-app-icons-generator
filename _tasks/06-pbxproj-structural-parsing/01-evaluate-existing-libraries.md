# 06.01 Evaluate existing pbxproj libraries

- [ ] Status: not started

## Goal
Decide build vs reuse before writing about 1,200 lines of parser (see task 02).

## Steps
1. Search pub.dev and GitHub for Dart/pbxproj parsers and writers. Check licence, null-safety, Dart 3 support, maintenance activity, and whether they preserve formatting and comments on write.
2. Run each candidate against the fixtures from 03.02: parse, serialize unchanged, assert byte-identical output.
3. Write the decision (library chosen, or "build Option C from task 02") at the bottom of this file with the evidence.

## Acceptance criteria
- Decision recorded. If a library is adopted, task 02 is shortened accordingly.
