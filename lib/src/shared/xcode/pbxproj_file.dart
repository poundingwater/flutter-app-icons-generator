import 'dart:io';

import 'pbxproj_document.dart';
import 'pbxproj_object.dart';
import 'pbxproj_runner_reader.dart';
import 'pbxproj_section_parser.dart';

/// Read-only queries over a parsed `project.pbxproj`.
///
/// Every lookup follows object IDs (target -> `buildPhases` -> phase), so
/// results do not depend on the order of sections or objects in the file.
class PbxprojFile {
  /// Wraps an already parsed [document].
  PbxprojFile(this.document);

  /// Parses [source]. Throws `PbxprojParseException` on malformed input.
  factory PbxprojFile.parse(String source, {String path = '<memory>'}) =>
      PbxprojFile(const PbxprojSectionParser().parse(source, path: path));

  /// Reads and parses the file at [path].
  factory PbxprojFile.load(String path) =>
      PbxprojFile.parse(File(path).readAsStringSync(), path: path);

  /// `productType` of the main application target.
  static const appProductType = PbxprojRunnerReader.appProductType;

  /// The underlying parsed document.
  final PbxprojDocument document;

  /// Objects of class [isa] (e.g. `PBXNativeTarget`), in source order.
  Iterable<PbxObject> section(String isa) => document.byIsa(isa);

  /// The object with [id], or null.
  PbxObject? objectById(String id) => document.objects[id];

  /// The string value of [key] on [object], or null if absent or not a string.
  String? getField(PbxObject object, String key) => object.body.string(key);

  /// The first native target whose `productType` is [productType].
  ///
  /// With the default, this is the app target (Runner), never a unit-test
  /// bundle or an app extension, since those have other product types.
  PbxObject? findNativeTarget({String productType = appProductType}) {
    for (final target in section('PBXNativeTarget')) {
      if (getField(target, 'productType') == productType) return target;
    }
    return null;
  }

  /// The native target called [name], or null.
  PbxObject? findNativeTargetByName(String name) {
    for (final target in section('PBXNativeTarget')) {
      if (getField(target, 'name') == name) return target;
    }
    return null;
  }

  /// The `PBXResourcesBuildPhase` listed in [target]'s `buildPhases`.
  PbxObject? resourcesBuildPhase(PbxObject target) =>
      _buildPhase(target, 'PBXResourcesBuildPhase');

  /// The `PBXSourcesBuildPhase` listed in [target]'s `buildPhases`.
  PbxObject? sourcesBuildPhase(PbxObject target) =>
      _buildPhase(target, 'PBXSourcesBuildPhase');

  /// The `PBXFileReference` whose `path` is [path], or null.
  PbxObject? findFileReference({required String path}) {
    for (final ref in section('PBXFileReference')) {
      if (getField(ref, 'path') == path) return ref;
    }
    return null;
  }

  /// The `PBXBuildFile` that points at the file reference [fileRefId].
  PbxObject? findBuildFile({required String fileRefId}) {
    for (final file in section('PBXBuildFile')) {
      if (getField(file, 'fileRef') == fileRefId) return file;
    }
    return null;
  }

  /// The Resources phase of the app target, with offsets for text patching.
  ///
  /// Same result as `PbxprojRunnerReader.findRunnerResourcesPhase`, but built
  /// from the strict parser.
  PbxResourcesPhase? runnerResourcesPhase() {
    final target = findNativeTarget();
    final phase = target == null ? null : resourcesBuildPhase(target);
    final files = phase?.fields['files'];
    if (phase == null || files is! PbxArray) return null;
    return PbxResourcesPhase(
      id: phase.id,
      start: phase.body.start,
      end: phase.body.end,
      filesOpenEnd: files.start + 1,
      filesCloseStart: files.end - 1,
    );
  }

  PbxObject? _buildPhase(PbxObject target, String isa) {
    final phases = target.fields['buildPhases'];
    if (phases is! PbxArray) return null;
    for (final item in phases.items) {
      final phase = item is PbxString ? objectById(item.value) : null;
      if (phase != null && phase.isa == isa) return phase;
    }
    return null;
  }
}
