import 'dart:io';

import 'package:flutter_app_icons_generator/src/cli/cli_runner.dart';
import 'package:image/image.dart' as img;
import 'package:test/test.dart';

import '../helpers/fixture_loader.dart';

/// Runs the full pipeline twice on a fixture project and asserts the second
/// run changes nothing.
void main() {
  late Directory project;

  tearDown(() {
    if (project.existsSync()) project.deleteSync(recursive: true);
  });

  /// Writes a source image and a config into [project].
  void writeConfig({required bool flavors}) {
    final imagePath = '${project.path}/assets/icon.png';
    File(imagePath).createSync(recursive: true);
    final image = img.Image(width: 1024, height: 1024, numChannels: 4);
    img.fill(image, color: img.ColorRgba8(76, 175, 80, 255));
    File(imagePath).writeAsBytesSync(img.encodePng(image));

    final flavorBlock = flavors
        ? '''
flavors:
  dev:
    bundle_identifier: com.example.sample.dev
    icon:
      image: $imagePath
  prod:
    bundle_identifier: com.example.sample
    icon:
      image: $imagePath
'''
        : '';
    File('${project.path}/flutter_app_icons_generator.yml').writeAsStringSync(
      '''
icon:
  image: $imagePath
$flavorBlock
platforms:
  - android
  - ios
  - macos
  - web
  - linux
  - windows
''',
    );
  }

  /// Reads the bytes of every file under [project], keyed by relative path.
  Map<String, List<int>> snapshot() {
    final result = <String, List<int>>{};
    for (final entity in project.listSync(recursive: true)) {
      if (entity is! File) continue;
      final relative = entity.path.substring(project.path.length + 1);
      result[relative] = entity.readAsBytesSync();
    }
    return result;
  }

  Future<int> runPipeline() =>
      CliRunner(promptOverride: () => 'y').run(['-p', project.path]);

  /// Paths whose content differs, or that exist in only one snapshot.
  List<String> diff(Map<String, List<int>> a, Map<String, List<int>> b) {
    final paths = {...a.keys, ...b.keys};
    return [
      for (final path in paths)
        if (!_sameBytes(a[path], b[path])) path,
    ]..sort();
  }

  for (final flavors in [false, true]) {
    for (final gradle in GradleFlavor.values) {
      for (final pbxproj in FixtureLoader.pbxprojVariants) {
        final label =
            '${flavors ? "with" : "without"} flavors, '
            '${gradle.name}, $pbxproj pbxproj';
        test('second run leaves every file unchanged ($label)', () async {
          project = FixtureLoader.createProject(
            iosPbxproj: pbxproj,
            macosPbxproj: pbxproj,
            gradle: gradle,
          );
          writeConfig(flavors: flavors);

          expect(await runPipeline(), 0);
          final first = snapshot();
          expect(await runPipeline(), 0);
          final second = snapshot();

          expect(diff(first, second), isEmpty);
        });
      }
    }
  }
}

bool _sameBytes(List<int>? a, List<int>? b) {
  if (a == null || b == null) return a == b;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
