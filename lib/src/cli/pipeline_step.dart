import 'package:flutter_app_icons_generator/src/cli/logger.dart';
import 'package:flutter_app_icons_generator/src/config/config_model.dart';
import 'package:flutter_app_icons_generator/src/shared/exceptions.dart';

/// Mutable state shared by the steps of a single pipeline run.
class PipelineContext {
  /// Creates a context for the project at [projectRoot].
  PipelineContext({required this.projectRoot, required this.logger});

  /// Absolute path of the Flutter project being processed.
  final String projectRoot;

  /// Logger used by all steps.
  final Logger logger;

  /// Measures total pipeline run time.
  final Stopwatch stopwatch = Stopwatch();

  /// Per-platform failures collected during the run.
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
  /// Executes this step against the shared [context].
  Future<void> run(PipelineContext context);
}

/// Starts the timer reported in the final summary.
class StartTimerStep implements PipelineStep {
  @override
  Future<void> run(PipelineContext context) async {
    context.stopwatch.start();
  }
}
