/// A reference to another object: an ID with an optional `/* comment */`.
class PbxRef {
  /// Creates a reference to [id], annotated with [comment].
  const PbxRef(this.id, [this.comment]);

  /// Referenced object ID.
  final String id;

  /// Text written between `/*` and `*/` after the ID, or null.
  final String? comment;
}

/// Renders plain Dart values as pbxproj text.
///
/// Supported values: [String], [PbxRef], `List<Object>` and
/// `Map<String, Object>`.
class PbxprojValueWriter {
  /// Creates a stateless writer.
  const PbxprojValueWriter();

  static final _bare = RegExp(r'^[A-Za-z0-9_$./]+$');

  /// A string as a bare word when safe, otherwise double-quoted.
  String scalar(String s) {
    if (_bare.hasMatch(s) && !s.contains('//') && !s.contains('/*')) return s;
    final escaped = s
        .replaceAll(r'\', r'\\')
        .replaceAll('"', r'\"')
        .replaceAll('\n', r'\n')
        .replaceAll('\t', r'\t');
    return '"$escaped"';
  }

  /// Renders [value]. Nested lines are indented below [indent]; with
  /// [inline] the value is written on one line, as Xcode does for build files.
  String render(Object value, {String indent = '', bool inline = false}) {
    final deeper = '$indent\t';
    return switch (value) {
      final String s => scalar(s),
      final PbxRef r =>
        r.comment == null ? scalar(r.id) : '${scalar(r.id)} /* ${r.comment} */',
      final List<Object> l =>
        inline
            ? '(${l.map((e) => '${render(e, inline: true)}, ').join()})'
            : '(\n${l.map((e) => '$deeper${render(e, indent: deeper)},\n').join()}$indent)',
      final Map<String, Object> m =>
        inline
            ? '{${m.entries.map((e) => '${scalar(e.key)} = ${render(e.value, inline: true)}; ').join()}}'
            : '{\n${m.entries.map((e) => '$deeper${scalar(e.key)} = ${render(e.value, indent: deeper)};\n').join()}$indent}',
      _ => throw ArgumentError('Unsupported pbxproj value: $value'),
    };
  }
}
