import 'pbxproj_document.dart';

/// Writes a [PbxprojDocument] back to text.
///
/// Only the unmodified path exists: the token stream is lossless, so the
/// output is byte-identical to the parsed input.
class PbxprojSerializer {
  /// Creates a stateless serializer.
  const PbxprojSerializer();

  /// Returns the text of [document].
  String serialize(PbxprojDocument document) =>
      document.tokens.map((t) => t.text).join();
}
