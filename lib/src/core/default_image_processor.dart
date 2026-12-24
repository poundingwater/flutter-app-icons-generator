import 'dart:io';

import 'package:flutter_app_icons_generator/src/core/image_processor.dart';
import 'package:flutter_app_icons_generator/src/shared/exceptions.dart';
import 'package:image/image.dart' as img;

/// Concrete implementation of [ImageProcessor] using the `image` package.
///
/// Handles loading, validating, resizing, alpha removal, and compositing
/// of source images for the icon generation pipeline.
class DefaultImageProcessor implements ImageProcessor {
  /// Creates a processor that rejects files above [maxFileBytes] or images
  /// wider or taller than [maxDimension] pixels.
  DefaultImageProcessor({
    this.maxFileBytes = defaultMaxFileBytes,
    this.maxDimension = defaultMaxDimension,
  });

  /// Default file size cap (50 MiB).
  static const int defaultMaxFileBytes = 50 * 1024 * 1024;

  /// Default width/height cap in pixels.
  static const int defaultMaxDimension = 8192;

  /// Largest accepted source file in bytes.
  final int maxFileBytes;

  /// Largest accepted width or height in pixels.
  final int maxDimension;

  /// Supported file extensions for source images.
  static const _supportedExtensions = {'.png', '.jpg', '.jpeg'};

  @override
  Future<img.Image> loadAndValidate(String path) async {
    final file = File(path);

    // Check file existence.
    if (!file.existsSync()) {
      throw ImageNotFoundException(path);
    }

    // Validate file extension before attempting decode.
    final extension = _fileExtension(path);
    if (!_supportedExtensions.contains(extension)) {
      throw ImageFormatException(extension.isEmpty ? 'unknown' : extension);
    }

    final length = file.lengthSync();
    if (length > maxFileBytes) {
      throw ImageLimitException(path, '$length bytes, limit $maxFileBytes');
    }
    if (length == 0) throw ImageCorruptException(path);

    final bytes = file.readAsBytesSync();
    // Read the header first so a huge image is rejected before allocation.
    final img.Image? image;
    try {
      final decoder = img.findDecoderForData(bytes);
      if (decoder == null) throw ImageFormatException('unrecognized');
      final info = decoder.startDecode(bytes);
      if (info == null) throw ImageCorruptException(path);
      if (info.width > maxDimension || info.height > maxDimension) {
        throw ImageLimitException(
          path,
          '${info.width}x${info.height}, limit ${maxDimension}x$maxDimension',
        );
      }
      image = img.decodeImage(bytes);
    } on AppIconsException {
      rethrow;
    } catch (_) {
      // The decoder can throw arbitrary errors on truncated data.
      throw ImageCorruptException(path);
    }
    if (image == null) throw ImageCorruptException(path);

    // Validate minimum dimensions.
    if (image.width < 1024 || image.height < 1024) {
      throw ImageDimensionException(
        actualWidth: image.width,
        actualHeight: image.height,
      );
    }

    return image;
  }

  @override
  img.Image resize(img.Image source, int width, int height) {
    return img.copyResize(
      source,
      width: width,
      height: height,
      interpolation: img.Interpolation.average,
    );
  }

  @override
  bool hasTransparency(img.Image source) {
    if (source.numChannels < 4) return false;
    for (final pixel in source) {
      if (pixel.a < 255) return true;
    }
    return false;
  }

  @override
  img.Image removeAlpha(img.Image source) {
    // Create a white background image preserving the source format.
    final result = img.Image(
      width: source.width,
      height: source.height,
      format: source.format,
      numChannels: source.numChannels,
    );

    // Fill with white.
    img.fill(result, color: img.ColorRgba8(255, 255, 255, 255));

    // Composite the source image onto the white background.
    img.compositeImage(result, source);

    // Ensure all pixels have alpha = 255.
    for (final pixel in result) {
      pixel.a = 255;
    }

    return result;
  }

  @override
  img.Image composite(img.Image foreground, img.Image background) {
    // Create a copy of the background to avoid mutating the original.
    final result = background.clone();

    // Layer the foreground on top of the background.
    img.compositeImage(result, foreground);

    return result;
  }

  /// Extracts the lowercase file extension from a path.
  String _fileExtension(String path) {
    final lastDot = path.lastIndexOf('.');
    if (lastDot == -1 || lastDot == path.length - 1) {
      return '';
    }
    return path.substring(lastDot).toLowerCase();
  }
}
