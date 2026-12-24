# 1. Edit AndroidManifest.xml with package:xml

**Depends on:** 02-tests-and-fixtures/todo_1, 03-file-size-refactors/todo_3

## Summary

Root `AGENTS.md` forbids regex on XML, but the manifest code uses `RegExp(r'android:icon="[^"]*"')` and `RegExp(r'<application\\b')`. Replace them with DOM edits. Gradle files are not XML and stay text-based.

## Files

- lib/src/platforms/android/android_manifest_updater.dart
- test/platforms/android_manifest_updater_test.dart (new)
- test/fixtures/ (AndroidManifest.xml variants)

## Steps

- [ ] Write failing tests: add `android:icon` when missing, replace when present, preserve comments and unrelated attributes, handle a multi-line `<application>` tag.
- [ ] Implement with `XmlDocument.parse` and edit the `application` element.
- [ ] Compare serialized output with the input. If `toXmlString` reformats untouched lines, choose a minimal-diff approach and record why here.
- [ ] Run `grep -rn RegExp lib/src/platforms/android` and migrate any remaining XML handling (styles, drawables).
- [ ] Note in the Gradle patcher doc comments that Gradle stays text-based.

## Acceptance

- No `RegExp` is applied to XML under `lib/src/platforms/android`.
- Idempotency test passes.
