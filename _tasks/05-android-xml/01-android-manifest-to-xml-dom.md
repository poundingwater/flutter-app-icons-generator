# 05.01 Edit `AndroidManifest.xml` with `package:xml`

- [ ] Status: not started

## Why
`AGENTS.md` forbids regex on XML. `android_updater.dart` uses `RegExp(r'android:icon="[^"]*"')` and `RegExp(r'<application\b')`.

## Steps
1. Using the `AndroidManifest.xml` fixtures from 03.02, write failing tests for: add `android:icon` when missing, replace when present, add `android:roundIcon` if used, comments and unrelated attributes preserved, tag spelled `<application ...>` across multiple lines.
2. Implement in `android_manifest_updater.dart` using `XmlDocument.parse`, edit the `application` element, serialize with `toXmlString(pretty: false)` to avoid reformatting the user's file. If the DOM serializer changes whitespace, compare diffs and decide whether a minimal-diff approach is required.
3. Apply the same to any other XML edits (`styles.xml`, launch background drawables) found with `grep -rn "RegExp" lib/src/platforms/android`.
4. Gradle files stay text-based (they are not XML). Record the limitation in the file doc comment.

## Acceptance criteria
- No `RegExp` touches XML in `lib/src/platforms/android`.
- Idempotency test green.
