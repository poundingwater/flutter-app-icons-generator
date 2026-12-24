import 'dart:io' hide Platform;

import 'package:flutter_app_icons_generator/src/cli/cli_runner.dart';
import 'package:flutter_app_icons_generator/src/core/icon_generator.dart';
import 'package:flutter_app_icons_generator/src/platforms/android/android_updater.dart';
import 'package:flutter_app_icons_generator/src/shared/constants.dart';
import 'package:test/test.dart';

import '../helpers/pipeline_fakes.dart';

void main() {
  late Directory root;
  late FakeIconGenerator icons;
  late FakeUpdater updater;

  setUp(() {
    root = Directory.systemTemp.createTempSync('cli_runner_test_');
    icons = FakeIconGenerator();
    updater = FakeUpdater();
  });
  tearDown(() => root.deleteSync(recursive: true));

  void writeConfig(String yaml) => File(
    '${root.path}/flutter_app_icons_generator.yml',
  ).writeAsStringSync(yaml);

  void writeImage() => File('${root.path}/icon.png').writeAsBytesSync([0]);

  CliRunner runner({IconGenerator? iconGenerator}) => CliRunner(
    iconGenerators: {Platform.android: iconGenerator ?? icons},
    platformUpdaters: {Platform.android: updater},
    splashGenerators: {Platform.android: FakeSplashGenerator()},
    promptOverride: () => 'y',
  );

  group('CliRunner argument handling', () {
    test('--help returns 0', () async {
      expect(await runner().run(['--help']), 0);
    });

    test('an unknown flag returns 1', () async {
      expect(await runner().run(['--nope']), 1);
    });

    test('--init writes a default config and returns 0', () async {
      expect(await runner().run(['--init', '-p', root.path]), 0);

      expect(
        File('${root.path}/flutter_app_icons_generator.yml').existsSync(),
        isTrue,
      );
    });

    test('--init keeps an existing config when the answer is no', () async {
      writeConfig('# mine\n');
      final declining = CliRunner(promptOverride: () => 'n');

      expect(await declining.run(['--init', '-p', root.path]), 0);

      expect(
        File('${root.path}/flutter_app_icons_generator.yml').readAsStringSync(),
        '# mine\n',
      );
    });
  });

  group('CliRunner pipeline', () {
    test('returns 1 when the config file is missing', () async {
      expect(await runner().run(['-p', root.path]), 1);
      expect(icons.calls, isEmpty);
    });

    test('returns 1 for malformed YAML', () async {
      writeConfig('icon: [unclosed\n');

      expect(await runner().run(['-p', root.path]), 1);
      expect(icons.calls, isEmpty);
    });

    test('returns 1 when the config has no icon source', () async {
      writeConfig('platforms:\n  - android\n');

      expect(await runner().run(['-p', root.path]), 1);
      expect(icons.calls, isEmpty);
    });

    test('generates and updates once for a valid config', () async {
      writeImage();
      writeConfig(
        'icon:\n  all_platforms: ${root.path}/icon.png\n'
        'platforms:\n  - android\n',
      );

      expect(await runner().run(['-p', root.path]), 0);

      expect(icons.calls, ['icon:-']);
      expect(updater.calls, ['update:-']);
    });

    test('runs once per flavor on flavor-capable platforms', () async {
      writeImage();
      writeConfig(
        'icon:\n  all_platforms: ${root.path}/icon.png\n'
        'flavors:\n'
        '  dev:\n'
        '    bundle_identifier: com.example.dev\n'
        '    icon:\n      all_platforms: ${root.path}/icon.png\n'
        '  prod:\n'
        '    bundle_identifier: com.example\n'
        '    icon:\n      all_platforms: ${root.path}/icon.png\n'
        'platforms:\n  - android\n',
      );

      // PipelineRunner casts the Android updater to AndroidUpdater when
      // flavors are set (see _tasks/10-bugs-found-by-tests), so use the real one.
      final withRealUpdater = CliRunner(
        iconGenerators: {Platform.android: icons},
        platformUpdaters: {Platform.android: AndroidUpdater()},
        splashGenerators: {Platform.android: FakeSplashGenerator()},
        promptOverride: () => 'y',
      );

      expect(await withRealUpdater.run(['-p', root.path]), 0);

      expect(icons.calls, ['icon:dev', 'icon:prod']);
    });

    test('returns 1 when a platform generator throws', () async {
      writeImage();
      writeConfig(
        'icon:\n  all_platforms: ${root.path}/icon.png\n'
        'platforms:\n  - android\n',
      );

      final code = await runner(
        iconGenerator: ThrowingIconGenerator(),
      ).run(['-p', root.path]);

      expect(code, 1);
    });
  });
}
