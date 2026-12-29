import 'dart:io';

import 'package:flutter_app_icons_generator/src/cli/pipeline_step.dart';
import 'package:flutter_app_icons_generator/src/shared/constants.dart';

/// Warns when an unflavored `AppIcon.appiconset` is left next to the flavored
/// ones.
///
/// With flavors configured, only `AppIcon-<flavor>.appiconset` is generated.
/// The original Debug/Profile/Release configurations still use `AppIcon`, so
/// a build without `--flavor` ships that stale icon.
class UnflavoredIconNoticeStep implements PipelineStep {
  /// Asset catalog location per platform that supports flavors.
  static const _catalogs = {
    Platform.ios: 'ios/Runner/Assets.xcassets',
    Platform.macos: 'macos/Runner/Assets.xcassets',
  };

  @override
  Future<void> run(PipelineContext context) async {
    final config = context.config;
    if (config.flavors.isEmpty) return;
    for (final entry in _catalogs.entries) {
      if (!config.platforms.contains(entry.key)) continue;
      final dir = Directory(
        '${context.projectRoot}/${entry.value}/AppIcon.appiconset',
      );
      if (!dir.existsSync()) continue;
      context.logger.warning(
        '${entry.value}/AppIcon.appiconset is not flavor-specific',
        details: [
          'Builds without --flavor, and the unflavored ${entry.key.name} '
              'Debug/Profile/Release configurations, still use it.',
          'Build with --flavor <name> to get the flavor icon.',
        ],
      );
    }
  }
}
