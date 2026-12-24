import 'dart:io';

import 'package:xml/xml.dart';

import '../../shared/xcode/pbxproj_file.dart';

/// Detects and removes legacy `.icns`-based icon setups from macOS projects.
///
/// Older Flutter projects (and manual Xcode setups) reference a standalone
/// `.icns` file directly in:
/// 1. The file system (e.g., `macos/Runner/Assets.xcassets/AppIcon.icns`)
/// 2. The `project.pbxproj` (PBXFileReference + PBXBuildFile entries)
/// 3. The `Info.plist` (`CFBundleIconFile` → migrated to `CFBundleIconName`)
///
/// When migrating to the modern asset catalog approach (`.appiconset` with
/// individual PNGs + Contents.json), these legacy references must be removed
/// or Xcode may continue using the old `.icns` instead of the asset catalog.
///
/// This cleaner is idempotent — it does nothing if no legacy artifacts exist.
class MacosLegacyIconCleaner {
  /// Removes all legacy `.icns` icon artifacts from the macOS project.
  ///
  /// Operations performed:
  /// 1. Deletes any `.icns` files found under `macos/Runner/`
  /// 2. Removes PBXFileReference and PBXBuildFile entries for `.icns` from
  ///    the pbxproj
  /// 3. Removes `.icns` entries from PBXResourcesBuildPhase file lists
  /// 4. Migrates `CFBundleIconFile` to `CFBundleIconName` in Info.plist
  void clean(String projectRoot) {
    _deleteIcnsFiles(projectRoot);
    _cleanPbxproj(projectRoot);
    _migratePlistIconKey(projectRoot);
  }

  /// Recursively finds and deletes all `.icns` files under `macos/`.
  void _deleteIcnsFiles(String projectRoot) {
    final macosDir = Directory('$projectRoot/macos');
    if (!macosDir.existsSync()) return;

    final icnsFiles = macosDir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.icns'));

    for (final file in icnsFiles) {
      file.deleteSync();
    }
  }

  /// Removes `.icns` references from `project.pbxproj`.
  ///
  /// Finds every PBXFileReference whose path ends in `.icns`, then removes
  /// the PBXBuildFile objects pointing at it and the reference itself.
  /// `removeObject` also drops the IDs from every `files` and `children`
  /// array (Resources phase, groups).
  void _cleanPbxproj(String projectRoot) {
    final path = '$projectRoot/macos/Runner.xcodeproj/project.pbxproj';
    if (!File(path).existsSync()) return;
    final pbx = PbxprojFile.load(path);
    final refIds = [
      for (final ref in pbx.section('PBXFileReference'))
        if ((pbx.getField(ref, 'path') ?? '').endsWith('.icns')) ref.id,
    ];
    if (refIds.isEmpty) return;
    final buildFileIds = [
      for (final file in pbx.section('PBXBuildFile'))
        if (refIds.contains(pbx.getField(file, 'fileRef'))) file.id,
    ];
    // Objects go stale after each mutation, so look them up by ID again.
    for (final id in [...buildFileIds, ...refIds]) {
      pbx.removeObject(pbx.objectById(id)!);
    }
    pbx.save();
  }

  /// Ensures `CFBundleIconFile` is removed and `CFBundleIconName` is present.
  ///
  /// Uses XML DOM parsing for structural safety — no regex on plist content.
  /// Two independent operations:
  /// - Remove: deletes the `CFBundleIconFile` key+value nodes if found.
  /// - Add: inserts `CFBundleIconName` with value `AppIcon` if absent.
  void _migratePlistIconKey(String projectRoot) {
    final plistPath = '$projectRoot/macos/Runner/Info.plist';
    final file = File(plistPath);
    if (!file.existsSync()) return;

    final document = XmlDocument.parse(file.readAsStringSync());
    final rootDict = document.rootElement.findElements('dict').firstOrNull;
    if (rootDict == null) return;

    var modified = false;

    modified = _removeKeyValue(rootDict, 'CFBundleIconFile') || modified;
    modified =
        _addKeyValue(rootDict, 'CFBundleIconName', 'AppIcon') || modified;

    if (modified) {
      file.writeAsStringSync(document.toXmlString(pretty: true, indent: '\t'));
    }
  }

  /// Removes a `<key>` and its immediately following `<string>` sibling.
  /// Returns `true` if a removal was performed.
  bool _removeKeyValue(XmlElement dict, String keyName) {
    final children = dict.children;
    for (var i = 0; i < children.length; i++) {
      final node = children[i];
      if (node is XmlElement &&
          node.localName == 'key' &&
          node.innerText == keyName) {
        // Find the next element sibling (the value).
        final valueNode = _nextElementSibling(children, i);
        if (valueNode != null) valueNode.remove();
        node.remove();
        return true;
      }
    }
    return false;
  }

  /// Adds a `<key>` + `<string>` pair to the dict if not already present.
  /// Returns `true` if an addition was performed.
  bool _addKeyValue(XmlElement dict, String keyName, String value) {
    // Check if key already exists.
    for (final child in dict.childElements) {
      if (child.localName == 'key' && child.innerText == keyName) {
        return false;
      }
    }

    dict.children.add(
      XmlElement(const XmlName.parts('key'), [], [XmlText(keyName)]),
    );
    dict.children.add(
      XmlElement(const XmlName.parts('string'), [], [XmlText(value)]),
    );
    return true;
  }

  /// Returns the next XmlElement sibling after index [i] in [children].
  XmlElement? _nextElementSibling(List<XmlNode> children, int i) {
    for (var j = i + 1; j < children.length; j++) {
      if (children[j] is XmlElement) return children[j] as XmlElement;
    }
    return null;
  }
}
