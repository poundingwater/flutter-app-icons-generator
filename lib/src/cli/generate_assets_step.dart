import 'package:flutter_app_icons_generator/src/cli/pipeline_step.dart';
import 'package:flutter_app_icons_generator/src/cli/platform_processor.dart';
import 'package:flutter_app_icons_generator/src/shared/constants.dart';

/// Generates assets for every configured platform (and flavor, if supported).
class GenerateAssetsStep implements PipelineStep {
  /// Creates the step that runs [_processor] for each platform.
  GenerateAssetsStep(this._processor);

  final PlatformProcessor _processor;

  @override
  Future<void> run(PipelineContext context) async {
    final config = context.config;
    final logger = context.logger;

    logger.heading('Generating');
    for (final platform in config.platforms) {
      final supportsFlavors =
          platform == Platform.android ||
          platform == Platform.ios ||
          platform == Platform.macos;

      if (config.flavors.isNotEmpty && supportsFlavors) {
        for (final entry in config.flavors.entries) {
          final success = await _processor.process(
            platform: platform,
            iconConfig: entry.value.icon,
            splashConfig: entry.value.splash,
            flavorName: entry.key,
            projectRoot: context.projectRoot,
            logger: logger,
            errors: context.errors,
          );
          if (success) context.totalFiles++;
        }
      } else if (config.isValid) {
        final success = await _processor.process(
          platform: platform,
          iconConfig: config.icon,
          splashConfig: config.splash,
          flavorName: null,
          projectRoot: context.projectRoot,
          logger: logger,
          errors: context.errors,
        );
        if (success) context.totalFiles++;
      } else {
        logger.verbose(
          '  Skipped default generation for ${platform.name} (no default config)',
        );
      }
    }
    // Separate the platform list from the notices that follow.
    logger.info('');
  }
}
