import 'dart:io';

import 'package:flutter_app_icons_generator/src/platforms/macos/macos_updater.dart';
import 'package:test/test.dart';

import '../helpers/fixture_loader.dart';
import '../helpers/pbxproj_inspector.dart';

void main() {
  late Directory project;
  const icon = 'ASSETCATALOG_COMPILER_APPICON_NAME';

  tearDown(() => project.deleteSync(recursive: true));

  File pbxprojFile() =>
      File('${project.path}/macos/Runner.xcodeproj/project.pbxproj');
  PbxprojInspector pbxproj() =>
      PbxprojInspector(pbxprojFile().readAsStringSync());

  void replaceIcon(String from, String to) => pbxprojFile().writeAsStringSync(
    pbxprojFile().readAsStringSync().replaceAll(
      '$icon = $from;',
      '$icon = $to;',
    ),
  );

  group('update without flavors', () {
    test('resets a different icon name on the Runner target only', () async {
      project = FixtureLoader.createProject(macosPbxproj: 'with_runner_tests');
      replaceIcon('AppIcon', 'OldIcon');
      final testsBefore = [
        for (final c in ['Debug', 'Release', 'Profile'])
          pbxproj().setting('RunnerTests', c, icon),
      ];
      await MacosUpdater().update(project.path);
      for (final config in ['Debug', 'Release', 'Profile']) {
        expect(pbxproj().setting('Runner', config, icon), 'AppIcon');
      }
      expect([
        for (final c in ['Debug', 'Release', 'Profile'])
          pbxproj().setting('RunnerTests', c, icon),
      ], testsBefore);
    });

    test('leaves the icon name of an extension target alone', () async {
      project = FixtureLoader.createProject(macosPbxproj: 'with_extension');
      replaceIcon('AppIcon', 'ExtensionIcon');
      await MacosUpdater().update(project.path);
      expect(
        pbxproj().setting('ShareExtension', 'Debug', icon),
        'ExtensionIcon',
      );
      expect(pbxproj().setting('Runner', 'Debug', icon), 'AppIcon');
    });

    test('adds the setting to Runner configs that lack it', () async {
      project = FixtureLoader.createProject(macosPbxproj: 'with_runner_tests');
      pbxprojFile().writeAsStringSync(
        pbxprojFile().readAsStringSync().replaceAll(
          RegExp('\\s*$icon = AppIcon;'),
          '',
        ),
      );
      await MacosUpdater().update(project.path);
      for (final config in ['Debug', 'Release', 'Profile']) {
        expect(pbxproj().setting('Runner', config, icon), 'AppIcon');
        expect(pbxproj().setting('RunnerTests', config, icon), isNull);
      }
    });

    test('is idempotent', () async {
      project = FixtureLoader.createProject(macosPbxproj: 'with_runner_tests');
      replaceIcon('AppIcon', 'OldIcon');
      await MacosUpdater().update(project.path);
      final once = FixtureLoader.snapshot(project);
      await MacosUpdater().update(project.path);
      expect(FixtureLoader.snapshot(project), once);
    });

    test('does nothing when the project does not exist', () async {
      project = FixtureLoader.createProject();
      pbxprojFile().deleteSync();
      await MacosUpdater().update(project.path);
      expect(pbxprojFile().existsSync(), isFalse);
    });
  });
}
