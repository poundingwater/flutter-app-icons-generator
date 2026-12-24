import 'pbxproj_object.dart';
import 'pbxproj_tokenizer.dart';

/// A parsed `project.pbxproj`: the lossless token stream plus the object graph.
class PbxprojDocument {
  /// Creates a document. Use `PbxprojSectionParser.parse` to build one.
  PbxprojDocument({
    required this.path,
    required this.tokens,
    required this.root,
    required this.objects,
  });

  /// Source path, or `<memory>`.
  final String path;

  /// Every token of the source, trivia included.
  final List<PbxToken> tokens;

  /// The top-level dictionary.
  final PbxDict root;

  /// Objects by ID, in source order.
  final Map<String, PbxObject> objects;

  /// Objects whose `isa` equals [isa], in source order.
  Iterable<PbxObject> byIsa(String isa) =>
      objects.values.where((o) => o.isa == isa);
}
