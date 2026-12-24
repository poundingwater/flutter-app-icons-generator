import 'dart:io';

import 'package:flutter_app_icons_generator/src/shared/exceptions.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_document.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_object.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_section_parser.dart';
import 'package:test/test.dart';

const _dir = 'test/fixtures/variants';

/// Expected total objects, native targets and distinct `isa` values.
const _expected = <String, ({int objects, int targets, int isas})>{
  'ios/default': (objects: 47, targets: 1, isas: 15),
  'ios/with_runner_tests': (objects: 60, targets: 2, isas: 17),
  'ios/with_extension': (objects: 73, targets: 3, isas: 17),
  'ios/flavored': (objects: 78, targets: 2, isas: 17),
  'macos/default': (objects: 56, targets: 1, isas: 18),
  'macos/with_runner_tests': (objects: 70, targets: 2, isas: 18),
  'macos/with_extension': (objects: 84, targets: 3, isas: 18),
  'macos/flavored': (objects: 88, targets: 2, isas: 18),
  'ios/cocoapods_legacy': (objects: 14, targets: 1, isas: 9),
  'macos/spm_packages': (objects: 8, targets: 1, isas: 8),
};

PbxprojDocument _load(String name) => const PbxprojSectionParser().parse(
  File('$_dir/$name.pbxproj').readAsStringSync(),
);

List<String> _targetTypes(PbxprojDocument doc) => [
  for (final t in doc.byIsa('PBXNativeTarget')) t.body.string('productType')!,
];

PbxprojParseException _parseError(String src) {
  try {
    const PbxprojSectionParser().parse(src, path: 'p.pbxproj');
  } on PbxprojParseException catch (e) {
    return e;
  }
  fail('Expected PbxprojParseException');
}

void main() {
  for (final e in _expected.entries) {
    test('object counts and isa values: ${e.key}', () {
      final src = File('$_dir/${e.key}.pbxproj').readAsStringSync();
      final doc = const PbxprojSectionParser().parse(src);
      final isas = doc.objects.values.map((o) => o.isa).toSet();
      expect(doc.objects, hasLength(e.value.objects));
      expect(isas, hasLength(e.value.isas));
      expect(doc.byIsa('PBXNativeTarget'), hasLength(e.value.targets));
      expect(isas, containsAll(['PBXProject', 'PBXNativeTarget']));
      // Every span points at the object's own ID.
      for (final o in doc.objects.values) {
        expect(src.substring(o.start).startsWith(o.id), isTrue);
        expect(src[o.end - 1], ';');
      }
    });
  }

  group('targets', () {
    test('with_extension has app and extension targets', () {
      final types = _targetTypes(_load('macos/with_extension'));
      expect(types.where((t) => t.endsWith('application')), hasLength(1));
      expect(types.where((t) => t.endsWith('app-extension')), hasLength(1));
    });

    test('flavored has the app and its unit-test targets', () {
      final types = _targetTypes(_load('ios/flavored'));
      expect(types.where((t) => t.endsWith('application')), hasLength(1));
      expect(types.where((t) => t.endsWith('unit-test')), hasLength(1));
    });

    test('keeps comments and decodes quoted strings', () {
      final doc = _load('ios/cocoapods_legacy');
      final script = doc.objects['A6000000000000000000001']!;
      expect(script.comment, '[CP] Check Pods Manifest.lock');
      final text = script.body.string('shellScript')!;
      expect(text, contains('"\${PODS_ROOT}/Manifest.lock"'));
      expect(text, contains('\n'));
      expect(text, contains(r'C:\\tmp'));
      final file = doc.objects['A2000000000000000000004']!;
      expect(file.body.string('path'), 'Docs/Café Ünïcode ☕.txt');
      final flags = doc.objects['A9000000000000000000001']!.body;
      final ld =
          (flags.entries['buildSettings']! as PbxDict).entries['OTHER_LDFLAGS']!
              as PbxArray;
      expect((ld.items.last as PbxString).value, '-l"c++"');
    });

    test('arrays accept missing and present trailing commas', () {
      final doc = _load('ios/cocoapods_legacy');
      final phases =
          doc.objects['A5000000000000000000001']!.fields['buildPhases']!;
      expect((phases as PbxArray).items, hasLength(2));
      final files = doc.objects['A3000000000000000000001']!.fields['files']!;
      expect((files as PbxArray).items, hasLength(1));
    });

    test('single-line objects are parsed', () {
      final doc = _load('ios/cocoapods_legacy');
      final f = doc.objects['A1000000000000000000001']!;
      expect(f.isa, 'PBXBuildFile');
      expect(f.body.string('fileRef'), 'A2000000000000000000001');
    });
  });

  group('fails closed', () {
    final good = File('$_dir/ios/default.pbxproj').readAsStringSync();

    test('truncated at every 997th offset throws typed exception', () {
      for (var n = 0; n < good.length - 1; n += 997) {
        final e = _parseError(good.substring(0, n));
        expect(e.path, 'p.pbxproj');
        expect(e.line, greaterThanOrEqualTo(1));
      }
    });

    test('unterminated string and comment', () {
      expect(_parseError('{ a = "abc; }').detail, contains('Unterminated'));
      expect(_parseError(r'{ a = "abc\"; }').detail, contains('Unterminated'));
      expect(
        _parseError('{ a = b; /* open }').detail,
        contains('Unterminated'),
      );
    });

    test('malformed structure reports line and column', () {
      final e = _parseError('{\n  objects = {\n    A = ;\n  };\n}');
      expect(e.line, 3);
      expect(e.column, 9);
      expect(e.message, contains('p.pbxproj'));
      expect(_parseError('{ a = b }').detail, contains('Expected ";"'));
      expect(_parseError('{ a = (b c); }').detail, contains('Expected ","'));
      expect(_parseError('{ a = b; } x').detail, contains('after document'));
      expect(_parseError('(a)').detail, contains('dictionary'));
    });

    test('missing objects, missing isa, duplicate ids', () {
      expect(_parseError('{ a = b; }').detail, contains('objects'));
      expect(
        _parseError('{ objects = { A = { x = y; }; }; }').detail,
        contains('isa'),
      );
      expect(
        _parseError(
          '{ objects = { A = { isa = X; }; A = { isa = X; }; }; }',
        ).detail,
        contains('Duplicate'),
      );
    });
  });
}
