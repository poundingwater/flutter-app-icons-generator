import 'package:flutter_app_icons_generator/src/cli/pipeline_step.dart';
import 'package:flutter_app_icons_generator/src/cli/source_path_resolver.dart';
import 'package:flutter_app_icons_generator/src/config/config_parser.dart';
import 'package:flutter_app_icons_generator/src/config/config_validator.dart';
import 'package:flutter_app_icons_generator/src/config/source_path_guard.dart';
import 'package:flutter_app_icons_generator/src/shared/exceptions.dart';

/// Parses and validates the configuration.
class LoadConfigStep implements PipelineStep {
  /// Creates the step that loads config through [_configParser].
  ///
  /// Source paths outside the project root are rejected unless
  /// [allowExternalPaths] is true.
  LoadConfigStep(this._configParser, {this.allowExternalPaths = false});

  final ConfigParser _configParser;

  /// Whether source images may live outside the project root.
  final bool allowExternalPaths;

  @override
  Future<void> run(PipelineContext context) async {
    try {
      context.config = await _configParser.parse(context.projectRoot);
      ConfigValidator.validate(context.config);
      if (!allowExternalPaths) {
        final problems = SourcePathGuard(
          context.projectRoot,
        ).findViolations(context.config);
        if (problems.isNotEmpty) {
          throw ConfigSafetyException([
            ...problems,
            'Pass --allow-external-paths to use files outside the project.',
          ]);
        }
      }
      // Resolve relative sources against the project root, not the CWD.
      context.config = SourcePathResolver(
        context.projectRoot,
      ).resolve(context.config);
    } on AppIconsException catch (e) {
      context.logger.fatalError(e.message);
      context.exitCode = e.exitCode;
    }
  }
}
