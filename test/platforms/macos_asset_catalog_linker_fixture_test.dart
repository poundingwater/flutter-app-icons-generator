import 'dart:io';

import 'package:flutter_app_icons_generator/src/platforms/macos/macos_asset_catalog_linker.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_runner_reader.dart';
import 'package:test/test.dart';

const _comment = 'Assets.xcassets in Resources';

/// Removes the existing `Assets.xcassets in Resources` build file and its
/// phase entry so the linker has work to do.
String _unlinked(String content) =>
    content.split('\n').where((l) => !l.contains(_comment)).join('\n');

/// Reverses the order of the PBXResourcesBuildPhase objects in the file.
String _swapPhases(String content) {
  const begin = '/* Begin PBXResourcesBuildPhase section */\n';
  const end = '/* End PBXResourcesBuildPhase section */';
  final from = content.indexOf(begin) + begin.length;
  final to = content.indexOf(end);
  final blocks = RegExp(
    r'\t\t\w+ /\* Resources \*/ = \{.*?\n\t\t\};\n',
    dotAll: true,
  ).allMatches(content.substring(from, to)).map((m) => m.group(0)!).toList();
  return content.substring(0, from) +
      blocks.reversed.join() +
      content.substring(to);
}

void main() {
  late Directory tempDir;

  setUp(() => tempDir = Directory.systemTemp.createTempSync('linker_fx_'));
  tearDown(() => tempDir.deleteSync(recursive: true));

  for (final name in ['with_runner_tests', 'with_extension']) {
    for (final swap in [false, true]) {
      test('$name${swap ? ' (phases swapped)' : ''}: links only Runner', () {
        var content = _unlinked(
          File('test/fixtures/variants/macos/$name.pbxproj').readAsStringSync(),
        );
        if (swap) content = _swapPhases(content);
        final pbxproj = File(
          '${tempDir.path}/macos/Runner.xcodeproj/project.pbxproj',
        )..parent.createSync(recursive: true);
        pbxproj.writeAsStringSync(content);

        MacosAssetCatalogLinker().link(tempDir.path);

        final updated = pbxproj.readAsStringSync();
        final phase = PbxprojRunnerReader(updated).findRunnerResourcesPhase()!;
        final inPhase = updated.substring(phase.start, phase.end);
        expect(inPhase, contains(_comment));
        // One build file definition plus one reference, in the Runner phase.
        expect(_comment.allMatches(updated), hasLength(2));
        expect(_comment.allMatches(inPhase), hasLength(1));
      });
    }
  }

  test('reader returns null without an application target', () {
    expect(PbxprojRunnerReader('{ }').findRunnerResourcesPhase(), isNull);
  });
}
