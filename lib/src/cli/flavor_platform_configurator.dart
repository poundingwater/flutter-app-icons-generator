import 'package:flutter_app_icons_generator/src/cli/pipeline_step.dart';
import 'package:flutter_app_icons_generator/src/core/platform_updater.dart';
import 'package:flutter_app_icons_generator/src/platforms/android/android_updater.dart';
import 'package:flutter_app_icons_generator/src/platforms/ios/ios_updater.dart';
import 'package:flutter_app_icons_generator/src/platforms/macos/macos_updater.dart';
import 'package:flutter_app_icons_generator/src/shared/constants.dart';

/// Configures platform-level flavor settings (build.gradle.kts, Xcode schemes,
/// etc.) after all assets are generated. No-op without flavors.
class FlavorPlatformConfigurator implements PipelineStep {
  /// Creates the configurator with one updater per platform.
  FlavorPlatformConfigurator(this._platformUpdaters);

  final Map<Platform, PlatformUpdater> _platformUpdaters;

  @override
  Future<void> run(PipelineContext context) async {
    final config = context.config;
    final projectRoot = context.projectRoot;
    final logger = context.logger;
    if (config.flavors.isEmpty) return;

    if (config.platforms.contains(Platform.android)) {
      try {
        final androidUpdater =
            _platformUpdaters[Platform.android] as AndroidUpdater?;
        if (androidUpdater != null) {
          await androidUpdater.configureProductFlavors(
            projectRoot,
            config.flavors,
          );
          logger.verbose(
            '  Configured Android productFlavors in build.gradle.kts',
          );
        }
      } on Exception catch (e) {
        logger.platformError(
          Platform.android,
          'Failed to configure productFlavors: $e',
        );
      }
    }

    if (config.platforms.contains(Platform.ios)) {
      try {
        final iosUpdater = _platformUpdaters[Platform.ios] as IosUpdater?;
        if (iosUpdater != null) {
          await iosUpdater.configureFlavors(projectRoot, config.flavors);
          logger.verbose('  Configured iOS xcconfigs and schemes for flavors');
        }
      } on Exception catch (e) {
        logger.platformError(
          Platform.ios,
          'Failed to configure iOS flavor settings: $e',
        );
      }
    }

    if (config.platforms.contains(Platform.macos)) {
      try {
        final macosUpdater = _platformUpdaters[Platform.macos] as MacosUpdater?;
        if (macosUpdater != null) {
          await macosUpdater.configureFlavors(projectRoot, config.flavors);
          logger.verbose(
            '  Configured macOS xcconfigs and schemes for flavors',
          );
        }
      } on Exception catch (e) {
        logger.platformError(
          Platform.macos,
          'Failed to configure macOS flavor settings: $e',
        );
      }
    }
  }
}
