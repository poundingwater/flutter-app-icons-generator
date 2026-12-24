import 'dart:io';

import '../../shared/xcode/pbxproj_runner_reader.dart';

/// Ensures `Assets.xcassets` is included in the Xcode Resources build phase.
///
/// When migrating from a standalone `.icns` file to an asset catalog, the
/// `.icns` entry is removed from the Resources build phase but
/// `Assets.xcassets` may never have been added. Without a `PBXBuildFile`
/// entry linking it to the Resources phase, Xcode never compiles the asset
/// catalog into the app bundle — resulting in a blank icon.
///
/// This linker is idempotent — it skips if `Assets.xcassets` is already
/// present in the build phase.
class MacosAssetCatalogLinker {
  /// Comment marker used for the build file entry.
  static const _comment = 'Assets.xcassets in Resources';

  /// Ensures `Assets.xcassets` has a PBXBuildFile entry in the Resources
  /// build phase of `project.pbxproj`.
  void link(String projectRoot) {
    final pbxprojPath = '$projectRoot/macos/Runner.xcodeproj/project.pbxproj';
    final file = File(pbxprojPath);
    if (!file.existsSync()) return;

    var content = file.readAsStringSync();

    // Already linked — nothing to do.
    if (content.contains(_comment)) return;

    final fileRefId = _findAssetCatalogFileRef(content);
    if (fileRefId == null) return;

    final buildFileId = _generateId(content);

    content = _addBuildFileEntry(content, buildFileId, fileRefId);
    content = _addToResourcesBuildPhase(content, buildFileId);

    file.writeAsStringSync(content);
  }

  /// Finds the PBXFileReference ID for `Assets.xcassets`.
  String? _findAssetCatalogFileRef(String content) {
    final pattern = RegExp(
      r'(\w+)\s*/\*\s*Assets\.xcassets\s*\*/\s*=\s*\{isa\s*=\s*PBXFileReference',
    );
    final match = pattern.firstMatch(content);
    return match?.group(1);
  }

  /// Generates a unique 24-character hex ID not already present in content.
  String _generateId(String content) {
    // Use a deterministic seed based on the marker comment, then increment
    // until we find an unused ID.
    var hash = _comment.hashCode.abs();
    while (true) {
      final id = hash.toRadixString(16).toUpperCase().padLeft(24, '0');
      final candidate = id.substring(id.length - 24);
      if (!content.contains(candidate)) return candidate;
      hash++;
    }
  }

  /// Adds a PBXBuildFile entry for Assets.xcassets.
  String _addBuildFileEntry(
    String content,
    String buildFileId,
    String fileRefId,
  ) {
    final entry =
        '\t\t$buildFileId /* $_comment */ = '
        '{isa = PBXBuildFile; fileRef = $fileRefId '
        '/* Assets.xcassets */; };';

    return content.replaceFirst(
      '/* End PBXBuildFile section */',
      '$entry\n/* End PBXBuildFile section */',
    );
  }

  /// Adds the build file ID to the Runner (app) target's Resources phase.
  ///
  /// The phase is resolved structurally (target -> buildPhases -> phase), so
  /// RunnerTests and extension phases are never touched.
  String _addToResourcesBuildPhase(String content, String buildFileId) {
    final phase = PbxprojRunnerReader(content).findRunnerResourcesPhase();
    if (phase == null) return content;

    final insertion = '\t\t\t\t$buildFileId /* $_comment */,\n';
    // Insert on the line after `files = (`, or before `)` on one-line lists.
    final nl = content.indexOf('\n', phase.filesOpenEnd);
    final at = nl != -1 && nl < phase.filesCloseStart
        ? nl + 1
        : phase.filesCloseStart;
    return content.substring(0, at) + insertion + content.substring(at);
  }
}
