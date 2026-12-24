import 'dart:io';

import 'package:flutter_app_icons_generator/src/cli/asset_detector.dart';
import 'package:flutter_app_icons_generator/src/config/config_model.dart';
import 'package:flutter_app_icons_generator/src/flavors/flavor_model.dart';
import 'package:flutter_app_icons_generator/src/shared/constants.dart';
import 'package:test/test.dart';

void main() {
  late Directory root;
  final detector = AssetDetector();

  const icon = IconConfig(allPlatforms: 'icon.png');

  AppIconsConfig config(
    List<Platform> platforms, {
    Map<String, FlavorConfig> flavors = const {},
  }) => AppIconsConfig(
    icon: icon,
    platforms: platforms.toSet(),
    flavors: flavors,
  );

  void touch(String relativePath) {
    File('${root.path}/$relativePath')
      ..createSync(recursive: true)
      ..writeAsBytesSync([0]);
  }

  setUp(() => root = Directory.systemTemp.createTempSync('asset_detector_'));
  tearDown(() => root.deleteSync(recursive: true));

  test('finds nothing in a project without generated assets', () {
    expect(detector.detect(config(Platform.values), root.path), isEmpty);
  });

  group('without flavors', () {
    test('detects Android mipmaps', () {
      touch('android/app/src/main/res/mipmap-hdpi/ic_launcher.png');
      expect(detector.detect(config([Platform.android]), root.path), [
        'Android mipmap icons',
      ]);
    });

    test('detects iOS and macOS asset catalogs', () {
      touch('ios/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_1024.png');
      touch(
        'macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_16x16.png',
      );
      expect(
        detector.detect(config([Platform.ios, Platform.macos]), root.path),
        [
          'iOS AppIcon (AppIcon.appiconset)',
          'macOS AppIcon (AppIcon.appiconset)',
        ],
      );
    });

    test('detects a legacy macOS .icns file', () {
      touch('macos/Runner/Assets.xcassets/old/AppIcon.icns');
      expect(detector.detect(config([Platform.macos]), root.path), [
        'macOS legacy .icns icon (will be migrated to asset catalog)',
      ]);
    });

    test('detects web, Linux and Windows icons', () {
      touch('web/favicon.ico');
      touch('linux/app_icon.png');
      touch('windows/runner/resources/app_icon.ico');
      expect(
        detector.detect(
          config([Platform.web, Platform.linux, Platform.windows]),
          root.path,
        ),
        [
          'Web icons (favicon.ico, PWA icons)',
          'Linux icon (app_icon.png)',
          'Windows icon (app_icon.ico)',
        ],
      );
    });

    test('ignores platforms that are not configured', () {
      touch('linux/app_icon.png');
      touch('web/favicon.ico');
      expect(detector.detect(config([Platform.android]), root.path), isEmpty);
    });
  });

  group('with flavors', () {
    const flavors = {
      'dev': FlavorConfig(icon: icon, bundleIdentifier: 'com.example.dev'),
      'prod': FlavorConfig(icon: icon, bundleIdentifier: 'com.example'),
    };

    test('checks per-flavor paths for Android, iOS and macOS', () {
      touch('android/app/src/dev/res/mipmap-hdpi/ic_launcher.png');
      touch(
        'ios/Runner/Assets.xcassets/AppIcon-prod.appiconset/app_icon_1024.png',
      );
      touch(
        'macos/Runner/Assets.xcassets/AppIcon-dev.appiconset/app_icon_16x16.png',
      );

      final found = detector.detect(
        config([
          Platform.android,
          Platform.ios,
          Platform.macos,
        ], flavors: flavors),
        root.path,
      );

      expect(found, [
        'Android [dev] mipmap icons',
        'iOS [prod] AppIcon (AppIcon-prod.appiconset)',
        'macOS [dev] AppIcon (AppIcon-dev.appiconset)',
      ]);
    });

    test('does not report unflavored Android assets', () {
      touch('android/app/src/main/res/mipmap-hdpi/ic_launcher.png');
      expect(
        detector.detect(
          config([Platform.android], flavors: flavors),
          root.path,
        ),
        isEmpty,
      );
    });

    test('uses the shared path for web, Linux and Windows', () {
      touch('web/favicon.ico');
      touch('linux/app_icon.png');
      touch('windows/runner/resources/app_icon.ico');
      expect(
        detector.detect(
          config([
            Platform.web,
            Platform.linux,
            Platform.windows,
          ], flavors: flavors),
          root.path,
        ),
        hasLength(3),
      );
    });
  });
}
