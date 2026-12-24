import 'dart:io';

import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_section_parser.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_serializer.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_tokenizer.dart';
import 'package:test/test.dart';

void main() {
  final fixtures = [
    for (final platform in ['ios', 'macos'])
      for (final name in [
        'default',
        'flavored',
        'with_extension',
        'with_runner_tests',
      ])
        'test/fixtures/variants/$platform/$name.pbxproj',
  ];

  // Hand-sanitized: CocoaPods with objectVersion 46, and Swift packages.
  const extra = [
    'test/fixtures/variants/ios/cocoapods_legacy.pbxproj',
    'test/fixtures/variants/macos/spm_packages.pbxproj',
  ];

  test('has all 8 fixtures', () => expect(fixtures, hasLength(8)));

  for (final path in [...fixtures, ...extra]) {
    test('parse then serialize is byte-identical: $path', () {
      final content = File(path).readAsStringSync();
      final doc = const PbxprojSectionParser().parse(content, path: path);
      expect(const PbxprojSerializer().serialize(doc), equals(content));
    });
  }

  for (final path in fixtures) {
    test('tokenize then join is byte-identical: $path', () {
      final content = File(path).readAsStringSync();
      final tokens = const PbxprojTokenizer().tokenize(content);
      expect(tokens.map((t) => t.text).join(), equals(content));
      // Offsets must be contiguous.
      var offset = 0;
      for (final t in tokens) {
        expect(t.offset, offset);
        offset = t.end;
      }
    });
  }

  test('tokenizes quoted strings with escapes and both comment styles', () {
    const src = '// hi\n{ a = "x\\"y"; /* c */ b = (1, 2); }';
    final tokens = const PbxprojTokenizer().tokenize(src);
    expect(tokens.map((t) => t.text).join(), src);
    expect(tokens.first.type, PbxTokenType.comment);
    expect(tokens.any((t) => t.text == '"x\\"y"'), isTrue);
  });
}
