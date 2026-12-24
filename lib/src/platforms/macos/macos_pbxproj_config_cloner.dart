import 'package:flutter_app_icons_generator/src/platforms/macos/macos_flavor_ids.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_file.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_object.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_value_writer.dart';

/// Clones the Debug/Release/Profile `XCBuildConfiguration`s of the project
/// and of the Runner target for one flavor, and registers the clones in
/// their `XCConfigurationList`s.
class MacosPbxprojConfigCloner {
  /// Creates a cloner that edits [pbx].
  MacosPbxprojConfigCloner(this.pbx);

  /// The project being edited.
  final PbxprojFile pbx;

  /// Settings the flavor xcconfig must control. A value in the pbxproj
  /// overrides the xcconfig, so the clones must not carry them.
  static const _xcconfigControlled = {
    'ASSETCATALOG_COMPILER_APPICON_NAME',
    'PRODUCT_BUNDLE_IDENTIFIER',
  };

  /// Clones the project and Runner target configurations for [flavor].
  void clone(String flavor, MacosFlavorIds ids) {
    final project = pbx.section('PBXProject').firstOrNull;
    final target = pbx.findNativeTarget();
    if (project != null) {
      _cloneList(project, flavor, ids, (mode) => ids.project(mode));
    }
    if (target != null) {
      _cloneList(target, flavor, ids, (mode) => ids.target(mode));
    }
  }

  void _cloneList(
    PbxObject owner,
    String flavor,
    MacosFlavorIds ids,
    String Function(String mode) newId,
  ) {
    final list = _configList(owner);
    if (list == null) return;
    final listId = list.id;
    final sources = {
      for (final c in _configs(list)) ?pbx.getField(c, 'name'): c,
    };
    for (final mode in macosFlavorModes) {
      final source = sources[mode];
      if (source == null) continue;
      final id = newId(mode);
      final name = '$mode-$flavor';
      pbx.addObject(
        isa: 'XCBuildConfiguration',
        id: id,
        comment: name,
        fields: _clonedFields(
          source,
          name,
          PbxRef(ids.xcconfigRef(mode), '$name.xcconfig'),
        ),
      );
    }
    // Same order as before the migration: Debug, Profile, Release.
    for (final mode in const ['Debug', 'Profile', 'Release']) {
      if (sources[mode] == null) continue;
      final fresh = pbx.objectById(listId)!;
      pbx.addToArrayField(
        fresh,
        'buildConfigurations',
        newId(mode),
        comment: '$mode-$flavor',
      );
    }
  }

  Map<String, Object> _clonedFields(
    PbxObject source,
    String name,
    PbxRef baseConfig,
  ) {
    final fields = <String, Object>{'baseConfigurationReference': baseConfig};
    for (final entry in source.fields.entries) {
      final key = entry.key;
      if (const {'isa', 'baseConfigurationReference', 'name'}.contains(key)) {
        continue;
      }
      final value = _plain(entry.value);
      if (key == 'buildSettings' && value is Map<String, Object>) {
        fields[key] = {
          for (final s in value.entries)
            if (!_xcconfigControlled.contains(s.key)) s.key: s.value,
        };
      } else {
        fields[key] = value;
      }
    }
    fields['name'] = name;
    return fields;
  }

  PbxObject? _configList(PbxObject owner) {
    final id = pbx.getField(owner, 'buildConfigurationList');
    return id == null ? null : pbx.objectById(id);
  }

  List<PbxObject> _configs(PbxObject list) {
    final ids = list.fields['buildConfigurations'];
    if (ids is! PbxArray) return const [];
    return [
      for (final i in ids.items)
        if (i is PbxString) ?pbx.objectById(i.value),
    ];
  }

  Object _plain(PbxValue v) => switch (v) {
    PbxString() => v.value,
    PbxArray() => [for (final i in v.items) _plain(i)],
    PbxDict() => {for (final e in v.entries.entries) e.key: _plain(e.value)},
  };
}
