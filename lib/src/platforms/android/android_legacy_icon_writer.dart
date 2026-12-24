import 'package:image/image.dart' as img;
import 'package:flutter_app_icons_generator/src/core/default_image_optimizer.dart';
import 'package:flutter_app_icons_generator/src/core/default_image_processor.dart';
import 'package:flutter_app_icons_generator/src/platforms/android/android_resource_writer.dart';
import 'package:flutter_app_icons_generator/src/shared/constants.dart';

/// Writes legacy `ic_launcher.png` mipmaps at every density bucket.
class AndroidLegacyIconWriter {
  /// Creates a writer using the given [imageProcessor] and [imageOptimizer].
  const AndroidLegacyIconWriter(this.imageProcessor, this.imageOptimizer);

  /// Image processor used for alpha removal and resizing.
  final DefaultImageProcessor imageProcessor;

  /// Image optimizer used for PNG encoding.
  final DefaultImageOptimizer imageOptimizer;

  /// Writes [source] (alpha removed if needed) as `ic_launcher.png`.
  void write(img.Image source, AndroidResourceWriter writer) {
    final opaque = imageProcessor.hasTransparency(source)
        ? imageProcessor.removeAlpha(source)
        : source;
    for (final entry in AndroidSizes.densityBuckets.entries) {
      final size = entry.value;
      final resized = imageProcessor.resize(opaque, size, size);
      writer.writePng(
        entry.key,
        'ic_launcher.png',
        imageOptimizer.encodePng(resized),
      );
    }
  }
}
