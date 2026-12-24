import 'dart:io';

import 'package:flutter_app_icons_generator/src/platforms/ios/ios_flavor_ids.dart';
import 'package:flutter_app_icons_generator/src/platforms/ios/ios_pbxproj_config_cloner.dart';
import 'package:flutter_app_icons_generator/src/platforms/ios/ios_xcconfig_reference_updater.dart';

/// Patches `project.pbxproj` to add flavor-specific build configurations
/// by cloning the user's existing Debug/Release/Profile configurations.
///
/// This approach is stable across Xcode versions because it copies whatever
/// settings the user already has rather than hardcoding build settings.
/// Each cloned configuration gets a `baseConfigurationReference` pointing
/// to the flavor's xcconfig file.
class IosPbxprojPatcher {
  final _cloner = IosPbxprojConfigCloner();
  final _referenceUpdater = IosXcconfigReferenceUpdater();

  /// Adds flavor build configurations to the project.
  ///
  /// For each flavor, clones existing Debug/Release/Profile configurations
  /// for both the PBXProject and PBXNativeTarget, renames them to
  /// `Debug-<flavor>`, etc., and registers them in the configuration lists.
  ///
  /// Skips flavors that already have configurations present.
  void patch(String projectRoot, Set<String> flavors) {
    final pbxprojPath = '$projectRoot/ios/Runner.xcodeproj/project.pbxproj';
    final file = File(pbxprojPath);

    if (!file.existsSync()) return;

    var content = file.readAsStringSync();

    for (final flavorName in flavors) {
      if (content.contains('name = "Debug-$flavorName"')) {
        content = _referenceUpdater.update(content, flavorName);
        continue;
      }
      content = _addFlavorConfigurations(content, flavorName);
    }

    file.writeAsStringSync(content);
  }

  /// Core logic: clone existing configs, rename, inject xcconfig refs.
  String _addFlavorConfigurations(String content, String flavorName) {
    // Generate deterministic IDs for this flavor.
    final ids = IosFlavorIds(flavorName);

    // 1. Add PBXFileReference entries for xcconfig files.
    content = _addXcconfigFileRefs(content, flavorName, ids);

    // 2. Clone project-level build configurations.
    content = _cloner.cloneList(
      content,
      flavorName,
      ids,
      listType: 'PBXProject',
    );

    // 3. Clone target-level build configurations.
    content = _cloner.cloneList(
      content,
      flavorName,
      ids,
      listType: 'PBXNativeTarget',
    );

    // 4. Register in configuration lists.
    content = _addToConfigLists(content, flavorName, ids);

    return content;
  }

  /// Adds PBXFileReference entries for the flavor xcconfig files.
  String _addXcconfigFileRefs(
    String content,
    String flavorName,
    IosFlavorIds ids,
  ) {
    final entries = [
      '\t\t${ids.debugXcconfigRef} /* Debug-$flavorName.xcconfig */ = '
          '{isa = PBXFileReference; lastKnownFileType = text.xcconfig; '
          'name = "Debug-$flavorName.xcconfig"; '
          'path = "Flutter/Debug-$flavorName.xcconfig"; '
          'sourceTree = SOURCE_ROOT; };',
      '\t\t${ids.releaseXcconfigRef} /* Release-$flavorName.xcconfig */ = '
          '{isa = PBXFileReference; lastKnownFileType = text.xcconfig; '
          'name = "Release-$flavorName.xcconfig"; '
          'path = "Flutter/Release-$flavorName.xcconfig"; '
          'sourceTree = SOURCE_ROOT; };',
      '\t\t${ids.profileXcconfigRef} /* Profile-$flavorName.xcconfig */ = '
          '{isa = PBXFileReference; lastKnownFileType = text.xcconfig; '
          'name = "Profile-$flavorName.xcconfig"; '
          'path = "Flutter/Profile-$flavorName.xcconfig"; '
          'sourceTree = SOURCE_ROOT; };',
    ];

    return content.replaceFirst(
      '/* Begin PBXFileReference section */',
      '/* Begin PBXFileReference section */\n${entries.join('\n')}',
    );
  }

  /// Adds the new flavor config IDs to both configuration lists.
  String _addToConfigLists(
    String content,
    String flavorName,
    IosFlavorIds ids,
  ) {
    // Project configuration list.
    content = _appendToConfigList(content, 'PBXProject', [
      '${ids.projectDebug} /* Debug-$flavorName */',
      '${ids.projectProfile} /* Profile-$flavorName */',
      '${ids.projectRelease} /* Release-$flavorName */',
    ]);

    // Target configuration list.
    content = _appendToConfigList(content, 'PBXNativeTarget', [
      '${ids.targetDebug} /* Debug-$flavorName */',
      '${ids.targetProfile} /* Profile-$flavorName */',
      '${ids.targetRelease} /* Release-$flavorName */',
    ]);

    return content;
  }

  /// Appends entries to a specific XCConfigurationList.
  String _appendToConfigList(
    String content,
    String listType,
    List<String> entries,
  ) {
    final pattern = RegExp(
      '(\\/\\* Build configuration list for $listType "Runner" \\*\\/ = \\{[^}]*?buildConfigurations = \\([^)]*?)((\\s*)\\);)',
      dotAll: true,
    );

    final match = pattern.firstMatch(content);
    if (match == null) return content;

    final indent = match.group(3) ?? '\n\t\t\t\t';
    final newEntries = entries.map((e) => '$indent$e,').join('');

    return content.replaceFirst(
      pattern,
      '${match.group(1)}$newEntries${match.group(2)}',
    );
  }
}
