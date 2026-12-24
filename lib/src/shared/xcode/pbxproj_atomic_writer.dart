import 'dart:io';

/// Writes file content. Replaceable so tests can simulate failures.
abstract interface class PbxprojWriter {
  /// Writes [content] to [path] so that readers never see a partial file.
  void write(String path, String content);
}

/// Writes to a temporary file in the same directory, then renames it over
/// the target. A rename within one directory is atomic on POSIX systems.
class AtomicPbxprojWriter implements PbxprojWriter {
  /// Creates a stateless writer.
  const AtomicPbxprojWriter();

  @override
  void write(String path, String content) {
    final temp = File('$path.tmp');
    try {
      temp.writeAsStringSync(content, flush: true);
      temp.renameSync(path);
    } on FileSystemException {
      if (temp.existsSync()) temp.deleteSync();
      rethrow;
    }
  }
}
