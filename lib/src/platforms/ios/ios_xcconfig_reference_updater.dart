import 'package:flutter_app_icons_generator/src/platforms/ios/ios_flavor_ids.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_file.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_value_writer.dart';

/// Rewrites existing flavor xcconfig references in `project.pbxproj`.
class IosXcconfigReferenceUpdater {
  /// Renames xcconfig references of flavors that already have configurations
  /// to the `[Mode]-[Flavor].xcconfig` naming scheme.
  void update(PbxprojFile pbx, String flavor) {
    for (final mode in iosFlavorModes) {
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
      for (final field in iosXcconfigFields(mode, flavor).entries) {
        pbx.setField(pbx.objectById(refId)!, field.key, field.value);
      }
    }
  }

  static const _baseRef = 'baseConfigurationReference';
}
