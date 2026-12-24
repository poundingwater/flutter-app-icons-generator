import 'dart:io';

import 'package:flutter_app_icons_generator/src/cli/asset_detector.dart';
import 'package:flutter_app_icons_generator/src/cli/pipeline_step.dart';

/// Detects existing generated assets and asks the user to confirm removal.
class ConfirmOverwriteStep implements PipelineStep {
  /// Creates the step; [assetDetector] overrides asset detection (for tests).
  ConfirmOverwriteStep(this._readLine, {AssetDetector? assetDetector})
    : _assetDetector = assetDetector ?? AssetDetector();

  final String? Function() _readLine;
  final AssetDetector _assetDetector;

  @override
  Future<void> run(PipelineContext context) async {
    final logger = context.logger;
    final existingAssets = _assetDetector.detect(
      context.config,
      context.projectRoot,
    );
    if (existingAssets.isEmpty) return;

    logger.info('⚠️  Existing generated assets detected:');
    for (final asset in existingAssets) {
      logger.info('   • $asset');
    }
    logger.info('');
    stdout.write('These will be removed and regenerated. Continue? [y/N] ');
    final response = _readLine()?.trim().toLowerCase() ?? '';
    if (response != 'y' && response != 'yes') {
      logger.info('Aborted.');
      context.exitCode = 0;
      return;
    }
    logger.info('');
  }
}
