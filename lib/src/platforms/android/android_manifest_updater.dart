/// Edits `AndroidManifest.xml` content.
///
/// Regex-based legacy code, moved unchanged; to be rewritten with
/// `package:xml` in `06-structured-file-hardening/todo_1`.
class AndroidManifestUpdater {
  /// Creates an [AndroidManifestUpdater].
  const AndroidManifestUpdater();

  /// Ensures the `<application` tag has `android:icon="@mipmap/ic_launcher"`.
  ///
  /// If the attribute is missing, it is added. If it references a different
  /// value, it is replaced.
  String ensureIconAttribute(String content) {
    // Pattern to match android:icon with any value inside the <application tag.
    final iconAttrPattern = RegExp(r'android:icon="[^"]*"');
    // Pattern to match the opening <application tag (may span multiple lines).
    final applicationTagPattern = RegExp(r'<application\b');

    if (iconAttrPattern.hasMatch(content)) {
      final existingMatch = iconAttrPattern.firstMatch(content)!;
      final existingAttr = existingMatch.group(0)!;
      if (existingAttr == 'android:icon="@mipmap/ic_launcher"') {
        // Already correct — no changes needed.
        return content;
      }
      // Replace with the correct value.
      return content.replaceFirst(
        iconAttrPattern,
        'android:icon="@mipmap/ic_launcher"',
      );
    }

    // The attribute is not present — add it to the <application tag.
    if (applicationTagPattern.hasMatch(content)) {
      return content.replaceFirst(
        applicationTagPattern,
        '<application\n        android:icon="@mipmap/ic_launcher"',
      );
    }

    // No <application tag found — return content unchanged.
    return content;
  }
}
