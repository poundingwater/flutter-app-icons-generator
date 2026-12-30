import 'dart:io';

import 'package:flutter_app_icons_generator/src/config/config_model.dart';
import 'package:flutter_app_icons_generator/src/flavors/flavor_model.dart';
import 'package:flutter_app_icons_generator/src/platforms/ios/ios_updater.dart';
import 'package:test/test.dart';

import '../helpers/fixture_loader.dart';
import '../helpers/pbxproj_inspector.dart';

void main() {
  late Directory project;
  late IosUpdater updater;

  const flavors = {
    'dev': FlavorConfig(
      icon: IconConfig(allPlatforms: 'a.png'),
      bundleIdentifier: 'com.example.sample.dev',
    ),
    'prod': FlavorConfig(
      icon: IconConfig(allPlatforms: 'a.png'),
      bundleIdentifier: 'com.example.sample',
    ),
  };
  const icon = 'ASSETCATALOG_COMPILER_APPICON_NAME';

  setUp(() => updater = IosUpdater());
  tearDown(() => project.deleteSync(recursive: true));

  File pbxprojFile() =>
      File('${project.path}/ios/Runner.xcodeproj/project.pbxproj');
  PbxprojInspector pbxproj() =>
      PbxprojInspector(pbxprojFile().readAsStringSync());

  group('update without flavors', () {
    setUp(
      () => project = FixtureLoader.createProject(
        iosPbxproj: 'with_runner_tests',
      ),
    );

    test('keeps a pbxproj that already uses AppIcon', () async {
      final before = pbxprojFile().readAsStringSync();
      await updater.update(project.path);
      expect(pbxprojFile().readAsStringSync(), before);
    });

    test('resets a different icon name on the Runner target', () async {
      pbxprojFile().writeAsStringSync(
        pbxprojFile().readAsStringSync().replaceAll(
          '$icon = AppIcon;',
          '$icon = OldIcon;',
        ),
      );

      await updater.update(project.path);

      for (final config in ['Debug', 'Release', 'Profile']) {
        expect(pbxproj().setting('Runner', config, icon), 'AppIcon');
      }
      final once = pbxprojFile().readAsStringSync();
      await updater.update(project.path);
      expect(pbxprojFile().readAsStringSync(), once);
    });

    test('does not add the icon setting to the RunnerTests target', () async {
      pbxprojFile().writeAsStringSync(
        pbxprojFile().readAsStringSync().replaceAll(
          '$icon = AppIcon;',
          '$icon = OldIcon;',
        ),
      );

      await updater.update(project.path);

      for (final config in ['Debug', 'Release', 'Profile']) {
        expect(pbxproj().setting('RunnerTests', config, icon), isNull);
      }
    });

    test('leaves the icon name of an extension target alone', () async {
      project.deleteSync(recursive: true);
      project = FixtureLoader.createProject(iosPbxproj: 'with_extension');
      pbxprojFile().writeAsStringSync(
        pbxprojFile().readAsStringSync().replaceAll(
          '$icon = AppIcon;',
          '$icon = ExtensionIcon;',
        ),
      );

      await updater.update(project.path);

      expect(
        pbxproj().setting('ShareExtension', 'Debug', icon),
        'ExtensionIcon',
      );
    });

    test('does nothing when the project does not exist', () async {
      pbxprojFile().deleteSync();
      await updater.update(project.path);
      expect(pbxprojFile().existsSync(), isFalse);
    });
  });

  group('configureFlavors with RunnerTests', () {
    setUp(() {
      project = FixtureLoader.createProject(iosPbxproj: 'with_runner_tests');
    });

    test('adds flavor configurations to the Runner target only', () async {
      await updater.configureFlavors(project.path, flavors);

      expect(
        pbxproj().configNames('Runner'),
        containsAll([
          'Debug-dev',
          'Release-dev',
          'Profile-dev',
          'Debug-prod',
          'Release-prod',
          'Profile-prod',
        ]),
      );
      expect(pbxproj().configNames('RunnerTests'), [
        'Debug',
        'Release',
        'Profile',
      ]);
    });

    test('points each flavor at an icon through its xcconfig', () async {
      await updater.configureFlavors(project.path, flavors);

      final dev = File(
        '${project.path}/ios/Flutter/Debug-dev.xcconfig',
      ).readAsStringSync();
      expect(dev, contains('$icon = AppIcon-dev'));
      expect(
        dev,
        contains('PRODUCT_BUNDLE_IDENTIFIER = com.example.sample.dev'),
      );
      final prod = File(
        '${project.path}/ios/Flutter/Release-prod.xcconfig',
      ).readAsStringSync();
      expect(prod, contains('$icon = AppIcon-prod'));
      expect(
        pbxproj().setting('Runner', 'Debug-dev', icon),
        isNull,
        reason: 'the icon name comes from the xcconfig, not the target',
      );
    });

    test('creates one scheme per flavor', () async {
      await updater.configureFlavors(project.path, flavors);

      for (final flavor in flavors.keys) {
        expect(
          File(
            '${project.path}/ios/Runner.xcodeproj/xcshareddata/'
            'xcschemes/$flavor.xcscheme',
          ).existsSync(),
          isTrue,
        );
      }
    });

    test('second call leaves every touched file unchanged', () async {
      await updater.configureFlavors(project.path, flavors);
      final once = FixtureLoader.snapshot(project);

      await updater.configureFlavors(project.path, flavors);

      expect(FixtureLoader.snapshot(project), once);
    });
  });

  group('flavors on a pbxproj with an extension', () {
    const extFlavors = {
      'dev': FlavorConfig(
        icon: IconConfig(allPlatforms: 'a.png'),
        bundleIdentifier: 'com.example.sampleApp.dev',
      ),
      'prod': FlavorConfig(
        icon: IconConfig(allPlatforms: 'a.png'),
        bundleIdentifier: 'com.example.sampleApp',
      ),
    };
    const bundleId = 'PRODUCT_BUNDLE_IDENTIFIER';
    setUp(() {
      project = FixtureLoader.createProject(iosPbxproj: 'with_extension');
    });
    test('clones the extension configs and keeps the originals', () async {
      await updater.configureFlavors(project.path, extFlavors);
      expect(
        pbxproj().configNames('ShareExtension'),
        containsAll([
          'Debug',
          'Release',
          'Profile',
          'Debug-dev',
          'Release-dev',
          'Profile-dev',
          'Debug-prod',
        ]),
      );
      expect(pbxproj().configNames('Runner'), contains('Debug-dev'));
    });
    test('re-prefixes the extension bundle ID per flavor', () async {
      await updater.configureFlavors(project.path, extFlavors);
      expect(
        pbxproj().setting('ShareExtension', 'Debug-dev', bundleId),
        'com.example.sampleApp.dev.ShareExtension',
      );
      expect(
        pbxproj().setting('ShareExtension', 'Release-prod', bundleId),
        'com.example.sampleApp.ShareExtension',
      );
    });
    test('does not touch the extension icon or xcconfig', () async {
      await updater.configureFlavors(project.path, extFlavors);
      expect(
        pbxproj().setting('ShareExtension', 'Debug-dev', icon),
        pbxproj().setting('ShareExtension', 'Debug', icon),
      );
      expect(
        pbxproj().setting('ShareExtension', 'Debug-dev', icon),
        isNot('AppIcon-dev'),
      );
    });
    test('does not clone configs of RunnerTests', () async {
      await updater.configureFlavors(project.path, extFlavors);
      expect(pbxproj().configNames('RunnerTests'), [
        'Debug',
        'Release',
        'Profile',
      ]);
    });
    test('second call leaves every touched file unchanged', () async {
      await updater.configureFlavors(project.path, extFlavors);
      final once = FixtureLoader.snapshot(project);
      await updater.configureFlavors(project.path, extFlavors);
      expect(FixtureLoader.snapshot(project), once);
    });
  });
}
