import 'dart:io';

/// Rewrites `lib/main.dart` so `main()` returns `FutureOr<void>`.
abstract final class FlavorMainDartUpdater {
  /// Updates `lib/main.dart` to use `FutureOr<void>` return type on `main()`.
  ///
  /// This is required so flavor entry points can `await runner.main()`.
  /// Also adds `import 'dart:async';` if not already present.
  ///
  /// Returns `true` if the file was modified, `false` if already correct.
  static bool update(File mainFile) {
    var content = mainFile.readAsStringSync();
    var modified = false;

    // Match common main() signatures that need updating.
    // Handles: void main(), Future<void> main(), main()
    final mainPattern = RegExp(
      r'^((?:void|Future<void>)\s+)?main\s*\(\s*\)',
      multiLine: true,
    );

    if (!mainPattern.hasMatch(content)) {
      // Can't find a recognizable main() — leave it alone.
      return false;
    }

    // Check if it already uses FutureOr<void>.
    if (content.contains(RegExp(r'FutureOr<void>\s+main\s*\('))) {
      // Already correct — just ensure dart:async import is present.
      if (!content.contains("import 'dart:async'")) {
        content = "import 'dart:async';\n\n$content";
        mainFile.writeAsStringSync(content);
        return true;
      }
      return false;
    }

    // Replace the return type with FutureOr<void>.
    content = content.replaceFirst(mainPattern, 'FutureOr<void> main()');
    modified = true;

    // Add `import 'dart:async';` if not present.
    if (!content.contains("import 'dart:async'")) {
      // Insert at the top, before other imports.
      final firstImportMatch = RegExp(
        r"^import\s+'",
        multiLine: true,
      ).firstMatch(content);
      if (firstImportMatch != null) {
        content =
            content.substring(0, firstImportMatch.start) +
            "import 'dart:async';\n\n" +
            content.substring(firstImportMatch.start);
      } else {
        content = "import 'dart:async';\n\n$content";
      }
      modified = true;
    }

    if (modified) {
      mainFile.writeAsStringSync(content);
    }
    return modified;
  }
}
