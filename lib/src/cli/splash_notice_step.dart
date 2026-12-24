import 'package:flutter_app_icons_generator/src/cli/pipeline_step.dart';

/// Tells the user whether splash generation ran, and that it is experimental.
class SplashNoticeStep implements PipelineStep {
  @override
  Future<void> run(PipelineContext context) async {
    final config = context.config;
    if (config.splash == null &&
        config.flavors.values.every((f) => f.splash == null)) {
      context.logger.info(
        'ℹ Splash screen not configured — skipping splash generation.',
      );
      return;
    }
    // Only web wires the image into a launch screen; other platforms get
    // image files only. Keep in sync with the README "Splash Screen" section.
    context.logger.info(
      'ℹ Splash generation is experimental: only web shows the splash '
      'automatically. Other platforms get image files that you wire into '
      'the launch screen yourself.',
    );
  }
}
