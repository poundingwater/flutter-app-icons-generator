import 'dart:convert';
import 'dart:io';

import 'package:flutter_app_icons_generator/src/cli/cli_runner.dart';
import 'package:image/image.dart' as img;
import 'package:test/test.dart';

import '../helpers/fixture_loader.dart';

/// Odd-but-valid inputs: bad images, unusual native file encodings and
/// missing optional directories. Every case must end with a message and a
/// documented exit code, never an uncaught exception.
void main() {
  late Directory project;

  tearDown(() {
    if (project.existsSync()) project.deleteSync(recursive: true);
  });

  void writePng(String name, {int size = 1024}) {
    final image = img.Image(width: size, height: size, numChannels: 4);
    img.fill(image, color: img.ColorRgba8(76, 175, 80, 255));
    File('${project.path}/$name').writeAsBytesSync(img.encodePng(image));
  }

  void writeConfig({String image = 'icon.png', String platforms = ''}) {
    File('${project.path}/flutter_app_icons_generator.yml').writeAsStringSync(
      '''
icon:
  image: $image
platforms:
${platforms.isEmpty ? '  - android\n  - ios\n  - macos\n  - web\n  - linux\n  - windows' : platforms}
''',
    );
  }

  Future<int> run([List<String> extra = const []]) => CliRunner(
    promptOverride: () => 'y',
  ).run(['-p', project.path, '--skip-git-check', ...extra]);

  Map<String, String> snapshot() => {
    for (final e in project.listSync(recursive: true))
      if (e is File) e.path: latin1.decode(e.readAsBytesSync()),
  };

  group('source images', () {
    setUp(() => project = FixtureLoader.createProject());

    test('zero-byte PNG fails with exit code 1 and no exception', () async {
      File('${project.path}/icon.png').writeAsBytesSync([]);
      writeConfig();
      expect(await run(), 1);
    });

    test('corrupt PNG fails with exit code 1 and no exception', () async {
      writePng('icon.png');
      final bytes = File('${project.path}/icon.png').readAsBytesSync();
      File(
        '${project.path}/icon.png',
      ).writeAsBytesSync(bytes.sublist(0, bytes.length ~/ 2));
      writeConfig();
      expect(await run(), 1);
    });

    test('garbage bytes with a .png name fail with exit code 1', () async {
      File('${project.path}/icon.png').writeAsBytesSync(List.filled(64, 7));
      writeConfig();
      expect(await run(), 1);
    });

    test(
      'PNG with huge declared dimensions is rejected, not decoded',
      () async {
        writePng('icon.png');
        final file = File('${project.path}/icon.png');
        final bytes = file.readAsBytesSync();
        // IHDR width/height live at byte offsets 16..23 (big endian).
        bytes.setRange(16, 24, [
          0x00,
          0x10,
          0x00,
          0x00,
          0x00,
          0x10,
          0x00,
          0x00,
        ]);
        // Fix the IHDR CRC (bytes 12..28 are the chunk type and data).
        bytes.setRange(29, 33, _crc32(bytes.sublist(12, 29)));
        file.writeAsBytesSync(bytes);
        writeConfig();
        expect(await run(), 1);
      },
    );
  });

  group('native files', () {
    setUp(() {
      project = FixtureLoader.createProject();
      writePng('icon.png');
      writeConfig();
    });

    /// Rewrites every text file under the native directories with [transform].
    void rewriteNativeFiles(String Function(String) transform) {
      for (final entity in project.listSync(recursive: true)) {
        if (entity is! File || entity.path.endsWith('.png')) continue;
        if (entity.path.endsWith('flutter_app_icons_generator.yml')) continue;
        entity.writeAsStringSync(transform(entity.readAsStringSync()));
      }
    }

    test('CRLF line endings are accepted and the run is idempotent', () async {
      rewriteNativeFiles(
        (s) => s.replaceAll('\r\n', '\n').replaceAll('\n', '\r\n'),
      );
      expect(await run(), 0);
      final first = snapshot();
      expect(await run(), 0);
      expect(snapshot(), first);
    });

    test('tab indentation is accepted and the run is idempotent', () async {
      rewriteNativeFiles((s) => s.replaceAll('    ', '\t'));
      expect(await run(), 0);
      final first = snapshot();
      expect(await run(), 0);
      expect(snapshot(), first);
    });

    test('a UTF-8 BOM never causes an uncaught exception', () async {
      rewriteNativeFiles((s) => s.startsWith('\uFEFF') ? s : '\uFEFF$s');
      final code = await run();
      expect(code, anyOf(0, 1));
    });

    test('a missing web/ directory is created, not fatal', () async {
      Directory('${project.path}/web').deleteSync(recursive: true);
      expect(await run(), 0);
      expect(File('${project.path}/web/manifest.json').existsSync(), isTrue);
    });

    test('missing native directories do not abort the run', () async {
      for (final dir in ['linux', 'windows', 'web']) {
        Directory('${project.path}/$dir').deleteSync(recursive: true);
      }
      expect(await run(), 0);
    });
  });

  group('exit codes', () {
    setUp(() => project = FixtureLoader.createProject());

    test('missing config exits 1', () async {
      expect(await run(), 1);
    });

    test('invalid YAML exits 1', () async {
      File(
        '${project.path}/flutter_app_icons_generator.yml',
      ).writeAsStringSync('icon: [unclosed');
      expect(await run(), 1);
    });

    test('unknown flag exits 1', () async {
      expect(await run(['--nope']), 1);
    });

    test('external source path exits 1 and writes nothing', () async {
      final outside = Directory.systemTemp.createTempSync('outside_icon_');
      addTearDown(() => outside.deleteSync(recursive: true));
      final image = img.Image(width: 1024, height: 1024, numChannels: 4);
      File('${outside.path}/icon.png').writeAsBytesSync(img.encodePng(image));
      writeConfig(image: '${outside.path}/icon.png');
      final before = snapshot();
      expect(await run(), 1);
      expect(snapshot(), before);
      expect(await run(['--allow-external-paths']), 0);
    });

    test('invalid flavor name exits 1 and writes nothing', () async {
      writePng('icon.png');
      File('${project.path}/flutter_app_icons_generator.yml').writeAsStringSync(
        '''
flavors:
  "../evil":
    bundle_identifier: com.example.evil
    icon:
      image: icon.png
platforms:
  - android
''',
      );
      final before = snapshot();
      expect(await run(), 1);
      expect(snapshot(), before);
    });
  });
}

/// CRC-32 of [data] as four big-endian bytes (the PNG chunk checksum).
List<int> _crc32(List<int> data) {
  var crc = 0xFFFFFFFF;
  for (final byte in data) {
    crc ^= byte;
    for (var i = 0; i < 8; i++) {
      crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  crc ^= 0xFFFFFFFF;
  return [crc >> 24, crc >> 16, crc >> 8, crc].map((b) => b & 0xFF).toList();
}
