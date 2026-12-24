import 'dart:io';

import 'package:flutter_app_icons_generator/src/platforms/macos/macos_flavor_ids.dart';
import 'package:flutter_app_icons_generator/src/platforms/macos/macos_pbxproj_config_cloner.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_file.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_object.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_value_writer.dart';

/// Patches `macos/Runner.xcodeproj/project.pbxproj` to add flavor-specific
/// build configurations by cloning the user's existing ones.
///
/// This is the same clone-based approach as iOS — it copies whatever settings
/// the user already has (deployment target, signing, entitlements, etc.)
/// rather than hardcoding build settings that will drift over time.
class MacosPbxprojPatcher {
  /// Adds flavor build configurations to the macOS Xcode project.
  ///
  /// For each flavor, clones existing Debug/Release/Profile configurations
  /// for both the PBXProject and PBXNativeTarget, renames them to
  /// `Debug-<flavor>`, etc., and registers them in the configuration lists.
  /// Flavors that already have configurations only get their xcconfig
  /// references renamed to the `<Mode>-<flavor>.xcconfig` scheme.
  ///
  /// [bundleIds] maps flavor names to bundle identifiers. They are used to
  /// re-prefix the bundle IDs of embedded targets such as app extensions.
  void patch(
    String projectRoot,
    Set<String> flavors, {
    Map<String, String> bundleIds = const {},
  }) {
    final path = '$projectRoot/macos/Runner.xcodeproj/project.pbxproj';
    if (!File(path).existsSync()) return;

    final pbx = PbxprojFile.load(path);
    final runnerBundleId = _appInfoBundleId(projectRoot);
    for (final flavor in flavors) {
      final ids = MacosFlavorIds(flavor);
      final cloner = MacosPbxprojConfigCloner(pbx);
      if (_hasFlavor(pbx, flavor)) {
        _updateExistingXcconfigReferences(pbx, flavor);
      } else {
        _addXcconfigFileRefs(pbx, flavor, ids);
        cloner.clone(flavor, ids);
      }
      cloner.cloneEmbedded(
        flavor,
        ids,
        bundleId: bundleIds[flavor],
        runnerBundleId: runnerBundleId,
      );
    }
    pbx.save();
  }

  /// The base bundle ID from `Runner/Configs/AppInfo.xcconfig`, if present.
  String? _appInfoBundleId(String projectRoot) {
    final file = File('$projectRoot/macos/Runner/Configs/AppInfo.xcconfig');
    if (!file.existsSync()) return null;
    for (final line in file.readAsLinesSync()) {
      final parts = line.split('=');
      if (parts.length == 2 && parts[0].trim() == 'PRODUCT_BUNDLE_IDENTIFIER') {
        return parts[1].trim();
      }
    }
    return null;
  }

  bool _hasFlavor(PbxprojFile pbx, String flavor) => pbx
      .section('XCBuildConfiguration')
      .any((c) => pbx.getField(c, 'name') == 'Debug-$flavor');

  Map<String, Object> _xcconfigFields(String mode, String flavor) => {
    'lastKnownFileType': 'text.xcconfig',
    'name': '$mode-$flavor.xcconfig',
    'path': 'Flutter/$mode-$flavor.xcconfig',
    'sourceTree': 'SOURCE_ROOT',
  };

  void _addXcconfigFileRefs(
    PbxprojFile pbx,
    String flavor,
    MacosFlavorIds ids,
  ) {
    for (final mode in macosFlavorModes) {
      final ref = pbx.addObject(
        isa: 'PBXFileReference',
        id: ids.xcconfigRef(mode),
        comment: '$mode-$flavor.xcconfig',
        fields: _xcconfigFields(mode, flavor),
      );
      _addToFlutterGroup(pbx, ref);
    }
  }

  /// Lists [ref] in the group that maps to the `macos/Flutter` directory.
  void _addToFlutterGroup(PbxprojFile pbx, PbxObject ref) {
    for (final group in pbx.section('PBXGroup')) {
      if (pbx.getField(group, 'path') != 'Flutter') continue;
      pbx.addToArrayField(group, 'children', ref.id, comment: ref.comment);
      return;
    }
  }

  /// Renames xcconfig references of flavors that already have configurations
  /// to the `[Mode]-[Flavor].xcconfig` naming scheme.
  void _updateExistingXcconfigReferences(PbxprojFile pbx, String flavor) {
    for (final mode in macosFlavorModes) {
      final name = '$mode-$flavor';
      final configs = pbx
          .section('XCBuildConfiguration')
          .where((c) => pbx.getField(c, 'name') == name)
          .map((c) => c.id)
          .toList();
      final refId = configs
          .map((id) => pbx.getField(pbx.objectById(id)!, _baseRef))
          .nonNulls
          .firstOrNull;
      if (refId == null) continue;

      for (final id in configs) {
        final config = pbx.objectById(id)!;
        if (pbx.getField(config, _baseRef) != refId) continue;
        pbx.setField(config, _baseRef, PbxRef(refId, '$name.xcconfig'));
      }
      final fileRef = pbx.objectById(refId);
      if (fileRef == null || fileRef.isa != 'PBXFileReference') continue;
      for (final field in _xcconfigFields(mode, flavor).entries) {
        pbx.setField(pbx.objectById(refId)!, field.key, field.value);
      }
    }
  }

  static const _baseRef = 'baseConfigurationReference';
}
