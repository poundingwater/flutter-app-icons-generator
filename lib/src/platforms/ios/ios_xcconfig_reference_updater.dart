/// Rewrites existing flavor xcconfig references in `project.pbxproj`.
class IosXcconfigReferenceUpdater {
  /// Updates existing flavor configuration file references in `project.pbxproj`
  /// to use the new `[Mode]-[Flavor].xcconfig` naming scheme.
  String update(String content, String flavorName) {
    final modes = ['Debug', 'Release', 'Profile'];

    for (final mode in modes) {
      final configPattern = RegExp(
        [
          r'\w+\s*/\*\s*',
          mode,
          '-',
          flavorName,
          r'\s*\*/\s*=\s*\{[^}]*?baseConfigurationReference\s*=\s*(\w+)\s*/\*([^*]*)\*/\s*;',
        ].join(),
        dotAll: true,
      );

      final matches = configPattern.allMatches(content);
      if (matches.isEmpty) continue;

      final refId = matches.first.group(1)!;

      // Update baseConfigurationReference comments to the new name format
      content = content.replaceAllMapped(
        RegExp(
          r'baseConfigurationReference\s*=\s*' +
              refId +
              r'\s*/\*([^*]*)\*/\s*;',
        ),
        (match) =>
            'baseConfigurationReference = $refId /* $mode-$flavorName.xcconfig */;',
      );

      // Find and update the PBXFileReference line to point to the new filename and path
      final fileRefPattern = RegExp(
        refId + r'\s*/\*[^*]*\*/\s*=\s*\{isa\s*=\s*PBXFileReference;[^}]+?\};',
      );

      if (fileRefPattern.hasMatch(content)) {
        content = content.replaceFirst(
          fileRefPattern,
          '$refId /* $mode-$flavorName.xcconfig */ = {isa = PBXFileReference; lastKnownFileType = text.xcconfig; name = "$mode-$flavorName.xcconfig"; path = "Flutter/$mode-$flavorName.xcconfig"; sourceTree = SOURCE_ROOT; };',
        );
      }
    }

    return content;
  }
}
