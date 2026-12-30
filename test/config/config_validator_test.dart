import 'dart:io' as io;
import 'dart:io' show Directory, File, Link;

import 'package:flutter_app_icons_generator/src/config/config_model.dart';
import 'package:flutter_app_icons_generator/src/config/config_validator.dart';
import 'package:flutter_app_icons_generator/src/config/source_path_guard.dart';
import 'package:flutter_app_icons_generator/src/flavors/flavor_model.dart';
import 'package:flutter_app_icons_generator/src/shared/constants.dart';
import 'package:flutter_app_icons_generator/src/shared/exceptions.dart';
import 'package:test/test.dart';

void main() {
  AppIconsConfig withFlavors(Iterable<String> names) => AppIconsConfig(
    icon: const IconConfig(),
    flavors: {
      for (final n in names)
        n: FlavorConfig(
          icon: const IconConfig(allPlatforms: 'icon.png'),
          bundleIdentifier: 'com.example.$n',
        ),
    },
  );

  group('flavor names', () {
    for (final name in ['dev', 'prod', 'stagingEu', 'qa2']) {
      test('accepts "$name"', () {
        expect(
          () => ConfigValidator.validate(withFlavors([name])),
          returnsNormally,
        );
      });
    }

    for (final name in [
      '../evil',
      'a/b',
      r'a\b',
      'my flavor',
      'Dev',
      '1dev',
      'dev-prod',
      'dev_prod',
      'dev;rm',
      r'$(id)',
      '',
      'class',
      'dévelopment',
    ]) {
      test('rejects "$name"', () {
        expect(
          () => ConfigValidator.validate(withFlavors([name])),
          throwsA(isA<ConfigSafetyException>()),
        );
      });
    }

    test('reports every invalid name at once', () {
      try {
        ConfigValidator.validate(withFlavors(['a b', 'ok', 'c/d']));
        fail('expected ConfigSafetyException');
      } on ConfigSafetyException catch (e) {
        expect(e.problems, hasLength(2));
        expect(e.exitCode, 1);
      }
    });
  });

  group('SourcePathGuard', () {
    late Directory root;
    late Directory outside;

    setUp(() {
      root = Directory.systemTemp.createTempSync('guard_root_');
      outside = Directory.systemTemp.createTempSync('guard_outside_');
      File('${root.path}/icon.png').writeAsBytesSync([0]);
      File('${outside.path}/icon.png').writeAsBytesSync([0]);
    });

    tearDown(() {
      root.deleteSync(recursive: true);
      outside.deleteSync(recursive: true);
    });

    List<String> check(String path) => SourcePathGuard(
      root.path,
    ).findViolations(AppIconsConfig(icon: IconConfig(allPlatforms: path)));

    test('allows relative and nested paths', () {
      expect(check('icon.png'), isEmpty);
      expect(check('./assets/../icon.png'), isEmpty);
      expect(check('assets/new/icon.png'), isEmpty);
    });

    test('allows an absolute path inside the root', () {
      expect(check('${root.path}/icon.png'), isEmpty);
    });

    test('rejects ../ traversal', () {
      expect(check('../icon.png'), hasLength(1));
      expect(check('assets/../../icon.png'), hasLength(1));
    });

    test('rejects an absolute path outside the root', () {
      expect(check('${outside.path}/icon.png'), hasLength(1));
    });

    test('rejects a sibling directory sharing the root name prefix', () {
      final sibling = Directory('${root.path}_sibling')..createSync();
      addTearDown(() => sibling.deleteSync(recursive: true));
      expect(check('${sibling.path}/icon.png'), hasLength(1));
    });

    test('rejects a symlink that points outside the root', () {
      Link('${root.path}/link.png').createSync('${outside.path}/icon.png');
      expect(check('link.png'), hasLength(1));
    });

    test('rejects a symlinked directory that points outside the root', () {
      Link('${root.path}/assets').createSync(outside.path);
      expect(check('assets/icon.png'), hasLength(1));
    }, skip: io.Platform.isWindows ? 'symlinks need elevated rights' : false);

    test('checks backgrounds, overrides, splash and flavors', () {
      final bad = '${outside.path}/icon.png';
      final config = AppIconsConfig(
        icon: IconConfig(
          background: BackgroundImage(bad),
          platformOverrides: {
            Platform.android: PlatformIconConfig(foregroundPath: bad),
          },
        ),
        splash: SplashConfig(imagePath: bad),
        flavors: {
          'dev': FlavorConfig(
            icon: IconConfig(allPlatforms: bad),
            bundleIdentifier: 'com.example.dev',
          ),
        },
      );
      expect(SourcePathGuard(root.path).findViolations(config), hasLength(4));
    });
  });
}
