import 'pbxproj_document.dart';
import 'pbxproj_value_writer.dart';

/// Writes a [PbxprojDocument] back to text.
///
/// The token stream is lossless, so the output is byte-identical to the
/// parsed input. Mutations edit the text and re-parse, so this holds after
/// every mutation too.
class PbxprojSerializer {
  /// Creates a stateless serializer.
  const PbxprojSerializer();

  static const _writer = PbxprojValueWriter();

  /// Classes Xcode writes on a single line.
  static const _inlineIsa = {'PBXBuildFile', 'PBXFileReference'};

  /// Returns the text of [document].
  String serialize(PbxprojDocument document) =>
      document.tokens.map((t) => t.text).join();

  /// Text of one new object entry, indented like its siblings, ending in `\n`.
  String serializeObject({
    required String id,
    required String isa,
    required Map<String, Object> fields,
    String? comment,
  }) {
    const indent = '\t\t';
    final body = _writer.render(
      {'isa': isa, ...fields},
      indent: indent,
      inline: _inlineIsa.contains(isa),
    );
    final label = comment == null ? id : '$id /* $comment */';
    return '$indent$label = $body;\n';
  }
}
