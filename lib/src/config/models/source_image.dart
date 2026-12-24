/// Represents a validated and loaded source image with metadata.
///
/// Used after image loading and validation to carry dimensions and format
/// information through the processing pipeline.
class SourceImage {
  /// Creates a source image reference.
  const SourceImage({
    required this.path,
    required this.width,
    required this.height,
    required this.format,
  });

  /// Original file path of the source image.
  final String path;

  /// Image width in pixels.
  final int width;

  /// Image height in pixels.
  final int height;

  /// Detected image format (e.g. "png", "jpeg").
  final String format;

  /// Whether the image meets the minimum size requirement (1024x1024).
  bool get meetsMinimumSize => width >= 1024 && height >= 1024;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SourceImage) return false;
    return path == other.path &&
        width == other.width &&
        height == other.height &&
        format == other.format;
  }

  @override
  int get hashCode => Object.hash(path, width, height, format);

  @override
  String toString() =>
      'SourceImage(path: $path, width: $width, height: $height, format: $format)';
}
