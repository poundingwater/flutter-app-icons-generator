import 'package:flutter_app_icons_generator/src/cli/confirm_overwrite_step.dart';
import 'package:flutter_app_icons_generator/src/cli/flavor_files_step.dart';
import 'package:flutter_app_icons_generator/src/cli/flavor_platform_configurator.dart';
import 'package:flutter_app_icons_generator/src/cli/generate_assets_step.dart';
import 'package:flutter_app_icons_generator/src/cli/git_status_step.dart';
import 'package:flutter_app_icons_generator/src/cli/load_config_step.dart';
import 'package:flutter_app_icons_generator/src/cli/logger.dart';
import 'package:flutter_app_icons_generator/src/cli/pipeline_step.dart';
import 'package:flutter_app_icons_generator/src/cli/platform_processor.dart';
import 'package:flutter_app_icons_generator/src/cli/splash_notice_step.dart';
import 'package:flutter_app_icons_generator/src/cli/unflavored_icon_notice_step.dart';
import 'package:flutter_app_icons_generator/src/cli/validate_sources_step.dart';
import 'package:flutter_app_icons_generator/src/config/config_parser.dart';
import 'package:flutter_app_icons_generator/src/core/asset_cleaner.dart';
import 'package:flutter_app_icons_generator/src/core/icon_generator.dart';
import 'package:flutter_app_icons_generator/src/core/platform_updater.dart';
import 'package:flutter_app_icons_generator/src/core/splash_generator.dart';
import 'package:flutter_app_icons_generator/src/flavors/flavor_dart_generator.dart';
import 'package:flutter_app_icons_generator/src/shared/constants.dart';
import 'package:flutter_app_icons_generator/src/shared/launch_json_generator.dart';

/// Orchestrates the full icon/splash generation pipeline.
///
/// Sequences the pipeline steps: load config, confirm overwrite, generate
/// assets per platform (continue-on-error), then configure flavor extras.
class PipelineRunner {
  /// Creates a runner; omitted dependencies use the defaults.
  PipelineRunner({
    required ConfigParser configParser,
    required AssetCleaner assetCleaner,
    required Map<Platform, IconGenerator> iconGenerators,
    required Map<Platform, PlatformUpdater> platformUpdaters,
    required Map<Platform, SplashGenerator> splashGenerators,
    required LaunchJsonGenerator launchJsonGenerator,
    required FlavorDartGenerator flavorDartGenerator,
    required String? Function() readLine,
    bool skipGitCheck = false,
    bool allowExternalPaths = false,
  }) : _steps = [
         LoadConfigStep(configParser, allowExternalPaths: allowExternalPaths),
         GitStatusStep(skip: skipGitCheck),
         ValidateSourcesStep(),
         ConfirmOverwriteStep(readLine),
         StartTimerStep(),
         GenerateAssetsStep(
           PlatformProcessor(
             assetCleaner: assetCleaner,
             iconGenerators: iconGenerators,
             platformUpdaters: platformUpdaters,
             splashGenerators: splashGenerators,
           ),
         ),
         FlavorPlatformConfigurator(platformUpdaters),
         UnflavoredIconNoticeStep(),
         SplashNoticeStep(),
         FlavorFilesStep(flavorDartGenerator, launchJsonGenerator),
       ];

  final List<PipelineStep> _steps;

  /// Runs the full generation pipeline.
  Future<int> run(String projectRoot, Logger logger) async {
    final context = PipelineContext(projectRoot: projectRoot, logger: logger);

    for (final step in _steps) {
      await step.run(context);
      final exitCode = context.exitCode;
      if (exitCode != null) return exitCode;
    }

    context.stopwatch.stop();
    logger.summary(context.totalFiles, context.stopwatch.elapsed);

    // Non-zero only if every platform failed.
    return context.errors.length == context.config.platforms.length ? 1 : 0;
  }
}
