/// A replacement of `[start, end)` with [text].
class PbxEdit {
  /// Creates an edit.
  const PbxEdit(this.start, this.end, this.text);

  /// Offset of the first replaced character.
  final int start;

  /// Offset after the last replaced character.
  final int end;

  /// Replacement text.
  final String text;
}

/// Applies non-overlapping [edits] to [source], last offset first.
String applyEdits(String source, List<PbxEdit> edits) {
  final sorted = [...edits]..sort((a, b) => b.start.compareTo(a.start));
  var result = source;
  for (final e in sorted) {
    result = result.replaceRange(e.start, e.end, e.text);
  }
  return result;
}

/// Offset of the start of the line containing [i].
int lineStart(String s, int i) => i == 0 ? 0 : s.lastIndexOf('\n', i - 1) + 1;

/// Leading whitespace of the line containing [i].
String indentOf(String s, int i) {
  final line = s.substring(lineStart(s, i), i);
  return line.substring(0, line.length - line.trimLeft().length);
}

/// Whether only whitespace precedes [i] on its line.
bool startsLine(String s, int i) =>
    s.substring(lineStart(s, i), i).trim().isEmpty;

/// Offset after the newline ending the line of [i], or -1 if other text
/// follows [i] on that line.
int lineEndAfter(String s, int i) {
  final nl = s.indexOf('\n', i);
  if (nl == -1 || s.substring(i, nl).trim().isNotEmpty) return -1;
  return nl + 1;
}

/// Deletes `[start, end)`, together with its whole line when it fills one.
PbxEdit deleteSpan(String s, int start, int end) {
  final lineEnd = lineEndAfter(s, end);
  if (startsLine(s, start) && lineEnd != -1) {
    return PbxEdit(lineStart(s, start), lineEnd, '');
  }
  return PbxEdit(start, end, '');
}
