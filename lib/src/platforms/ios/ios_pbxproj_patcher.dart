import 'dart:io';

import 'package:flutter_app_icons_generator/src/platforms/ios/ios_flavor_ids.dart';
import 'package:flutter_app_icons_generator/src/platforms/ios/ios_pbxproj_config_cloner.dart';
import 'package:flutter_app_icons_generator/src/platforms/ios/ios_xcconfig_reference_updater.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_file.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_object.dart';

/// Patches `ios/Runner.xcodeproj/project.pbxproj` to add flavor-specific
/// build configurations by cloning the user's existing ones.
///
/// This is the same clone-based approach as iOS — it copies whatever settings
/// the user already has (deployment target, signing, entitlements, etc.)
/// rather than hardcoding build settings that will drift over time.
class IosPbxprojPatcher {
  final _referenceUpdater = IosXcconfigReferenceUpdater();

  /// Adds flavor build configurations to the iOS Xcode project.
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
    final path = '$projectRoot/ios/Runner.xcodeproj/project.pbxproj';
    if (!File(path).existsSync()) return;

    final pbx = PbxprojFile.load(path);
    for (final flavor in flavors) {
      final ids = IosFlavorIds(flavor);
      final cloner = IosPbxprojConfigCloner(pbx);
      if (_hasFlavor(pbx, flavor)) {
        _referenceUpdater.update(pbx, flavor);
      } else {
        _addXcconfigFileRefs(pbx, flavor, ids);
        cloner.clone(flavor, ids);
      }
      cloner.cloneEmbedded(flavor, ids, bundleId: bundleIds[flavor]);
    }
    pbx.save();
  }

  bool _hasFlavor(PbxprojFile pbx, String flavor) => pbx
      .section('XCBuildConfiguration')
      .any((c) => pbx.getField(c, 'name') == 'Debug-$flavor');

  void _addXcconfigFileRefs(PbxprojFile pbx, String flavor, IosFlavorIds ids) {
    for (final mode in iosFlavorModes) {
      final ref = pbx.addObject(
        isa: 'PBXFileReference',
        id: ids.xcconfigRef(mode),
        comment: '$mode-$flavor.xcconfig',
        fields: iosXcconfigFields(mode, flavor),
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
}
