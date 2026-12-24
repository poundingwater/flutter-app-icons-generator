part of 'exceptions.dart';

/// The config references something unsafe, such as a source path outside the
/// project root or an invalid flavor name.
class ConfigSafetyException extends AppIconsException {
  /// Creates the exception listing every [problems] found.
  ConfigSafetyException(this.problems);

  /// One human-readable line per problem.
  final List<String> problems;

  @override
  String get message => 'Unsafe configuration:\n  - ${problems.join('\n  - ')}';
}

/// A source image could not be decoded (empty, truncated or corrupt).
class ImageCorruptException extends AppIconsException {
  /// Creates the exception for the unreadable image at [path].
  ImageCorruptException(this.path);

  /// Path of the unreadable image.
  final String path;

  @override
  String get message =>
      'Image is empty or corrupt and cannot be decoded: $path';
}

/// A source image exceeds the accepted file size or pixel dimensions.
class ImageLimitException extends AppIconsException {
  /// Creates the exception for [path] with the exceeded limit in [detail].
  ImageLimitException(this.path, this.detail);

  /// Path of the oversized image.
  final String path;

  /// Which limit was exceeded.
  final String detail;

  @override
  String get message => 'Image is too large ($detail): $path';
}
