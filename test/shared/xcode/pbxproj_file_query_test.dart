import 'dart:io';

import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_file.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_runner_reader.dart';
import 'package:test/test.dart';

const _core = [
  'ios/default',
  'ios/flavored',
  'ios/with_extension',
  'ios/with_runner_tests',
  'macos/default',
  'macos/flavored',
  'macos/with_extension',
  'macos/with_runner_tests',
];

// Sanitized extras: the app target is named App and has no Resources phase.
const _extra = ['ios/cocoapods_legacy', 'macos/spm_packages'];
const _all = [..._core, ..._extra];

String _path(String name) => 'test/fixtures/variants/$name.pbxproj';

/// Reverses the order of the `Begin X section` blocks (a valid pbxproj).
String _reorderSections(String content) {
  final blocks = RegExp(
    r'/\* Begin (\w+) section \*/.*?/\* End \1 section \*/\n',
    dotAll: true,
  ).allMatches(content).toList();
  final first = blocks.first.start;
  final last = blocks.last.end;
  final reversed = blocks.reversed.map((m) => m.group(0)).join('\n');
  return content.substring(0, first) + reversed + content.substring(last);
}

/// The values the queries must return, independent of section order.
Map<String, Object?> _snapshot(PbxprojFile file) {
  final runner = file.findNativeTarget();
  return {
    'runner': runner?.id,
    'resources': runner == null ? null : file.resourcesBuildPhase(runner)?.id,
    'sources': runner == null ? null : file.sourcesBuildPhase(runner)?.id,
    'phase': file.runnerResourcesPhase()?.id,
    'targets': (file.section('PBXNativeTarget').map((t) => t.id).toList()
      ..sort()),
  };
}

void main() {
  for (final name in _all) {
    group(name, () {
      late String content;
      late PbxprojFile file;

      setUp(() {
        content = File(_path(name)).readAsStringSync();
        file = PbxprojFile.load(_path(name));
      });

      test('findNativeTarget returns the app target', () {
        final runner = file.findNativeTarget()!;
        expect(
          file.getField(runner, 'productType'),
          PbxprojFile.appProductType,
        );
      });

      if (_extra.contains(name)) return;

      test('findNativeTarget returns Runner, not tests or extensions', () {
        final runner = file.findNativeTarget()!;
        expect(file.getField(runner, 'name'), 'Runner');
        expect(
          file.getField(runner, 'productType'),
          PbxprojFile.appProductType,
        );
        expect(file.findNativeTargetByName('Runner')!.id, runner.id);
      });

      test('findNativeTargetByName finds other targets, null if absent', () {
        for (final t in file.section('PBXNativeTarget')) {
          final n = file.getField(t, 'name')!;
          expect(file.findNativeTargetByName(n)!.id, t.id);
        }
        expect(file.findNativeTargetByName('NoSuchTarget'), isNull);
      });

      test('findNativeTarget filters by productType', () {
        final tests = file.findNativeTarget(
          productType: 'com.apple.product-type.bundle.unit-test',
        );
        if (name.endsWith('with_runner_tests') ||
            name.endsWith('flavored') ||
            name.endsWith('with_extension')) {
          expect(file.getField(tests!, 'name'), 'RunnerTests');
        }
        expect(file.findNativeTarget(productType: 'nope'), isNull);
      });

      test('resources and sources phases belong to Runner', () {
        final runner = file.findNativeTarget()!;
        final res = file.resourcesBuildPhase(runner)!;
        final src = file.sourcesBuildPhase(runner)!;
        expect(res.isa, 'PBXResourcesBuildPhase');
        expect(src.isa, 'PBXSourcesBuildPhase');
        final ids = runner.fields['buildPhases'].toString();
        expect(ids, isNotNull);
        expect(
          file.section('PBXResourcesBuildPhase').map((p) => p.id),
          contains(res.id),
        );
      });

      test('runnerResourcesPhase matches PbxprojRunnerReader', () {
        final strict = file.runnerResourcesPhase()!;
        final legacy = PbxprojRunnerReader(content).findRunnerResourcesPhase()!;
        expect(strict.id, legacy.id);
        expect(strict.start, legacy.start);
        expect(strict.end, legacy.end);
        expect(strict.filesOpenEnd, legacy.filesOpenEnd);
        expect(strict.filesCloseStart, legacy.filesCloseStart);
      });

      test('file reference and build file lookups', () {
        final ref = file
            .section('PBXFileReference')
            .firstWhere((r) => file.getField(r, 'path') != null);
        final path = file.getField(ref, 'path')!;
        expect(
          file.getField(file.findFileReference(path: path)!, 'path'),
          path,
        );
        expect(file.findFileReference(path: 'does/not/exist'), isNull);
        expect(file.findBuildFile(fileRefId: 'MISSING'), isNull);
        for (final bf in file.section('PBXBuildFile')) {
          final id = file.getField(bf, 'fileRef');
          if (id == null) continue;
          expect(file.findBuildFile(fileRefId: id), isNotNull);
          expect(file.findBuildFile(fileRefId: id)!.isa, 'PBXBuildFile');
        }
      });

      test('section and getField', () {
        expect(file.section('PBXProject'), hasLength(1));
        expect(file.section('PBXNoSuchIsa'), isEmpty);
        final project = file.section('PBXProject').single;
        expect(file.getField(project, 'nope'), isNull);
        expect(file.getField(project, 'isa'), 'PBXProject');
        expect(file.getField(project, 'targets'), isNull); // array, not string
      });

      test('queries are identical with sections reordered', () {
        final reordered = _reorderSections(content);
        expect(reordered, isNot(content));
        final other = PbxprojFile.parse(reordered);
        expect(_snapshot(other), _snapshot(file));
      });
    });
  }

  test('findFileReference locates the asset catalog and its build file', () {
    final file = PbxprojFile.load(_path('ios/default'));
    final ref = file.findFileReference(path: 'Assets.xcassets')!;
    final bf = file.findBuildFile(fileRefId: ref.id)!;
    expect(file.getField(bf, 'fileRef'), ref.id);
  });
}
