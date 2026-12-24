import 'dart:io';

import 'package:image/image.dart' as img;

import 'package:flutter_app_icons_generator/src/config/config_model.dart';
import 'package:flutter_app_icons_generator/src/core/icon_generator.dart';
import 'package:flutter_app_icons_generator/src/core/image_optimizer.dart';
import 'package:flutter_app_icons_generator/src/core/image_processor.dart';
import 'package:flutter_app_icons_generator/src/platforms/macos/macos_contents_json.dart';

/// macOS icon generator using the modern Asset Catalog approach.
///
/// Generates individual PNG files at all required sizes and scale factors
/// inside the `AppIcon.appiconset` directory with a proper `Contents.json`
/// manifest. This is the Apple-recommended way to manage app icons on macOS.
///
/// The asset catalog compiler handles `.icns` generation internally during
/// the Xcode build process, so no standalone `.icns` file is needed.
class MacosIconGenerator implements IconGenerator {
  /// Creates a [MacosIconGenerator] with the required dependencies.
  MacosIconGenerator({
    required this.imageProcessor,
    required this.imageOptimizer,
  });

  /// Image processor for loading, resizing, and alpha removal.
  final ImageProcessor imageProcessor;

  /// Image optimizer for PNG encoding.
  final ImageOptimizer imageOptimizer;

  /// Returns the asset catalog output path for the given flavor.
  String _getAssetCatalogPath(String? flavorName) {
    final iconName = flavorName != null ? 'AppIcon-$flavorName' : 'AppIcon';
    return 'macos/Runner/Assets.xcassets/$iconName.appiconset';
  }

  @override
  Future<void> generate(
    ResolvedIconConfig config,
    String projectRoot, {
    String? flavorName,
  }) async {
    if (config.foregroundPath == null) {
      throw ArgumentError('ResolvedIconConfig must have foregroundPath set.');
    }

    final foregroundImage = await imageProcessor.loadAndValidate(
      config.foregroundPath!,
    );

    // Composite onto background if provided.
    final img.Image sourceImage;
    if (config.hasBackground) {
      sourceImage = await _compositeImage(
        foregroundImage,
        config.background!,
        contentScale: config.contentScale,
      );
    } else {
      sourceImage = foregroundImage;
    }

    // macOS requires no alpha channel.
    final opaqueImage = imageProcessor.hasTransparency(sourceImage)
        ? imageProcessor.removeAlpha(sourceImage)
        : sourceImage;

    // Ensure the asset catalog output directory exists.
    final outputDir = Directory(
      '$projectRoot/${_getAssetCatalogPath(flavorName)}',
    );
    if (!outputDir.existsSync()) {
      outputDir.createSync(recursive: true);
    }

    // Generate individual PNG files for the asset catalog.
    for (final (pointSize, scale) in macosIconSizes) {
      final pixelSize = pointSize * scale;
      final resized = imageProcessor.resize(opaqueImage, pixelSize, pixelSize);
      final pngBytes = imageOptimizer.encodePng(resized);
      final filename = macosPngFilename(pointSize, scale);
      File('${outputDir.path}/$filename').writeAsBytesSync(pngBytes);
    }

    // Generate the Contents.json manifest with individual PNG entries.
    final contentsJson = macosContentsJson();
    final contentsFile = File('${outputDir.path}/Contents.json');
    contentsFile.writeAsStringSync(contentsJson);
  }

  /// Composites the foreground onto the background with padding.
  ///
  /// Applies a content inset based on the configured foreground padding.
  /// Default uses the same 72/108 ratio as Android's safe zone for visual
  /// consistency across platforms (~66.67% content, ~16.7% padding per side).
  Future<img.Image> _compositeImage(
    img.Image foreground,
    BackgroundConfig background, {
    required double contentScale,
  }) async {
    final canvasSize = foreground.width;

    final img.Image bgImage;
    switch (background) {
      case BackgroundImage(imagePath: final path):
        bgImage = await imageProcessor.loadAndValidate(path);
      case BackgroundColor(hexColor: final hex):
        bgImage = _createColorBackground(hex, canvasSize, canvasSize);
    }

    // Resize background to canvas size.
    final resizedBg = imageProcessor.resize(bgImage, canvasSize, canvasSize);

    // Scale foreground based on configured padding.
    final contentSize = (canvasSize * contentScale).round();
    final resizedFg = imageProcessor.resize(
      foreground,
      contentSize,
      contentSize,
    );

    // Create canvas with background, then overlay centered foreground.
    final canvas = resizedBg.clone();
    final offset = (canvasSize - contentSize) ~/ 2;
    img.compositeImage(canvas, resizedFg, dstX: offset, dstY: offset);

    return canvas;
  }

  /// Creates a solid color background image from a hex color string.
  img.Image _createColorBackground(String hexColor, int width, int height) {
    final color = _parseHexColor(hexColor);
    final image = img.Image(width: width, height: height, numChannels: 4);
    img.fill(image, color: color);
    return image;
  }

  /// Parses a hex color string to an [img.Color].
  img.Color _parseHexColor(String hex) {
    var sanitized = hex.replaceFirst('#', '');
    if (sanitized.length == 6) {
      sanitized = 'FF$sanitized';
    }
    final value = int.parse(sanitized, radix: 16);
    final a = (value >> 24) & 0xFF;
    final r = (value >> 16) & 0xFF;
    final g = (value >> 8) & 0xFF;
    final b = value & 0xFF;
    return img.ColorRgba8(r, g, b, a);
  }
}
