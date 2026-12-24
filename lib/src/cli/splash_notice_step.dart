import 'package:flutter_app_icons_generator/src/cli/pipeline_step.dart';

/// Tells the user when no splash screen is configured anywhere.
class SplashNoticeStep implements PipelineStep {
  @override
  Future<void> run(PipelineContext context) async {
    final config = context.config;
    if (config.splash == null &&
        config.flavors.values.every((f) => f.splash == null)) {
      context.logger.info(
        'ℹ Splash screen not configured — skipping splash generation.',
      );
    }
  }
}
