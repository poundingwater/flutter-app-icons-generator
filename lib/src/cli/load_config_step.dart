import 'package:flutter_app_icons_generator/src/cli/pipeline_step.dart';
import 'package:flutter_app_icons_generator/src/cli/source_path_resolver.dart';
import 'package:flutter_app_icons_generator/src/config/config_parser.dart';
import 'package:flutter_app_icons_generator/src/config/config_validator.dart';
import 'package:flutter_app_icons_generator/src/shared/exceptions.dart';

/// Parses and validates the configuration.
class LoadConfigStep implements PipelineStep {
  /// Creates the step that loads config through [_configParser].
  LoadConfigStep(this._configParser);

  final ConfigParser _configParser;

  @override
  Future<void> run(PipelineContext context) async {
    try {
      context.config = await _configParser.parse(context.projectRoot);
      ConfigValidator.validate(context.config);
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
