import 'package:flutter_app_icons_generator/src/cli/logger.dart';
import 'package:flutter_app_icons_generator/src/config/config_model.dart';
import 'package:flutter_app_icons_generator/src/shared/exceptions.dart';

/// Mutable state shared by the steps of a single pipeline run.
class PipelineContext {
  PipelineContext({required this.projectRoot, required this.logger});

  final String projectRoot;
  final Logger logger;
  final Stopwatch stopwatch = Stopwatch();
  final List<PlatformGenerationException> errors = [];

  /// Set by the config step. Later steps may rely on it being non-null.
  late AppIconsConfig config;

  /// Number of platform/flavor combinations generated successfully.
  int totalFiles = 0;

  /// When non-null, the pipeline stops after the current step and returns it.
  int? exitCode;
}

/// A discrete unit of work in the generation pipeline.
abstract interface class PipelineStep {
  Future<void> run(PipelineContext context);
}

/// Starts the timer reported in the final summary.
class StartTimerStep implements PipelineStep {
  @override
  Future<void> run(PipelineContext context) async {
    context.stopwatch.start();
  }
}
