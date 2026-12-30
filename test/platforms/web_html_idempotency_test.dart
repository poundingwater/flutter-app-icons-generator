import 'dart:io';
import 'package:flutter_app_icons_generator/src/config/models/splash_config.dart';
import 'package:flutter_app_icons_generator/src/platforms/web/web_splash_generator.dart';
import 'package:flutter_app_icons_generator/src/platforms/web/web_updater.dart';
import 'package:image/image.dart' as img;
import 'package:test/test.dart';

import '../helpers/fixture_loader.dart';

/// Covers the accepted regex exception for `web/index.html` (see the task
/// `06-structured-file-hardening/todo_2`): repeated runs must not change it.
void main() {
  late Directory project;

  setUp(() => project = FixtureLoader.createProject());
  tearDown(() => project.deleteSync(recursive: true));

  File index() => File('${project.path}/web/index.html');

  test('WebUpdater leaves index.html unchanged on a second run', () async {
    await WebUpdater().update(project.path);
    final first = index().readAsStringSync();
    await WebUpdater().update(project.path);
    expect(index().readAsStringSync(), first);
  });

  test(
    'WebSplashGenerator leaves index.html unchanged on a second run',
    () async {
      final image = File('${project.path}/splash_source.png')
        ..writeAsBytesSync(
          img.encodePng(img.Image(width: 1024, height: 1024, numChannels: 4)),
        );
      final config = SplashConfig(
        imagePath: image.path,
        backgroundColor: '#112233',
      );
      final generator = WebSplashGenerator.defaults();

      await generator.generate(config, project.path);
      final first = index().readAsStringSync();
      expect(first, contains('id="flutter-splash"'));
      await generator.generate(config, project.path);
      expect(index().readAsStringSync(), first);
    },
  );
}
