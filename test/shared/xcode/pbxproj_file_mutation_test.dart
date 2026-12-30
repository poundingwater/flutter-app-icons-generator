import 'dart:io';

import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_file.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_object.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_serializer.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_value_writer.dart';
import 'package:test/test.dart';

const _all = [
  'ios/default',
  'ios/flavored',
  'ios/with_extension',
  'ios/with_runner_tests',
  'ios/cocoapods_legacy',
  'macos/default',
  'macos/flavored',
  'macos/with_extension',
  'macos/with_runner_tests',
  'macos/spm_packages',
];

const _newId = 'AAAAAAAAAAAAAAAAAAAAAAAA';

String _text(PbxprojFile f) => const PbxprojSerializer().serialize(f.document);

void main() {
  for (final name in _all) {
    group(name, () {
      final path = 'test/fixtures/variants/$name.pbxproj';
      final original = File(path).readAsStringSync();
      late PbxprojFile file;
      setUp(() => file = PbxprojFile.parse(original, path: path));

      test('addObject to an existing section, then removeObject', () {
        final added = file.addObject(
          id: _newId,
          isa: 'PBXBuildFile',
          comment: 'X in Resources',
          fields: {'fileRef': const PbxRef('BBBBBBBBBBBBBBBBBBBBBBBB', 'X')},
        );
        expect(_text(file), contains('$_newId /* X in Resources */ = {isa'));
        file.removeObject(added);
        expect(_text(file), original);
      });

      test('addObject creates a missing section, removeObject drops it', () {
        final added = file.addObject(
          id: _newId,
          isa: 'PBXAggregateTarget',
          fields: {'name': 'Agg', 'buildPhases': <Object>[]},
        );
        expect(_text(file), contains('/* Begin PBXAggregateTarget section */'));
        file.removeObject(added);
        expect(_text(file), original);
      });

      test('addObject with the same ID twice changes nothing', () {
        void add() => file.addObject(
          id: _newId,
          isa: 'PBXGroup',
          fields: {'name': 'G', 'children': <Object>[]},
        );
        add();
        final once = _text(file);
        add();
        expect(_text(file), once);
        expect(once, isNot(original));
      });

      test('array add then remove restores bytes; each is idempotent', () {
        final phase = file.document.objects.values.firstWhere(
          (o) => o.fields['files'] is PbxArray,
        );
        void add() =>
            file.addToArrayField(phase, 'files', _newId, comment: 'c');
        add();
        final once = _text(file);
        expect(once, contains('$_newId /* c */'));
        add();
        expect(_text(file), once);
        void remove() => file.removeFromArrayField(phase, 'files', _newId);
        remove();
        expect(_text(file), original);
        remove();
        expect(_text(file), original);
      });

      test('removeObject leaves no references to the removed ID', () {
        final victim = file.section('PBXBuildFile').first;
        file.removeObject(victim);
        expect(file.objectById(victim.id), isNull);
        expect(_text(file).contains(victim.id), isFalse);
        PbxprojFile.parse(_text(file)); // still parses
      });

      test('setField replaces a value and restores it; is idempotent', () {
        final target = file.findNativeTarget()!;
        final old = file.getField(target, 'name')!;
        void set(String v) =>
            file.setField(file.objectById(target.id)!, 'name', v);
        set('Renamed App');
        final once = _text(file);
        expect(once, contains('name = "Renamed App";'));
        set('Renamed App');
        expect(_text(file), once);
        set(old);
        expect(_text(file), original);
      });

      test('setField appends a new key to multi-line and inline objects', () {
        final target = file.findNativeTarget()!;
        file.setField(target, 'extraKey', 'v');
        final ref = file.section('PBXBuildFile').first;
        file.setField(ref, 'settings', {
          'ATTRIBUTES': <Object>['Public'],
        });
        final text = _text(file);
        expect(text, contains('\t\t\textraKey = v;\n'));
        expect(text, contains('settings = {ATTRIBUTES = (Public, ); }; };'));
        final reparsed = PbxprojFile.parse(text);
        expect(reparsed.document.objects.keys, file.document.objects.keys);
      });

      test('mutated output passes plutil -lint', () {
        file.addObject(
          id: _newId,
          isa: 'PBXBuildFile',
          fields: {'fileRef': const PbxRef('BBBBBBBBBBBBBBBBBBBBBBBB')},
        );
        file.removeObject(file.section('PBXBuildFile').first);
        final tmp = File('${Directory.systemTemp.createTempSync().path}/p')
          ..writeAsStringSync(_text(file));
        final result = Process.runSync('plutil', ['-lint', tmp.path]);
        expect(result.exitCode, 0, reason: '${result.stdout}');
      }, skip: Platform.isMacOS ? false : 'plutil is macOS only');
    });
  }

  test('setField quotes and escapes special strings so they read back', () {
    final file = PbxprojFile.parse(
      File('test/fixtures/variants/ios/default.pbxproj').readAsStringSync(),
    );
    for (final v in [
      'a b',
      'q"uote',
      r'back\slash',
      'two\nlines',
      '',
      'a//b',
    ]) {
      file.setField(file.findNativeTarget()!, 'name', v);
      expect(file.getField(file.findNativeTarget()!, 'name'), v);
    }
  });
}
