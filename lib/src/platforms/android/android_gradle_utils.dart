/// Shared helpers for patching Gradle build scripts (Groovy and Kotlin DSL).
///
/// Gradle scripts are not XML, so this stays text-based.
library;

final RegExp _defaultConfigPattern = RegExp(
  r'defaultConfig\s*\{[^}]*\}',
  dotAll: true,
);

/// Inserts [block] right after the `defaultConfig { }` block in [content].
///
/// Returns `null` when no `defaultConfig` block is found.
String? insertAfterDefaultConfig(String content, String block) {
  final match = _defaultConfigPattern.firstMatch(content);
  if (match == null) return null;
  final insertPos = match.end;
  return '${content.substring(0, insertPos)}\n\n$block${content.substring(insertPos)}';
}

/// Removes a named block (e.g. `productFlavors { ... }`) from [content]
/// using brace-counting so that arbitrarily nested blocks are handled
/// correctly.
///
/// Whitespace before the block keyword and the newline after the closing
/// brace are also removed.
String removeBlockByBraceCounting(String content, String blockName) {
  final blockStart = RegExp('\\s*$blockName\\s*\\{');
  final match = blockStart.firstMatch(content);
  if (match == null) return content;
  // Walk forward from the opening `{` counting braces.
  final openBraceIndex = content.indexOf('{', match.start);
  var depth = 0;
  var endIndex = openBraceIndex;
  for (var i = openBraceIndex; i < content.length; i++) {
    final ch = content[i];
    if (ch == '{') {
      depth++;
    } else if (ch == '}') {
      depth--;
      if (depth == 0) {
        endIndex = i + 1;
        break;
      }
    }
  }
  // Consume the rest of the closing-brace line, including one newline.
  // The inserted block is preceded by a blank line, which the leading `\s*`
  // of the match removes, so remove-then-insert restores the same text.
  while (endIndex < content.length &&
      (content[endIndex] == ' ' || content[endIndex] == '\t')) {
    endIndex++;
  }
  if (content.startsWith('\r\n', endIndex)) {
    endIndex += 2;
  } else if (endIndex < content.length && content[endIndex] == '\n') {
    endIndex++;
  }
  return '${content.substring(0, match.start)}${content.substring(endIndex)}';
}
