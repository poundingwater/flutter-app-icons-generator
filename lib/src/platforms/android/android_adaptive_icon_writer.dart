import 'package:flutter_app_icons_generator/src/config/config_model.dart';
import 'package:flutter_app_icons_generator/src/core/default_image_optimizer.dart';
import 'package:flutter_app_icons_generator/src/core/default_image_processor.dart';
import 'package:flutter_app_icons_generator/src/platforms/android/android_legacy_icon_writer.dart';
import 'package:flutter_app_icons_generator/src/platforms/android/android_resource_writer.dart';
import 'package:flutter_app_icons_generator/src/shared/constants.dart';
import 'package:image/image.dart' as img;

/// Writes adaptive icon assets: composited legacy icons, foreground and
/// background layers, and the XML resources.
class AndroidAdaptiveIconWriter {
  /// Creates a writer using the given [imageProcessor] and [imageOptimizer].
  const AndroidAdaptiveIconWriter(this.imageProcessor, this.imageOptimizer);

  /// Image processor used for loading and resizing.
  final DefaultImageProcessor imageProcessor;

  /// Image optimizer used for PNG encoding.
  final DefaultImageOptimizer imageOptimizer;

  /// Generates standard icons (composited), foreground layers, background
  /// layers (if image) and the XML descriptor.
  Future<void> write(
    ResolvedIconConfig config,
    AndroidResourceWriter writer,
  ) async {
    final foregroundImage = await imageProcessor.loadAndValidate(
      config.foregroundPath!,
    );

    // Generate standard icons using a composited version.
    final compositedImage = await _createCompositedImage(
      foregroundImage,
      config,
    );
    AndroidLegacyIconWriter(
      imageProcessor,
      imageOptimizer,
    ).write(compositedImage, writer);

    // Generate foreground at adaptive sizes with safe-zone padding.
    // Android adaptive icons use a 108dp canvas where only the center 72dp
    // (66.67%) is the guaranteed visible "safe zone". The outer 18dp on each
    // side is the parallax/crop area. We place the foreground within the safe
    // zone so it doesn't get clipped by device masks.
    // When a custom foreground_padding is set, it overrides the default ratio.
    final contentScale = config.contentScale;
    for (final entry in AndroidSizes.adaptiveSizes.entries) {
      final canvasSize = entry.value;
      // The safe zone content size based on configured padding.
      final safeZoneSize = (canvasSize * contentScale).round();
      final resizedForeground = imageProcessor.resize(
        foregroundImage,
        safeZoneSize,
        safeZoneSize,
      );
      // Create a transparent canvas at the full adaptive size.
      final canvas = img.Image(
        width: canvasSize,
        height: canvasSize,
        numChannels: 4,
      );
      // Center the foreground on the canvas.
      final offset = (canvasSize - safeZoneSize) ~/ 2;
      img.compositeImage(canvas, resizedForeground, dstX: offset, dstY: offset);
      writer.writePng(
        entry.key,
        'ic_launcher_foreground.png',
        imageOptimizer.encodePng(canvas),
      );
    }

    // Generate background images at adaptive sizes if background is an image.
    if (config.background is BackgroundImage) {
      final bgConfig = config.background! as BackgroundImage;
      final bgImage = await imageProcessor.loadAndValidate(bgConfig.imagePath);
      for (final entry in AndroidSizes.adaptiveSizes.entries) {
        final size = entry.value;
        final resized = imageProcessor.resize(bgImage, size, size);
        writer.writePng(
          entry.key,
          'ic_launcher_background.png',
          imageOptimizer.encodePng(resized),
        );
      }
    }

    writer.writeAdaptiveXml(config);

    // Generate colors.xml if background is a color.
    if (config.background is BackgroundColor) {
      writer.writeColorsXml(config.background! as BackgroundColor);
    }
  }

  /// Creates a composited image by layering the foreground onto the background
  /// with safe-zone padding based on the configured content scale.
  Future<img.Image> _createCompositedImage(
    img.Image foregroundImage,
    ResolvedIconConfig config,
  ) async {
    final canvasSize = foregroundImage.width;
    final background = config.background!;

    final img.Image bgImage;
    if (background is BackgroundImage) {
      bgImage = await imageProcessor.loadAndValidate(background.imagePath);
    } else if (background is BackgroundColor) {
      bgImage = _createColorBackground(
        background.hexColor,
        canvasSize,
        canvasSize,
      );
    } else {
      return foregroundImage;
    }

    final resizedBg = imageProcessor.resize(bgImage, canvasSize, canvasSize);
    final contentSize = (canvasSize * config.contentScale).round();
    final resizedFg = imageProcessor.resize(
      foregroundImage,
      contentSize,
      contentSize,
    );

    // Create canvas with background, then overlay centered foreground.
    final canvas = resizedBg.clone();
    final offset = (canvasSize - contentSize) ~/ 2;
    img.compositeImage(canvas, resizedFg, dstX: offset, dstY: offset);
    return canvas;
  }

  /// Creates a solid color image from a hex color string.
  img.Image _createColorBackground(String hexColor, int width, int height) {
    final image = img.Image(width: width, height: height, numChannels: 4);
    img.fill(image, color: _parseHexColor(hexColor));
    return image;
  }

  /// Parses a hex color string into an [img.Color].
  img.Color _parseHexColor(String hexColor) {
    final hex = hexColor.replaceFirst('#', '');
    int r, g, b, a;
    if (hex.length == 6) {
      a = 255;
      r = int.parse(hex.substring(0, 2), radix: 16);
      g = int.parse(hex.substring(2, 4), radix: 16);
      b = int.parse(hex.substring(4, 6), radix: 16);
    } else if (hex.length == 8) {
      a = int.parse(hex.substring(0, 2), radix: 16);
      r = int.parse(hex.substring(2, 4), radix: 16);
      g = int.parse(hex.substring(4, 6), radix: 16);
      b = int.parse(hex.substring(6, 8), radix: 16);
    } else {
      r = 255;
      g = 255;
      b = 255;
      a = 255;
    }
    return img.ColorRgba8(r, g, b, a);
  }
}
