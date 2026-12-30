import 'pbxproj_field_mutator.dart';
import 'pbxproj_file.dart';
import 'pbxproj_object.dart';
import 'pbxproj_section_parser.dart';
import 'pbxproj_serializer.dart';

/// Build configuration queries and `buildSettings` edits on [PbxprojFile].
extension PbxprojBuildSettings on PbxprojFile {
  /// The `XCBuildConfiguration`s of [target], in the order of its
  /// `buildConfigurationList`.
  ///
  /// Only the configurations that [target] itself lists are returned, so the
  /// settings of RunnerTests or extension targets are never included.
  List<PbxObject> buildConfigurations(PbxObject target) {
    final listId = getField(target, 'buildConfigurationList');
    final list = listId == null ? null : objectById(listId);
    final ids = list?.fields['buildConfigurations'];
    if (ids is! PbxArray) return const [];
    return [
      for (final item in ids.items)
        if (item is PbxString) ?objectById(item.value),
    ];
  }

  /// The string value of build setting [key] in [config], or null.
  String? getBuildSetting(PbxObject config, String key) {
    final settings = config.fields['buildSettings'];
    return settings is PbxDict ? settings.string(key) : null;
  }

  /// Sets build setting [key] to [value] in [config]'s `buildSettings`.
  ///
  /// Replaces the value in place or appends the entry. Returns false and
  /// changes nothing when [config] has no `buildSettings` dictionary.
  bool setBuildSetting(PbxObject config, String key, String value) {
    final fresh = objectById(config.id);
    final settings = fresh?.fields['buildSettings'];
    if (fresh == null || settings is! PbxDict) return false;
    // The dictionary's offsets are absolute, so it can be edited like an
    // object body.
    final dict = PbxObject(
      id: fresh.id,
      comment: fresh.comment,
      isa: fresh.isa,
      body: settings,
      start: settings.start,
      end: settings.end,
    );
    final text = const PbxprojSerializer().serialize(document);
    final edited = const PbxprojFieldMutator().setField(text, dict, key, value);
    if (edited != text) {
      document = const PbxprojSectionParser().parse(
        edited,
        path: document.path,
      );
    }
    return true;
  }
}
