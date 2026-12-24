import 'package:flutter_app_icons_generator/src/config/config_model.dart';
import 'package:flutter_app_icons_generator/src/core/default_image_optimizer.dart';
import 'package:flutter_app_icons_generator/src/core/default_image_processor.dart';
import 'package:flutter_app_icons_generator/src/core/icon_generator.dart';
import 'package:flutter_app_icons_generator/src/platforms/android/android_adaptive_icon_writer.dart';
import 'package:flutter_app_icons_generator/src/platforms/android/android_legacy_icon_writer.dart';
import 'package:flutter_app_icons_generator/src/platforms/android/android_resource_writer.dart';

/// Android-specific icon generator.
///
/// Produces standard launcher icons at all 5 density buckets and,
/// when a background is provided (adaptive icon), generates foreground
/// layers at adaptive sizes plus the XML resource descriptor.
class AndroidIconGenerator implements IconGenerator {
  /// Creates an [AndroidIconGenerator] with the given image processor
  /// and optimizer.
  AndroidIconGenerator({
    DefaultImageProcessor? imageProcessor,
    DefaultImageOptimizer? imageOptimizer,
  }) : _imageProcessor = imageProcessor ?? DefaultImageProcessor(),
       _imageOptimizer = imageOptimizer ?? const DefaultImageOptimizer();

  final DefaultImageProcessor _imageProcessor;
  final DefaultImageOptimizer _imageOptimizer;

  @override
  Future<void> generate(
    ResolvedIconConfig config,
    String projectRoot, {
    String? flavorName,
  }) async {
    final writer = AndroidResourceWriter(projectRoot, flavorName);
    if (config.isAdaptive) {
      await AndroidAdaptiveIconWriter(
        _imageProcessor,
        _imageOptimizer,
      ).write(config, writer);
    } else if (config.foregroundPath != null) {
      final source = await _imageProcessor.loadAndValidate(
        config.foregroundPath!,
      );
      AndroidLegacyIconWriter(
        _imageProcessor,
        _imageOptimizer,
      ).write(source, writer);
    }
  }
}
