import 'package:flutter_app_icons_generator/src/cli/pipeline_step.dart';
import 'package:flutter_app_icons_generator/src/core/flavor_aware_updater.dart';
import 'package:flutter_app_icons_generator/src/core/platform_updater.dart';
import 'package:flutter_app_icons_generator/src/shared/constants.dart';

/// Configures platform-level flavor settings (build.gradle.kts, Xcode schemes,
/// etc.) after all assets are generated. No-op without flavors.
class FlavorPlatformConfigurator implements PipelineStep {
  /// Creates the configurator with one updater per platform.
  FlavorPlatformConfigurator(this._platformUpdaters);

  final Map<Platform, PlatformUpdater> _platformUpdaters;

  /// Platforms that need native flavor configuration, with log messages.
  static const _platforms = <Platform, ({String done, String failed})>{
    Platform.android: (
      done: 'Configured Android productFlavors in build.gradle.kts',
      failed: 'Failed to configure productFlavors',
    ),
    Platform.ios: (
      done: 'Configured iOS xcconfigs and schemes for flavors',
      failed: 'Failed to configure iOS flavor settings',
    ),
    Platform.macos: (
      done: 'Configured macOS xcconfigs and schemes for flavors',
      failed: 'Failed to configure macOS flavor settings',
    ),
  };

  @override
  Future<void> run(PipelineContext context) async {
    final config = context.config;
    final logger = context.logger;
    if (config.flavors.isEmpty) return;

    for (final entry in _platforms.entries) {
      final platform = entry.key;
      if (!config.platforms.contains(platform)) continue;
      final updater = _platformUpdaters[platform];
      if (updater is! FlavorAwareUpdater) continue;
      try {
        await updater.configureFlavors(context.projectRoot, config.flavors);
        logger.verbose('  ${entry.value.done}');
      } on Exception catch (e) {
        logger.platformError(platform, '${entry.value.failed}: $e');
      }
    }
  }
}
