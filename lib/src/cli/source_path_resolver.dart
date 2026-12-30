import 'dart:io';
import 'package:flutter_app_icons_generator/src/config/config_model.dart';
import 'package:flutter_app_icons_generator/src/flavors/flavor_model.dart';

/// Rewrites relative source image paths in a config so they point inside the
/// project root. Absolute paths are left unchanged.
class SourcePathResolver {
  /// Creates a resolver for the project at [projectRoot].
  const SourcePathResolver(this.projectRoot);

  /// Root directory that relative paths are resolved against.
  final String projectRoot;

  /// Returns [path] joined to [projectRoot] unless it is already absolute.
  String resolvePath(String path) {
    if (File(path).isAbsolute) return path;
    final root = projectRoot.endsWith(Platform.pathSeparator)
        ? projectRoot.substring(0, projectRoot.length - 1)
        : projectRoot;
    return '$root${Platform.pathSeparator}$path';
  }

  /// Returns a copy of [config] with every source path resolved.
  AppIconsConfig resolve(AppIconsConfig config) {
    return AppIconsConfig(
      icon: _icon(config.icon),
      splash: _splash(config.splash),
      flavors: {
        for (final e in config.flavors.entries) e.key: _flavor(e.value),
      },
      platforms: config.platforms,
    );
  }

  FlavorConfig _flavor(FlavorConfig flavor) => FlavorConfig(
    icon: _icon(flavor.icon),
    bundleIdentifier: flavor.bundleIdentifier,
    splash: _splash(flavor.splash),
  );
  IconConfig _icon(IconConfig icon) => IconConfig(
    allPlatforms: _opt(icon.allPlatforms),
    foregroundPath: _opt(icon.foregroundPath),
    background: _background(icon.background),
    foregroundPadding: icon.foregroundPadding,
    platformOverrides: {
      for (final e in icon.platformOverrides.entries)
        e.key: PlatformIconConfig(
          foregroundPath: _opt(e.value.foregroundPath),
          background: _background(e.value.background),
          foregroundPadding: e.value.foregroundPadding,
        ),
    },
  );
  SplashConfig? _splash(SplashConfig? splash) =>
      splash?.copyWith(imagePath: resolvePath(splash.imagePath));
  BackgroundConfig? _background(BackgroundConfig? background) =>
      switch (background) {
        BackgroundImage(:final imagePath) => BackgroundImage(
          resolvePath(imagePath),
        ),
        _ => background,
      };
  String? _opt(String? path) => path == null ? null : resolvePath(path);
}
