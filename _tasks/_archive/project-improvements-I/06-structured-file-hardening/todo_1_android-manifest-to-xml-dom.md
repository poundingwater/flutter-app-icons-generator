✅

# 1. Edit AndroidManifest.xml with package:xml

**Depends on:** 02-tests-and-fixtures/todo_1, 03-file-size-refactors/todo_3

## Summary

Root `AGENTS.md` forbids regex on XML, but the manifest code uses `RegExp(r'android:icon="[^"]*"')` and `RegExp(r'<application\\b')`. Replace them with DOM edits. Gradle files are not XML and stay text-based.

## Files

- lib/src/platforms/android/android_manifest_updater.dart
- lib/src/platforms/android/android_colors_xml_editor.dart (new)
- lib/src/platforms/android/android_resource_writer.dart
- test/platforms/android_manifest_updater_test.dart (new)
- test/platforms/android_colors_xml_editor_test.dart (new)

## Steps

- [x] Write failing tests: add `android:icon` when missing, replace when present, preserve comments and unrelated attributes, handle a multi-line `<application>` tag.
- [x] Implement with `XmlDocument.parse` and edit the `application` element.
- [x] Compare serialized output with the input. If `toXmlString` reformats untouched lines, choose a minimal-diff approach and record why here.
- [x] Run `grep -rn RegExp lib/src/platforms/android` and migrate any remaining XML handling (styles, drawables).
- [x] Note in the Gradle patcher doc comments that Gradle stays text-based.

## Acceptance

- No `RegExp` is applied to XML under `lib/src/platforms/android`.
- Idempotency test passes.

## Decisions

- `toXmlString` drops attribute line breaks (the DOM does not store them). The DOM decides what to change. `parseEvents(withLocation: true)` gives the `<application>` start tag offsets, and only that tag is replaced in the original text. The rest of the file stays byte-identical. A correct manifest is returned untouched.
- `colors.xml` regex moved to `AndroidColorsXmlEditor` (DOM edit, whitespace and comments preserved).
- Remaining `RegExp` under `lib/src/platforms/android` are Gradle only (text-based, documented).
