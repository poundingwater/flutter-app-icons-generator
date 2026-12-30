import 'pbxproj_tokenizer.dart';

/// The `PBXResourcesBuildPhase` of the app target, with source offsets.
class PbxResourcesPhase {
  /// Creates a phase descriptor.
  const PbxResourcesPhase({
    required this.id,
    required this.start,
    required this.end,
    required this.filesOpenEnd,
    required this.filesCloseStart,
  });

  /// Object ID of the phase.
  final String id;

  /// Offset of the phase's `{` and the offset just after its `}`.
  final int start;

  /// See [start].
  final int end;

  /// Offset just after the `(` of `files = (` and the offset of its `)`.
  final int filesOpenEnd;

  /// See [filesOpenEnd].
  final int filesCloseStart;
}

/// Read-only lookup of the Runner target's Resources build phase.
///
/// Follows the ID chain target -> `buildPhases` -> phase, so the result does
/// not depend on the order of sections or objects in the file.
class PbxprojRunnerReader {
  /// Tokenizes and indexes the objects in [content].
  PbxprojRunnerReader(this.content) {
    final tokens = const PbxprojTokenizer()
        .tokenize(content)
        .where((t) => !t.isTrivia)
        .toList();
    _Parser(tokens, _objects).parse();
  }

  /// `productType` of the main application target.
  static const appProductType = 'com.apple.product-type.application';

  /// The pbxproj text this reader was built from.
  final String content;
  final Map<String, _Dict> _objects = {};

  /// Returns the Resources phase of the first application target, or null.
  PbxResourcesPhase? findRunnerResourcesPhase() {
    for (final target in _objects.values) {
      if (target.string('isa') != 'PBXNativeTarget') continue;
      if (target.string('productType') != appProductType) continue;
      final phases = target.fields['buildPhases'];
      if (phases is! _Array) continue;
      for (final item in phases.items) {
        final phase = item is String ? _objects[item] : null;
        if (phase == null) continue;
        if (phase.string('isa') != 'PBXResourcesBuildPhase') continue;
        final files = phase.fields['files'];
        if (files is! _Array) continue;
        return PbxResourcesPhase(
          id: item as String,
          start: phase.start,
          end: phase.end,
          filesOpenEnd: files.openEnd,
          filesCloseStart: files.closeStart,
        );
      }
    }
    return null;
  }
}

class _Dict {
  _Dict(this.start);

  final int start;
  int end = 0;
  final Map<String, Object> fields = {};

  String? string(String key) {
    final v = fields[key];
    return v is String ? v : null;
  }
}

class _Array {
  _Array(this.openEnd);

  final int openEnd;
  int closeStart = 0;
  final List<Object> items = [];
}

/// Tolerant recursive-descent parser over non-trivia tokens. Accepts a full
/// file (`{ ... }`) or a bare sequence of `key = value;` entries. Every dict
/// with an `isa` field is registered by its key in [_objects].
class _Parser {
  _Parser(this._tokens, this._objects);

  final List<PbxToken> _tokens;
  final Map<String, _Dict> _objects;
  int _pos = 0;

  PbxToken? get _peek => _pos < _tokens.length ? _tokens[_pos] : null;

  void parse() {
    if (_peek?.type == PbxTokenType.leftBrace) {
      _parseDict();
    } else {
      _parseEntries(_Dict(0));
    }
  }

  _Dict _parseDict() {
    final open = _tokens[_pos++];
    final dict = _Dict(open.offset);
    _parseEntries(dict);
    final close = _peek;
    if (close?.type == PbxTokenType.rightBrace) {
      _pos++;
      dict.end = close!.end;
    } else {
      dict.end = open.end;
    }
    return dict;
  }

  void _parseEntries(_Dict dict) {
    while (_peek != null && _peek!.type != PbxTokenType.rightBrace) {
      final key = _tokens[_pos++];
      if (_peek?.type != PbxTokenType.equals) continue;
      _pos++;
      final value = _parseValue();
      if (value != null) {
        final name = _unquote(key.text);
        dict.fields[name] = value;
        if (value is _Dict && value.fields.containsKey('isa')) {
          _objects[name] = value;
        }
      }
      if (_peek?.type == PbxTokenType.semicolon) _pos++;
    }
  }

  Object? _parseValue() {
    final t = _peek;
    if (t == null) return null;
    switch (t.type) {
      case PbxTokenType.leftBrace:
        return _parseDict();
      case PbxTokenType.leftParen:
        return _parseArray();
      case PbxTokenType.bare:
      case PbxTokenType.quoted:
        _pos++;
        return _unquote(t.text);
      default:
        return null;
    }
  }

  _Array _parseArray() {
    final open = _tokens[_pos++];
    final array = _Array(open.end);
    while (_peek != null && _peek!.type != PbxTokenType.rightParen) {
      final value = _parseValue();
      if (value != null) {
        array.items.add(value);
      } else {
        _pos++; // Skip stray punctuation such as commas.
      }
    }
    array.closeStart = _peek?.offset ?? open.end;
    if (_peek != null) _pos++;
    return array;
  }

  static String _unquote(String s) =>
      s.length >= 2 && s.startsWith('"') && s.endsWith('"')
      ? s.substring(1, s.length - 1)
      : s;
}
