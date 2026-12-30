import '../exceptions.dart';
import 'pbxproj_document.dart';
import 'pbxproj_object.dart';
import 'pbxproj_tokenizer.dart';

/// Parses a whole `project.pbxproj` into a [PbxprojDocument].
///
/// Fails closed: any syntax problem throws [PbxprojParseException] and no
/// partial document is returned.
class PbxprojSectionParser {
  /// Creates a stateless parser.
  const PbxprojSectionParser();

  /// Parses [source]. [path] is only used in error messages.
  PbxprojDocument parse(String source, {String path = '<memory>'}) {
    final tokens = const PbxprojTokenizer().tokenize(source);
    final run = _Run(source, path, tokens);
    final root = run.parseRoot();
    return PbxprojDocument(
      path: path,
      tokens: tokens,
      root: root,
      objects: run.readObjects(root),
    );
  }
}

class _Run {
  _Run(this.source, this.path, List<PbxToken> tokens) {
    for (final t in tokens) {
      if (t.type == PbxTokenType.comment) {
        _checkComment(t);
        if (_sig.isNotEmpty) {
          _comments.putIfAbsent(_sig.length - 1, () => _commentText(t.text));
        }
      } else if (t.type != PbxTokenType.whitespace) {
        if (t.type == PbxTokenType.quoted) _checkQuoted(t);
        _sig.add(t);
      }
    }
  }

  final String source;
  final String path;
  final List<PbxToken> _sig = [];
  final Map<int, String> _comments = {};
  int _pos = 0;

  PbxDict parseRoot() {
    final value = _value();
    if (value is! PbxDict) _fail('Top level must be a dictionary', 0);
    if (_pos < _sig.length) _fail('Unexpected content after document', _at);
    return value;
  }

  Map<String, PbxObject> readObjects(PbxDict root) {
    final dict = root.entries['objects'];
    if (dict is! PbxDict) _fail('Missing "objects" dictionary', 0);
    final result = <String, PbxObject>{};
    for (final entry in dict.entries.entries) {
      final body = entry.value;
      if (body is! PbxDict) _fail('${entry.key} is not a dict', body.start);
      final isa = body.string('isa');
      if (isa == null) _fail('Object ${entry.key} has no isa', body.start);
      result[entry.key] = PbxObject(
        id: entry.key,
        comment: dict.keyComments[entry.key],
        isa: isa,
        body: body,
        start: dict.entrySpans[entry.key]!.start,
        end: dict.entrySpans[entry.key]!.end,
      );
    }
    return result;
  }

  int get _at => _pos < _sig.length ? _sig[_pos].offset : source.length;

  PbxValue _value() {
    if (_pos >= _sig.length) _fail('Unexpected end of file', source.length);
    final t = _sig[_pos];
    switch (t.type) {
      case PbxTokenType.leftBrace:
        return _dict();
      case PbxTokenType.leftParen:
        return _array();
      case PbxTokenType.bare || PbxTokenType.quoted:
        _pos++;
        return PbxString(t.text, t.offset, t.end);
      default:
        return _fail('Unexpected "${t.text}"', t.offset);
    }
  }

  PbxDict _dict() {
    final open = _sig[_pos++];
    final entries = <String, PbxValue>{};
    final keyComments = <String, String>{};
    final spans = <String, ({int start, int end})>{};
    while (true) {
      if (_pos >= _sig.length) _fail('Unterminated dictionary', open.offset);
      final t = _sig[_pos];
      if (t.type == PbxTokenType.rightBrace) {
        _pos++;
        return PbxDict(entries, keyComments, spans, open.offset, t.end);
      }
      if (t.type != PbxTokenType.bare && t.type != PbxTokenType.quoted) {
        _fail('Expected a key, found "${t.text}"', t.offset);
      }
      final key = PbxString(t.text, t.offset, t.end).value;
      final comment = _comments[_pos];
      _pos++;
      _expect(PbxTokenType.equals, '=');
      if (entries.containsKey(key)) _fail('Duplicate key "$key"', t.offset);
      entries[key] = _value();
      final semi = _expect(PbxTokenType.semicolon, ';');
      if (comment != null) keyComments[key] = comment;
      spans[key] = (start: t.offset, end: semi.end);
    }
  }

  PbxArray _array() {
    final open = _sig[_pos++];
    final items = <PbxValue>[];
    while (true) {
      if (_pos >= _sig.length) _fail('Unterminated array', open.offset);
      final t = _sig[_pos];
      if (t.type == PbxTokenType.rightParen) {
        _pos++;
        return PbxArray(items, open.offset, t.end);
      }
      items.add(_value());
      if (_pos < _sig.length && _sig[_pos].type == PbxTokenType.comma) {
        _pos++;
      } else if (_pos >= _sig.length ||
          _sig[_pos].type != PbxTokenType.rightParen) {
        _fail('Expected "," or ")" in array', _at);
      }
    }
  }

  PbxToken _expect(PbxTokenType type, String text) {
    final t = _pos < _sig.length ? _sig[_pos] : null;
    if (t == null || t.type != type) {
      _fail('Expected "$text", found ${t?.text ?? 'end of file'}', _at);
    }
    _pos++;
    return t;
  }

  void _checkComment(PbxToken t) {
    if (t.text.startsWith('/*') &&
        !(t.text.length >= 4 && t.text.endsWith('*/'))) {
      _fail('Unterminated comment', t.offset);
    }
  }

  void _checkQuoted(PbxToken t) {
    final s = t.text;
    var i = 1;
    while (i < s.length - 1) {
      i += s[i] == r'\' ? 2 : 1;
    }
    // A closed string ends exactly on an unescaped closing quote.
    if (s.length < 2 || i != s.length - 1 || s[i] != '"') {
      _fail('Unterminated string', t.offset);
    }
  }

  static String _commentText(String raw) => raw.startsWith('//')
      ? raw.substring(2).trim()
      : raw.substring(2, raw.length - 2).trim();

  Never _fail(String detail, int offset) {
    var line = 1;
    var lineStart = 0;
    for (var i = 0; i < offset && i < source.length; i++) {
      if (source[i] == '\n') {
        line++;
        lineStart = i + 1;
      }
    }
    throw PbxprojParseException(
      path: path,
      offset: offset,
      line: line,
      column: offset - lineStart + 1,
      detail: detail,
    );
  }
}
