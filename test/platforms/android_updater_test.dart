import 'dart:io';

import 'package:flutter_app_icons_generator/src/config/config_model.dart';
import 'package:flutter_app_icons_generator/src/flavors/flavor_model.dart';
import 'package:flutter_app_icons_generator/src/platforms/android/android_updater.dart';
import 'package:test/test.dart';

import '../helpers/fixture_loader.dart';

void main() {
  late Directory project;
  late AndroidUpdater updater;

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

  setUp(() => updater = AndroidUpdater());
  tearDown(() => project.deleteSync(recursive: true));

  File manifest() =>
      File('${project.path}/android/app/src/main/AndroidManifest.xml');

  group('manifest icon attribute', () {
    setUp(() => project = FixtureLoader.createProject());

    test('keeps the fixture manifest unchanged', () async {
      final before = manifest().readAsStringSync();
      await updater.update(project.path);
      expect(manifest().readAsStringSync(), before);
    });

    test('adds android:icon when missing', () async {
      manifest().writeAsStringSync(
        manifest().readAsStringSync().replaceAll(
          RegExp(r'\s*android:icon="[^"]*"'),
          '',
        ),
      );
      expect(manifest().readAsStringSync(), isNot(contains('android:icon')));

      await updater.update(project.path);

      expect(
        manifest().readAsStringSync(),
        contains('android:icon="@mipmap/ic_launcher"'),
      );
      final once = manifest().readAsStringSync();
      await updater.update(project.path);
      expect(manifest().readAsStringSync(), once);
    });

    test('replaces a different android:icon value', () async {
      manifest().writeAsStringSync(
        manifest().readAsStringSync().replaceAll(
          '@mipmap/ic_launcher',
          '@drawable/old_icon',
        ),
      );

      await updater.update(project.path);

      final content = manifest().readAsStringSync();
      expect(content, contains('android:icon="@mipmap/ic_launcher"'));
      expect(content, isNot(contains('old_icon')));
      await updater.update(project.path);
      expect(manifest().readAsStringSync(), content);
    });

    test('does nothing when the manifest does not exist', () async {
      manifest().deleteSync();
      await updater.update(project.path);
      expect(manifest().existsSync(), isFalse);
    });
  });

  for (final gradle in GradleFlavor.values) {
    final fileName = gradle == GradleFlavor.kts
        ? 'build.gradle.kts'
        : 'build.gradle';

    group('productFlavors in $fileName', () {
      late File script;

      setUp(() {
        project = FixtureLoader.createProject(gradle: gradle);
        script = File('${project.path}/android/app/$fileName');
      });

      test('inserts flavorDimensions and one block per flavor', () async {
        await updater.configureProductFlavors(project.path, flavors);

        final content = script.readAsStringSync();
        expect(content, contains('flavorDimensions'));
        expect('productFlavors {'.allMatches(content), hasLength(1));
        expect(content, contains('com.example.sample.dev'));
        expect(content, contains('"com.example.sample"'));
        // Inserted after defaultConfig, before buildTypes.
        expect(
          content.indexOf('productFlavors'),
          greaterThan(content.indexOf('defaultConfig')),
        );
        expect(
          content.indexOf('productFlavors'),
          lessThan(content.indexOf('buildTypes')),
        );
      });

      test('second call leaves the file unchanged', () async {
        await updater.configureProductFlavors(project.path, flavors);
        final once = script.readAsStringSync();

        await updater.configureProductFlavors(project.path, flavors);
        await updater.configureProductFlavors(project.path, flavors);

        expect(script.readAsStringSync(), once);
      });

      test('replaces the block when the flavor set changes', () async {
        await updater.configureProductFlavors(project.path, flavors);
        await updater.configureProductFlavors(project.path, {
          'staging': const FlavorConfig(
            icon: IconConfig(allPlatforms: 'a.png'),
            bundleIdentifier: 'com.example.sample.staging',
          ),
        });

        final content = script.readAsStringSync();
        expect(content, contains('staging'));
        expect(content, isNot(contains('com.example.sample"')));
        expect(content, isNot(contains('com.example.sample.dev')));
        expect('productFlavors {'.allMatches(content), hasLength(1));
      });

      test('keeps indentation of the code after the block', () async {
        await updater.configureProductFlavors(project.path, flavors);
        await updater.configureProductFlavors(project.path, flavors);

        expect(script.readAsStringSync(), contains('\n    buildTypes {'));
      });
    });
  }
}
