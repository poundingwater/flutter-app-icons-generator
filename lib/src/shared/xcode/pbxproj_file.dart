import 'dart:io';

import 'pbxproj_atomic_writer.dart';
import 'pbxproj_document.dart';
import 'pbxproj_field_mutator.dart';
import 'pbxproj_id_generator.dart';
import 'pbxproj_object.dart';
import 'pbxproj_object_mutator.dart';
import 'pbxproj_runner_reader.dart';
import 'pbxproj_saver.dart';
import 'pbxproj_section_parser.dart';
import 'pbxproj_serializer.dart';

/// Queries and mutations over a parsed `project.pbxproj`.
///
/// Mutations edit the source text at parsed offsets and re-parse, so
/// untouched text stays byte-identical. A mutation replaces [document], so
/// [PbxObject]s read earlier are stale: look them up again by ID.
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
  PbxprojDocument document;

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

  /// Adds an object of class [isa] and returns it. [fields] excludes `isa`.
  ///
  /// With an explicit [id] that already exists, nothing changes and the
  /// existing object is returned. Without one, a unique ID is generated.
  PbxObject addObject({
    required String isa,
    required Map<String, Object> fields,
    String? id,
    String? comment,
  }) {
    final newId =
        id ??
        (_ids ??= PbxprojIdGenerator()).generate(
          (c) => document.objects.containsKey(c) || _text.contains(c),
        );
    _apply(
      _objects.add(
        _text,
        document,
        id: newId,
        isa: isa,
        fields: fields,
        comment: comment,
      ),
    );
    return objectById(newId)!;
  }

  /// Removes [object] and its ID from every array that lists it.
  void removeObject(PbxObject object) =>
      _apply(_objects.remove(_text, document, object.id));

  /// Sets [key] on [object]. [value] is a String, [PbxRef], List or Map.
  void setField(PbxObject object, String key, Object value) =>
      _apply(_fields.setField(_text, _fresh(object), key, value));

  /// Appends [value] (an object ID) to the array [key] unless present.
  void addToArrayField(
    PbxObject object,
    String key,
    String value, {
    String? comment,
  }) => _apply(
    _fields.addToArray(_text, _fresh(object), key, value, comment: comment),
  );

  /// Removes every [value] from the array [key].
  void removeFromArrayField(PbxObject object, String key, String value) =>
      _apply(_fields.removeFromArray(_text, _fresh(object), key, value));

  /// Writes the file to [path] (default: the path it was loaded from).
  ///
  /// Checks the serialized text first (see `PbxprojSaver`). On failure the
  /// original file is untouched and [PbxprojWriteException] is thrown.
  void save({
    String? path,
    PbxprojWriter writer = const AtomicPbxprojWriter(),
  }) => PbxprojSaver(writer).save(path ?? document.path, _text, document);

  static const _objects = PbxprojObjectMutator();
  static const _fields = PbxprojFieldMutator();
  PbxprojIdGenerator? _ids;

  String get _text => const PbxprojSerializer().serialize(document);

  PbxObject _fresh(PbxObject o) =>
      objectById(o.id) ?? (throw ArgumentError('Unknown object ${o.id}'));

  void _apply(String text) {
    if (text == _text) return;
    document = const PbxprojSectionParser().parse(text, path: document.path);
  }
}
