import 'dart:io';

import 'package:flutter_app_icons_generator/src/shared/exceptions.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_atomic_writer.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_file.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_id_generator.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_tokenizer.dart';
import 'package:test/test.dart';

const _newId = 'AAAAAAAAAAAAAAAAAAAAAAAA';

class _FailingWriter implements PbxprojWriter {
  @override
  void write(String path, String content) {
    File('$path.tmp').writeAsStringSync(content.substring(0, 10));
    throw const FileSystemException('disk full');
  }
}

void main() {
  test('generated IDs are 24 uppercase hex characters and unique', () {
    final gen = PbxprojIdGenerator();
    final seen = <String>{};
    for (var i = 0; i < 500; i++) {
      final id = gen.generate((_) => false);
      expect(id, matches(RegExp(r'^[0-9A-F]{24}$')));
      expect(seen.add(id), isTrue);
    }
  });

  test('generated IDs skip taken values', () {
    var calls = 0;
    final id = PbxprojIdGenerator().generate((_) => ++calls < 3);
    expect(calls, 3);
    expect(id, hasLength(24));
  });

  test('addObject without an ID generates one not in the file', () {
    final src = File(
      'test/fixtures/variants/ios/default.pbxproj',
    ).readAsStringSync();
    final file = PbxprojFile.parse(src);
    final added = file.addObject(isa: 'PBXGroup', fields: {'name': 'G'});
    expect(src.contains(added.id), isFalse);
    expect(added.id, hasLength(24));
  });

  group('save', () {
    late Directory dir;
    late String path;
    late String original;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('pbx');
      path = '${dir.path}/project.pbxproj';
      original = File(
        'test/fixtures/variants/ios/default.pbxproj',
      ).readAsStringSync();
      File(path).writeAsStringSync(original);
    });
    tearDown(() => dir.deleteSync(recursive: true));

    test('writes the mutated file and leaves no temp file', () {
      final file = PbxprojFile.load(path);
      file.addObject(id: _newId, isa: 'PBXGroup', fields: {'name': 'G'});
      file.save();
      expect(PbxprojFile.load(path).objectById(_newId), isNotNull);
      expect(File('$path.tmp').existsSync(), isFalse);
    });

    test('a failing write keeps the original byte-identical', () {
      final file = PbxprojFile.load(path);
      file.addObject(id: _newId, isa: 'PBXGroup', fields: {'name': 'G'});
      expect(
        () => file.save(writer: _FailingWriter()),
        throwsA(isA<PbxprojWriteException>()),
      );
      expect(File(path).readAsStringSync(), original);
    });

    test('a model that no longer re-parses is not written', () {
      final file = PbxprojFile.load(path);
      file.document.tokens.add(const PbxToken(PbxTokenType.rightBrace, '}', 0));
      expect(file.save, throwsA(isA<PbxprojWriteException>()));
      expect(File(path).readAsStringSync(), original);
    });

    test('a model whose IDs differ from the text is not written', () {
      final file = PbxprojFile.load(path);
      file.document.objects.remove(file.section('PBXGroup').first.id);
      expect(file.save, throwsA(isA<PbxprojWriteException>()));
      expect(File(path).readAsStringSync(), original);
    });

    test('an in-memory file needs a path', () {
      final file = PbxprojFile.parse(original);
      expect(file.save, throwsA(isA<PbxprojWriteException>()));
    });
  });
}
