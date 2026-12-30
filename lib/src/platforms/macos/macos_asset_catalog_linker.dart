import 'dart:io';

import '../../shared/xcode/pbxproj_file.dart';
import '../../shared/xcode/pbxproj_value_writer.dart';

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
  static const _name = 'Assets.xcassets';

  static const _comment = 'Assets.xcassets in Resources';

  /// Ensures `Assets.xcassets` has a PBXBuildFile entry in the Resources
  /// build phase of `project.pbxproj`.
  ///
  /// The phase is resolved structurally (target -> buildPhases -> phase), so
  /// RunnerTests and extension phases are never touched.
  void link(String projectRoot) {
    final path = '$projectRoot/macos/Runner.xcodeproj/project.pbxproj';
    if (!File(path).existsSync()) return;
    final pbx = PbxprojFile.load(path);
    // The path may be group-relative, e.g. `Runner/Assets.xcassets`.
    final ref = pbx
        .section('PBXFileReference')
        .where((r) => (pbx.getField(r, 'path') ?? '').split('/').last == _name)
        .firstOrNull;
    if (ref == null) return;
    // Already linked: nothing to do.
    if (pbx.findBuildFile(fileRefId: ref.id) != null) return;
    final target = pbx.findNativeTarget();
    final phase = target == null ? null : pbx.resourcesBuildPhase(target);
    if (phase == null) return;
    final buildFile = pbx.addObject(
      isa: 'PBXBuildFile',
      fields: {'fileRef': PbxRef(ref.id, _name)},
      comment: _comment,
    );
    pbx.addToArrayField(phase, 'files', buildFile.id, comment: _comment);
    pbx.save();
  }
}
