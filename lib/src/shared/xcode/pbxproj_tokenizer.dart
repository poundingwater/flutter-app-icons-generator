/// Kinds of lexical tokens in a `project.pbxproj` file.
enum PbxTokenType {
  /// `{`.
  leftBrace,

  /// `}`.
  rightBrace,

  /// `(`.
  leftParen,

  /// `)`.
  rightParen,

  /// `=`.
  equals,

  /// `;`.
  semicolon,

  /// `,`.
  comma,

  /// Unquoted string such as an object ID, `isa` value or path.
  bare,

  /// Double-quoted string. [PbxToken.text] includes the quotes.
  quoted,

  /// `/* ... */` or `// ...` comment.
  comment,

  /// Spaces, tabs and newlines.
  whitespace,
}

/// A token with its exact source text and start offset.
///
/// Concatenating the [text] of all tokens reproduces the input byte for byte.
class PbxToken {
  /// Creates a token of [type] with source [text] starting at [offset].
  const PbxToken(this.type, this.text, this.offset);

  /// Lexical kind of this token.
  final PbxTokenType type;

  /// Exact source text.
  final String text;

  /// Start offset in the input.
  final int offset;

  /// Offset just after the last character.
  int get end => offset + text.length;

  /// Whitespace and comments carry no meaning for the object graph.
  bool get isTrivia =>
      type == PbxTokenType.whitespace || type == PbxTokenType.comment;

  @override
  String toString() => '$type($text)@$offset';
}

/// Lossless tokenizer for the old-style ASCII plist used by Xcode.
class PbxprojTokenizer {
  /// Creates a stateless tokenizer.
  const PbxprojTokenizer();

  static const _punctuation = <String, PbxTokenType>{
    '{': PbxTokenType.leftBrace,
    '}': PbxTokenType.rightBrace,
    '(': PbxTokenType.leftParen,
    ')': PbxTokenType.rightParen,
    '=': PbxTokenType.equals,
    ';': PbxTokenType.semicolon,
    ',': PbxTokenType.comma,
  };

  /// Splits [input] into tokens. Never drops or alters characters.
  List<PbxToken> tokenize(String input) {
    final tokens = <PbxToken>[];
    var i = 0;
    while (i < input.length) {
      final c = input[i];
      final int end;

      /// Lexical kind of this token.
      final PbxTokenType type;
      if (_isSpace(c)) {
        end = _scanWhile(input, i, _isSpace);
        type = PbxTokenType.whitespace;
      } else if (_punctuation.containsKey(c)) {
        end = i + 1;
        type = _punctuation[c]!;
      } else if (c == '"') {
        end = _scanQuoted(input, i);
        type = PbxTokenType.quoted;
      } else if (input.startsWith('/*', i)) {
        final close = input.indexOf('*/', i + 2);
        end = close == -1 ? input.length : close + 2;
        type = PbxTokenType.comment;
      } else if (input.startsWith('//', i)) {
        final nl = input.indexOf('\n', i);
        end = nl == -1 ? input.length : nl;
        type = PbxTokenType.comment;
      } else {
        end = _scanBare(input, i);
        type = PbxTokenType.bare;
      }
      tokens.add(PbxToken(type, input.substring(i, end), i));
      i = end;
    }
    return tokens;
  }

  static bool _isSpace(String c) =>
      c == ' ' || c == '\t' || c == '\n' || c == '\r';

  static int _scanWhile(String s, int from, bool Function(String) test) {
    var i = from;
    while (i < s.length && test(s[i])) {
      i++;
    }
    return i;
  }

  /// Returns the index after the closing quote (or end of input if the
  /// string is unterminated), honouring backslash escapes.
  static int _scanQuoted(String s, int from) {
    var i = from + 1;
    while (i < s.length) {
      if (s[i] == r'\') {
        i += 2;
        continue;
      }
      if (s[i] == '"') return i + 1;
      i++;
    }
    return s.length;
  }

  /// A bare string ends at whitespace, punctuation or a comment opener.
  static int _scanBare(String s, int from) {
    var i = from;
    while (i < s.length) {
      final c = s[i];
      if (_isSpace(c) || _punctuation.containsKey(c) || c == '"') break;
      if (i > from && s.startsWith('/*', i)) break;
      i++;
    }
    // Always consume at least one character to guarantee progress.
    return i == from ? from + 1 : i;
  }
}
