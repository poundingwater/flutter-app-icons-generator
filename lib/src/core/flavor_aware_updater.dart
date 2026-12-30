import 'package:flutter_app_icons_generator/src/core/platform_updater.dart';
import 'package:flutter_app_icons_generator/src/flavors/flavor_model.dart';

/// A [PlatformUpdater] that also configures native flavor settings.
///
/// Called once after all flavor assets are generated, so the pipeline can
/// depend on this interface instead of concrete platform updaters.
abstract class FlavorAwareUpdater extends PlatformUpdater {
  /// Configures native flavor settings (build scripts, schemes, xcconfigs).
  ///
  /// [projectRoot] is the root directory of the Flutter project.
  /// [flavors] maps flavor names to their configuration.
  Future<void> configureFlavors(
    String projectRoot,
    Map<String, FlavorConfig> flavors,
  );
}
