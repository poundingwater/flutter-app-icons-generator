import 'dart:io' as io show Platform;
import 'dart:io'
    show
        Directory,
        File,
        FileSystemEntity,
        FileSystemEntityType,
        FileSystemException;

import 'package:flutter_app_icons_generator/src/config/config_model.dart';

/// Finds configured source paths that resolve outside the project root.
///
/// Relative paths are joined to the root, `.`/`..` segments are collapsed and
/// symlinks are resolved before the containment check, so `../x`, absolute
/// paths and symlinks pointing out of the project are all reported.
class SourcePathGuard {
  /// Creates a guard for the project at [projectRoot].
  SourcePathGuard(this.projectRoot);

  /// Project root that every source path must stay inside.
  final String projectRoot;

  /// Returns one message per source path that escapes [projectRoot].
  List<String> findViolations(AppIconsConfig config) {
    final absoluteRoot = Directory(projectRoot).absolute.path;
    final root = _canonical(absoluteRoot);
    final problems = <String>[];
    void check(String label, String? path) {
      if (path == null) return;
      final resolved = _canonical(
        _isAbsolute(path) ? path : '$absoluteRoot/$path',
      );
      if (!_isInside(root, resolved)) {
        problems.add('$label "$path" resolves outside the project root');
      }
    }

    void icon(String prefix, IconConfig icon) {
      check('$prefix.all_platforms', icon.allPlatforms);
      check('$prefix.foreground', icon.foregroundPath);
      _background(check, '$prefix.background', icon.background);
      for (final e in icon.platformOverrides.entries) {
        final p = '$prefix.${e.key.name}';
        check('$p.foreground', e.value.foregroundPath);
        _background(check, '$p.background', e.value.background);
      }
    }

    icon('icon', config.icon);
    check('splash.image', config.splash?.imagePath);
    for (final e in config.flavors.entries) {
      final p = 'flavors.${e.key}';
      icon('$p.icon', e.value.icon);
      check('$p.splash.image', e.value.splash?.imagePath);
    }
    return problems;
  }

  void _background(
    void Function(String, String?) check,
    String label,
    BackgroundConfig? background,
  ) {
    if (background is BackgroundImage) check(label, background.imagePath);
  }

  bool _isAbsolute(String path) =>
      path.startsWith('/') ||
      path.startsWith(r'\') ||
      RegExp(r'^[A-Za-z]:[\\/]').hasMatch(path);

  /// Lexically normalizes [path], resolving symlinks on its existing part.
  List<String> _canonical(String path) {
    final segments = <String>[];
    for (final s in path.replaceAll(r'\', '/').split('/')) {
      if (s.isEmpty || s == '.') continue;
      if (s == '..') {
        if (segments.isNotEmpty) segments.removeLast();
      } else {
        segments.add(s);
      }
    }
    final prefix = path.startsWith('/') || path.startsWith(r'\') ? '/' : '';
    final normalized = '$prefix${segments.join('/')}';
    // Resolve symlinks on the deepest existing ancestor.
    var existing = normalized;
    final rest = <String>[];
    while (existing.isNotEmpty &&
        existing != '/' &&
        FileSystemEntity.typeSync(existing) == FileSystemEntityType.notFound) {
      final cut = existing.lastIndexOf('/');
      if (cut < 0) break;
      rest.insert(0, existing.substring(cut + 1));
      existing = existing.substring(0, cut);
    }
    var base = existing;
    try {
      if (existing.isNotEmpty) {
        base = Directory(existing).existsSync()
            ? Directory(existing).resolveSymbolicLinksSync()
            : File(existing).resolveSymbolicLinksSync();
      }
    } on FileSystemException {
      // Unresolvable (e.g. dangling link): fall back to the lexical path.
    }
    final fold = io.Platform.isWindows;
    return [
      for (final s
          in '$base/${rest.join('/')}'.replaceAll(r'\', '/').split('/'))
        if (s.isNotEmpty) fold ? s.toLowerCase() : s,
    ];
  }

  bool _isInside(List<String> root, List<String> path) {
    if (path.length < root.length) return false;
    for (var i = 0; i < root.length; i++) {
      if (root[i] != path[i]) return false;
    }
    return true;
  }
}
