import 'dart:io';

import 'package:flutter_app_icons_generator/src/cli/pipeline_step.dart';
import 'package:flutter_app_icons_generator/src/cli/unflavored_icon_notice_step.dart';
import 'package:flutter_app_icons_generator/src/config/config_model.dart';
import 'package:flutter_app_icons_generator/src/flavors/flavor_model.dart';
import 'package:flutter_app_icons_generator/src/shared/constants.dart';
import 'package:test/test.dart';

import '../helpers/pipeline_fakes.dart';

void main() {
  late RecordingLogger logger;
  late Directory tempDir;

  setUp(() {
    logger = RecordingLogger();
    tempDir = Directory.systemTemp.createTempSync('unflavored_notice_');
  });
  tearDown(() => tempDir.deleteSync(recursive: true));

  const icon = IconConfig(allPlatforms: 'icon.png');
  const flavors = {
    'dev': FlavorConfig(icon: icon, bundleIdentifier: 'com.example.dev'),
  };

  void makeSet(String platform) => Directory(
    '${tempDir.path}/$platform/Runner/Assets.xcassets/AppIcon.appiconset',
  ).createSync(recursive: true);

  Future<void> run(AppIconsConfig config) async {
    final context = PipelineContext(projectRoot: tempDir.path, logger: logger)
      ..config = config;
    await UnflavoredIconNoticeStep().run(context);
  }

  test('warns for each platform that has the stale set', () async {
    makeSet('ios');
    makeSet('macos');
    await run(
      const AppIconsConfig(
        icon: icon,
        flavors: flavors,
        platforms: {Platform.ios, Platform.macos},
      ),
    );
    expect(logger.infos, hasLength(2));
    expect(logger.infos.first, contains('ios/Runner'));
    expect(logger.infos.last, contains('macos/Runner'));
  });

  test('is silent without flavors', () async {
    makeSet('ios');
    await run(const AppIconsConfig(icon: icon, platforms: {Platform.ios}));
    expect(logger.infos, isEmpty);
  });

  test(
    'is silent when the platform is not configured or set is absent',
    () async {
      makeSet('macos');
      await run(
        const AppIconsConfig(
          icon: icon,
          flavors: flavors,
          platforms: {Platform.ios},
        ),
      );
      expect(logger.infos, isEmpty);
    },
  );
}
