import 'dart:io';

import 'package:flutter_app_icons_generator/src/cli/cli_runner.dart';
import 'package:flutter_app_icons_generator/src/config/config_validator.dart';
import 'package:flutter_app_icons_generator/src/config/yaml_config_parser.dart';
import 'package:test/test.dart';

import '../helpers/fixture_loader.dart';

/// Keeps every `example/*.yml` valid and runnable so examples cannot rot.
void main() {
  final examples =
      Directory('example')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.yml'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  test('example/ contains config files', () {
    expect(examples, isNotEmpty);
  });

  for (final example in examples) {
    final name = example.uri.pathSegments.last;

    group(name, () {
      late Directory project;

      setUp(() {
        project = FixtureLoader.createProject();
        _copyDir(
          Directory('example/assets'),
          Directory('${project.path}/assets'),
        );
        // Source paths resolve against the working directory, which is
        // process-wide, so point the example at the temp project instead.
        final yaml = example.readAsStringSync().replaceAll(
          'assets/',
          '${project.path}/assets/',
        );
        File(
          '${project.path}/flutter_app_icons_generator.yml',
        ).writeAsStringSync(yaml);
      });

      tearDown(() => project.deleteSync(recursive: true));

      test('passes the parser and validator', () async {
        final config = await const YamlConfigParser().parse(project.path);
        expect(() => ConfigValidator.validate(config), returnsNormally);
      });

      test('runs end to end against a fixture project', () async {
        final before = _fileCount(project);
        final exitCode = await CliRunner(
          promptOverride: () => 'y',
        ).run(['--project-root', project.path, '--skip-git-check']);
        expect(exitCode, 0);
        // A run that silently skipped every platform would add no files.
        expect(_fileCount(project), greaterThan(before));
      });
    });
  }
}

void _copyDir(Directory from, Directory to) {
  to.createSync(recursive: true);
  for (final entity in from.listSync()) {
    if (entity is File) {
      entity.copySync('${to.path}/${entity.uri.pathSegments.last}');
    }
  }
}

int _fileCount(Directory dir) =>
    dir.listSync(recursive: true).whereType<File>().length;
