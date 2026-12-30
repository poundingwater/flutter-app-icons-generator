import 'dart:io';

import '../exceptions.dart';
import 'pbxproj_atomic_writer.dart';
import 'pbxproj_document.dart';
import 'pbxproj_section_parser.dart';

/// Verifies serialized pbxproj text, then writes it.
class PbxprojSaver {
  /// Creates a saver that writes with [writer].
  const PbxprojSaver([this.writer = const AtomicPbxprojWriter()]);

  /// Performs the write.
  final PbxprojWriter writer;

  /// Re-parses [text], compares its object IDs and classes with [model], and
  /// only then writes it to [path].
  ///
  /// On any failure the original file is untouched and
  /// [PbxprojWriteException] is thrown.
  void save(String path, String text, PbxprojDocument model) {
    PbxprojWriteException fail(String detail) =>
        PbxprojWriteException(path: path, detail: detail);
    if (path == '<memory>') throw fail('no file path');
    try {
      final check = const PbxprojSectionParser().parse(text, path: path);
      if (_summary(check).join('\n') != _summary(model).join('\n')) {
        throw fail('re-parsed object IDs differ from the in-memory model');
      }
      writer.write(path, text);
    } on AppIconsException catch (e) {
      throw e is PbxprojWriteException ? e : fail(e.message);
    } on FileSystemException catch (e) {
      throw fail(e.message);
    }
  }

  static List<String> _summary(PbxprojDocument d) => [
    for (final o in d.objects.values) '${o.id}:${o.isa}',
  ];
}
