/// Read-only helpers for asserting on `project.pbxproj` text in tests.
class PbxprojInspector {
  PbxprojInspector(this.content);

  final String content;

  /// Names of the build configurations in the list of native target [target],
  /// in file order, e.g. `Debug`, `Release`, `Debug-dev`.
  List<String> configNames(String target) => [
    for (final id in _configIds(target)) _name(_block(id)),
  ];

  /// Value of build setting [key] in configuration [config] of native
  /// target [target], or `null` when the configuration does not set it.
  String? setting(String target, String config, String key) {
    for (final id in _configIds(target)) {
      final block = _block(id);
      if (_name(block) != config) continue;
      final match = RegExp('\\b$key = ([^;]+);').firstMatch(block);
      return match?.group(1)?.trim();
    }
    return null;
  }

  List<String> _configIds(String target) {
    final list = RegExp(
      'Build configuration list for PBXNativeTarget "$target" \\*/ = \\{'
      '[^}]*?buildConfigurations = \\(([^)]*)\\)',
      dotAll: true,
    ).firstMatch(content);
    if (list == null) return const [];
    return RegExp(
      '([0-9A-F]{24}) /\\*',
    ).allMatches(list.group(1)!).map((m) => m.group(1)!).toList();
  }

  String _block(String id) {
    final start = content.indexOf('\t\t$id /*');
    final end = content.indexOf('\n\t\t};', start);
    return content.substring(start, end);
  }

  String _name(String block) {
    final match = RegExp(r'name = "?([^";\n]+)"?;').allMatches(block).last;
    return match.group(1)!;
  }
}
