import 'dart:io';

import 'package:flutter_app_icons_generator/src/cli/pipeline_step.dart';
import 'package:flutter_app_icons_generator/src/flavors/flavor_dart_generator.dart';
import 'package:flutter_app_icons_generator/src/shared/launch_json_generator.dart';

/// Generates flavor Dart files and .vscode/launch.json. No-op without flavors.
class FlavorFilesStep implements PipelineStep {
  /// Creates the step with the Dart and launch.json generators.
  FlavorFilesStep(this._flavorDartGenerator, this._launchJsonGenerator);

  final FlavorDartGenerator _flavorDartGenerator;
  final LaunchJsonGenerator _launchJsonGenerator;

  @override
  Future<void> run(PipelineContext context) async {
    final config = context.config;
    final projectRoot = context.projectRoot;
    final logger = context.logger;
    if (config.flavors.isEmpty) return;
    logger.heading('Flavor files');

    final packageName = _resolvePackageName(projectRoot);
    final dartResult = _flavorDartGenerator.generate(
      projectRoot: projectRoot,
      flavors: config.flavors.keys.toSet(),
      packageName: packageName,
    );
    if (dartResult.hasCreatedFiles) {
      for (final file in dartResult.createdFiles) {
        logger.success('Created $file');
      }
    }
    if (dartResult.skippedFiles.isNotEmpty) {
      for (final file in dartResult.skippedFiles) {
        logger.verbose('  Skipped $file — already exists');
      }
    }

    if (dartResult.missingEnumValues.isNotEmpty) {
      logger.warning(
        'lib/flavors.dart was edited, so it was not updated',
        details: [
          'Add these values to enum Flavor: '
              '${dartResult.missingEnumValues.join(', ')}',
        ],
      );
    }
    final wrote = _launchJsonGenerator.generate(
      projectRoot,
      config.flavors.keys.toSet(),
    );
    if (wrote) {
      logger.success(
        'Generated .vscode/launch.json with flavor configurations',
      );
    } else {
      logger.verbose(
        '  Skipped launch.json — file exists with user modifications',
      );
    }
  }

  /// Resolves the Dart package name from the project's `pubspec.yaml`.
  String _resolvePackageName(String projectRoot) {
    final pubspecFile = File('$projectRoot/pubspec.yaml');
    if (pubspecFile.existsSync()) {
      final content = pubspecFile.readAsStringSync();
      final nameMatch = RegExp(
        r'^name:\s*(\S+)',
        multiLine: true,
      ).firstMatch(content);
      if (nameMatch != null) {
        return nameMatch.group(1)!;
      }
    }
    return Uri.parse(projectRoot).pathSegments.last;
  }
}
