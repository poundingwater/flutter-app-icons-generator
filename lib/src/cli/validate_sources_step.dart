import 'dart:io';
import 'package:flutter_app_icons_generator/src/cli/pipeline_step.dart';
import 'package:flutter_app_icons_generator/src/config/config_model.dart';
import 'package:flutter_app_icons_generator/src/config/config_resolver.dart';
import 'package:flutter_app_icons_generator/src/shared/exceptions.dart';

/// Verifies every configured source image exists before anything is written.
///
/// On a missing file it records an error and stops the pipeline with exit
/// code 1, so no native project files are modified.
class ValidateSourcesStep implements PipelineStep {
  @override
  Future<void> run(PipelineContext context) async {
    final config = context.config;
    final icons = <IconConfig>[
      if (config.isValid) config.icon,
      for (final flavor in config.flavors.values) flavor.icon,
    ];
    final splashes = <SplashConfig>[
      ?config.splash,
      for (final flavor in config.flavors.values) ?flavor.splash,
    ];
    final missing = <String>{};
    for (final icon in icons) {
      for (final platform in config.platforms) {
        final resolved = ConfigResolver.resolve(icon, platform);
        final foreground = resolved.foregroundPath;
        if (foreground != null && !File(foreground).existsSync()) {
          missing.add('Source image not found: $foreground');
        }
        final background = resolved.background;
        if (background is BackgroundImage &&
            !File(background.imagePath).existsSync()) {
          missing.add('Background image not found: ${background.imagePath}');
        }
      }
    }
    for (final splash in splashes) {
      if (!File(splash.imagePath).existsSync()) {
        missing.add('Splash image not found: ${splash.imagePath}');
      }
    }
    if (missing.isEmpty) return;
    for (final message in missing) {
      context.logger.fatalError(message);
      context.errors.add(
        PlatformGenerationException(
          platform: config.platforms.first,
          error: message,
        ),
      );
    }
    context.exitCode = 1;
  }
}
