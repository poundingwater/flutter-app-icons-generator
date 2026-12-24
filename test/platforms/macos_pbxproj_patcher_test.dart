import 'dart:io';

import 'package:flutter_app_icons_generator/src/platforms/macos/macos_pbxproj_patcher.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_build_settings.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_file.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_object.dart';
import 'package:test/test.dart';

import '../helpers/fixture_loader.dart';
import '../helpers/pbxproj_inspector.dart';

void main() {
  late Directory project;
  const flavors = {'dev', 'prod'};

  tearDown(() => project.deleteSync(recursive: true));

  File pbxprojFile() =>
      File('${project.path}/macos/Runner.xcodeproj/project.pbxproj');
  PbxprojInspector pbxproj() =>
      PbxprojInspector(pbxprojFile().readAsStringSync());

  for (final variant in FixtureLoader.pbxprojVariants) {
    group('patch on $variant', () {
      setUp(() => project = FixtureLoader.createProject(macosPbxproj: variant));

      test('is idempotent', () {
        MacosPbxprojPatcher().patch(project.path, flavors);
        final first = pbxprojFile().readAsStringSync();
        MacosPbxprojPatcher().patch(project.path, flavors);
        expect(pbxprojFile().readAsStringSync(), first);
      });

      test('adds one configuration per mode and flavor to Runner', () {
        MacosPbxprojPatcher().patch(project.path, flavors);
        final names = pbxproj().configNames('Runner');
        for (final flavor in flavors) {
          for (final mode in ['Debug', 'Release', 'Profile']) {
            expect(names.where((n) => n == '$mode-$flavor'), hasLength(1));
          }
        }
      });

      test('leaves other targets and xcconfig-owned settings alone', () {
        final before = pbxproj();
        MacosPbxprojPatcher().patch(project.path, flavors);
        final pbx = PbxprojFile.load(pbxprojFile().path);
        for (final t in pbx.section('PBXNativeTarget')) {
          if (pbx.getField(t, 'name') == 'Runner') continue;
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

  test('lists new xcconfig files in the Flutter group', () {
    project = FixtureLoader.createProject();
    MacosPbxprojPatcher().patch(project.path, {'dev'});
    final pbx = PbxprojFile.load(pbxprojFile().path);
    final ref = pbx.findFileReference(path: 'Flutter/Debug-dev.xcconfig')!;
    final group = pbx
        .section('PBXGroup')
        .firstWhere((g) => pbx.getField(g, 'path') == 'Flutter');
    final children = group.fields['children'] as PbxArray;
    expect(
      children.items.whereType<PbxString>().map((i) => i.value),
      contains(ref.id),
    );
  });

  test('renames xcconfig references of an existing flavor', () {
    project = FixtureLoader.createProject(macosPbxproj: 'flavored');
    final text = pbxprojFile().readAsStringSync().replaceAll(
      'Debug-dev.xcconfig',
      'dev-debug.xcconfig',
    );
    pbxprojFile().writeAsStringSync(text);
    MacosPbxprojPatcher().patch(project.path, {'dev'});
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
          'baseConfigurationReference = 611BEB1A1C748022436A61EE /* dev-debug',
        ),
      ),
    );
    expect(after, contains('path = "Flutter/Debug-dev.xcconfig"'));
    expect(after, contains(' /* Debug-dev.xcconfig */;'));
  });
}
