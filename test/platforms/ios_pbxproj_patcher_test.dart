import 'dart:io';

import 'package:flutter_app_icons_generator/src/platforms/ios/ios_flavor_ids.dart';
import 'package:flutter_app_icons_generator/src/platforms/ios/ios_pbxproj_patcher.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_build_settings.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_file.dart';
import 'package:test/test.dart';

import '../helpers/fixture_loader.dart';
import '../helpers/pbxproj_inspector.dart';

void main() {
  late Directory project;
  const flavors = {'dev', 'prod'};

  tearDown(() => project.deleteSync(recursive: true));

  File pbxprojFile() =>
      File('${project.path}/ios/Runner.xcodeproj/project.pbxproj');
  PbxprojInspector pbxproj() =>
      PbxprojInspector(pbxprojFile().readAsStringSync());

  for (final variant in FixtureLoader.pbxprojVariants) {
    group('patch on $variant', () {
      setUp(() => project = FixtureLoader.createProject(iosPbxproj: variant));

      test('is idempotent', () {
        IosPbxprojPatcher().patch(project.path, flavors);
        final first = pbxprojFile().readAsStringSync();
        IosPbxprojPatcher().patch(project.path, flavors);
        expect(pbxprojFile().readAsStringSync(), first);
      });

      test('adds one configuration per mode and flavor to Runner', () {
        IosPbxprojPatcher().patch(project.path, flavors);
        final names = pbxproj().configNames('Runner');
        for (final flavor in flavors) {
          for (final mode in ['Debug', 'Release', 'Profile']) {
            expect(names.where((n) => n == '$mode-$flavor'), hasLength(1));
          }
        }
      });

      test('leaves other targets and xcconfig-owned settings alone', () {
        final before = pbxproj();
        IosPbxprojPatcher().patch(project.path, flavors);
        final pbx = PbxprojFile.load(pbxprojFile().path);
        for (final t in pbx.section('PBXNativeTarget')) {
          if (pbx.getField(t, 'name') == 'Runner') continue;
          // Embedded targets get their own flavor configs (see updater tests).
          if (isEmbeddedProductType(pbx.getField(t, 'productType'))) continue;
          final name = pbx.getField(t, 'name')!;
          expect(pbxproj().configNames(name), before.configNames(name));
        }
        for (final c in pbx.buildConfigurations(pbx.findNativeTarget()!)) {
          if (!pbx.getField(c, 'name')!.contains('-')) continue;
          expect(pbx.getBuildSetting(c, 'PRODUCT_BUNDLE_IDENTIFIER'), isNull);
          expect(
            pbx.getBuildSetting(c, 'ASSETCATALOG_COMPILER_APPICON_NAME'),
            isNull,
          );
          expect(pbx.getField(c, 'baseConfigurationReference'), isNotNull);
        }
      });
    });
  }

  test('renames xcconfig references of an existing flavor', () {
    project = FixtureLoader.createProject(iosPbxproj: 'flavored');
    final text = pbxprojFile().readAsStringSync().replaceAll(
      'Debug-dev.xcconfig',
      'dev-debug.xcconfig',
    );
    pbxprojFile().writeAsStringSync(text);
    IosPbxprojPatcher().patch(project.path, {'dev'});
    final after = pbxprojFile().readAsStringSync();
    expect(after, isNot(contains('name = "dev-debug.xcconfig"')));
    expect(
      after,
      isNot(
        contains(
          '= {isa = PBXFileReference; lastKnownFileType = text.xcconfig; name = "dev-debug',
        ),
      ),
    );
    expect(
      after,
      isNot(
        contains(
          'baseConfigurationReference = 42CBED4EF25B1C66F15C69CA /* dev-debug',
        ),
      ),
    );
    expect(after, contains('path = "Flutter/Debug-dev.xcconfig"'));
    expect(after, contains(' /* Debug-dev.xcconfig */;'));
  });
}
