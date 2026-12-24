import 'dart:io' hide Platform;

import 'package:flutter_app_icons_generator/src/cli/pipeline_runner.dart';
import 'package:flutter_app_icons_generator/src/config/yaml_config_parser.dart';
import 'package:flutter_app_icons_generator/src/core/asset_cleaner.dart';
import 'package:flutter_app_icons_generator/src/core/icon_generator.dart';
import 'package:flutter_app_icons_generator/src/flavors/flavor_dart_generator.dart';
import 'package:flutter_app_icons_generator/src/shared/constants.dart';
import 'package:flutter_app_icons_generator/src/shared/launch_json_generator.dart';
import 'package:test/test.dart';

import '../helpers/pipeline_fakes.dart';

void main() {
  late Directory root;
  late FakeIconGenerator icons;
  late FakeUpdater updater;

  setUp(() {
    root = Directory.systemTemp.createTempSync('pipeline_runner_test_');
    icons = FakeIconGenerator();
    updater = FakeUpdater();
  });
  tearDown(() => root.deleteSync(recursive: true));

  void writeConfig(String yaml) => File(
    '${root.path}/flutter_app_icons_generator.yml',
  ).writeAsStringSync(yaml);

  void writeImage() => File('${root.path}/icon.png').writeAsBytesSync([0]);

  group('PipelineRunner with a fake Logger', () {
    PipelineRunner pipeline({IconGenerator? iconGenerator}) => PipelineRunner(
      configParser: const YamlConfigParser(),
      assetCleaner: DefaultAssetCleaner(),
      iconGenerators: {Platform.android: iconGenerator ?? icons},
      platformUpdaters: {Platform.android: updater},
      splashGenerators: {Platform.android: FakeSplashGenerator()},
      launchJsonGenerator: const LaunchJsonGenerator(),
      flavorDartGenerator: const FlavorDartGenerator(),
      readLine: () => 'y',
      skipGitCheck: true,
    );

    test('reports a missing config as a fatal error', () async {
      final logger = RecordingLogger();

      expect(await pipeline().run(root.path, logger), 1);

      expect(logger.fatal, hasLength(1));
      expect(logger.fatal.single, contains('flutter_app_icons_generator.yml'));
    });

    test('reports a validation failure as a fatal error', () async {
      writeConfig('platforms:\n  - android\n');
      final logger = RecordingLogger();

      expect(await pipeline().run(root.path, logger), 1);

      expect(logger.fatal, hasLength(1));
    });

    test('logs a summary and no errors on success', () async {
      writeImage();
      writeConfig(
        'icon:\n  all_platforms: ${root.path}/icon.png\n'
        'platforms:\n  - android\n',
      );
      final logger = RecordingLogger();

      expect(await pipeline().run(root.path, logger), 0);

      expect(logger.fatal, isEmpty);
      expect(logger.platformErrors, isEmpty);
      expect(logger.summaries, 1);
    });

    test(
      'logs a platform error and returns 1 when a generator throws',
      () async {
        writeImage();
        writeConfig(
          'icon:\n  all_platforms: ${root.path}/icon.png\n'
          'platforms:\n  - android\n',
        );
        final logger = RecordingLogger();

        final code = await pipeline(
          iconGenerator: ThrowingIconGenerator(),
        ).run(root.path, logger);

        expect(code, 1);
        expect(logger.platformErrors.single, startsWith('android:'));
      },
    );

    test('resolves relative sources against the project root', () async {
      writeImage();
      writeConfig(
        'icon:\n  all_platforms: icon.png\nplatforms:\n  - android\n',
      );
      final logger = RecordingLogger();
      expect(await pipeline().run(root.path, logger), 0);
      expect(icons.calls, ['icon:-']);
    });

    test('missing source exits non-zero and touches nothing', () async {
      writeConfig(
        'icon:\n  all_platforms: missing.png\nplatforms:\n  - android\n',
      );
      final logger = RecordingLogger();
      expect(await pipeline().run(root.path, logger), 1);
      expect(logger.fatal.single, contains('missing.png'));
      expect(icons.calls, isEmpty);
      expect(updater.calls, isEmpty);
    });
  });
}
