import 'package:flutter_app_icons_generator/src/platforms/ios/ios_flavor_ids.dart';

/// Clones existing XCBuildConfiguration entries for a flavor.
class IosPbxprojConfigCloner {
  /// Clones the Debug/Release/Profile configs of the `Runner` [listType]
  /// (`PBXProject` or `PBXNativeTarget`) and appends them to the
  /// XCBuildConfiguration section.
  String cloneList(
    String content,
    String flavorName,
    IosFlavorIds ids, {
    required String listType,
  }) {
    final isProject = listType == 'PBXProject';
    final listMatch = RegExp(
      r'\/\* Build configuration list for ' +
          listType +
          r' "Runner" \*\/ = \{[^}]*?buildConfigurations = \(\s*([^)]+)\)',
      dotAll: true,
    ).firstMatch(content);
    if (listMatch == null) return content;
    final configIds = extractConfigIds(listMatch.group(1)!);
    final newIds = {
      'Debug': isProject ? ids.projectDebug : ids.targetDebug,
      'Release': isProject ? ids.projectRelease : ids.targetRelease,
      'Profile': isProject ? ids.projectProfile : ids.targetProfile,
    };
    final refs = {
      'Debug': ids.debugXcconfigRef,
      'Release': ids.releaseXcconfigRef,
      'Profile': ids.profileXcconfigRef,
    };
    final newConfigs = StringBuffer();
    for (final mode in const ['Debug', 'Release', 'Profile']) {
      final sourceId = configIds[mode];
      if (sourceId == null) continue;
      final cloned = cloneConfig(
        content,
        sourceId,
        '$mode-$flavorName',
        newIds[mode]!,
        baseConfigRef: refs[mode]!,
        xcconfigName: '$mode-$flavorName.xcconfig',
      );
      if (cloned != null) newConfigs.writeln(cloned);
    }
    if (newConfigs.isEmpty) return content;
    return content.replaceFirst(
      '/* End XCBuildConfiguration section */',
      '$newConfigs/* End XCBuildConfiguration section */',
    );
  }

  /// Clones a single XCBuildConfiguration entry, replacing its ID, name,
  /// and setting the baseConfigurationReference.
  String? cloneConfig(
    String content,
    String sourceId,
    String newName,
    String newId, {
    required String baseConfigRef,
    required String xcconfigName,
  }) {
    // Extract the full configuration block for the source ID.
    // Pattern: <id> /* Name */ = {\n ... \n\t\t};
    final blockPattern = RegExp(
      '\\s*$sourceId /\\*[^*]*\\*/ = \\{(.*?)\\n\\t\\t\\};',
      dotAll: true,
    );
    final match = blockPattern.firstMatch(content);
    if (match == null) return null;

    var block = match.group(0)!;

    // Replace the ID.
    block = block.replaceFirst(sourceId, newId);

    // Replace the comment after the ID.
    block = block.replaceFirst(RegExp(r'/\*[^*]*\*/'), '/* $newName */');

    // Replace or add baseConfigurationReference.
    if (block.contains('baseConfigurationReference')) {
      block = block.replaceFirst(
        RegExp(r'baseConfigurationReference = [^;]+;'),
        'baseConfigurationReference = $baseConfigRef /* $xcconfigName */;',
      );
    } else {
      // Insert after "isa = XCBuildConfiguration;"
      block = block.replaceFirst(
        'isa = XCBuildConfiguration;',
        'isa = XCBuildConfiguration;\n'
            '\t\t\tbaseConfigurationReference = $baseConfigRef /* $xcconfigName */;',
      );
    }

    // Remove settings that should be controlled by the xcconfig.
    // Build settings in pbxproj override xcconfig values, so these must
    // be removed for the flavor xcconfig to take effect.
    block = block.replaceAll(
      RegExp(r'\n\s*ASSETCATALOG_COMPILER_APPICON_NAME = [^;]+;'),
      '',
    );
    block = block.replaceAll(
      RegExp(r'\n\s*PRODUCT_BUNDLE_IDENTIFIER = [^;]+;'),
      '',
    );

    // Replace the configuration name — the standalone `name = ...;` field.
    // This is distinct from PRODUCT_NAME, MARKETING_VERSION etc. because
    // it appears as just `name` (no prefix) at the end of the block.
    // We search from the end of the block to avoid matching buildSettings fields.
    final nameQuotedPattern = RegExp(r'\n(\t+)name = "[^"]*";\n');
    final nameUnquotedPattern = RegExp(r'\n(\t+)name = \w+;\n');

    // Find the LAST occurrence (which is the config name, not a buildSetting).
    final quotedMatches = nameQuotedPattern.allMatches(block).toList();
    final unquotedMatches = nameUnquotedPattern.allMatches(block).toList();

    if (quotedMatches.isNotEmpty) {
      final lastMatch = quotedMatches.last;
      final indent = lastMatch.group(1)!;
      block =
          '${block.substring(0, lastMatch.start)}\n${indent}name = "$newName";\n${block.substring(lastMatch.end)}';
    } else if (unquotedMatches.isNotEmpty) {
      final lastMatch = unquotedMatches.last;
      final indent = lastMatch.group(1)!;
      block =
          '${block.substring(0, lastMatch.start)}\n${indent}name = "$newName";\n${block.substring(lastMatch.end)}';
    }

    return block;
  }

  /// Extracts config name → ID mapping from a configuration list body.
  ///
  /// Input looks like:
  /// ```
  /// 97C147031CF9000F007C117D /* Debug */,
  /// 97C147041CF9000F007C117D /* Release */,
  /// ```
  Map<String, String> extractConfigIds(String listBody) {
    final result = <String, String>{};
    final pattern = RegExp(r'(\w+)\s*/\*\s*(\w+)\s*\*/');

    for (final match in pattern.allMatches(listBody)) {
      final id = match.group(1)!;
      final name = match.group(2)!;
      // Only capture base configs (Debug, Release, Profile), not flavor ones.
      if (name == 'Debug' || name == 'Release' || name == 'Profile') {
        result[name] = id;
      }
    }

    return result;
  }
}
