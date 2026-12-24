import 'package:yaml/yaml.dart';

import 'package:flutter_app_icons_generator/src/config/config_model.dart';
import 'package:flutter_app_icons_generator/src/shared/constants.dart';
import 'package:flutter_app_icons_generator/src/shared/exceptions.dart';

/// Platform names that can appear as keys under the `icon` section.
const Set<String> _platformKeys = {
  'android',
  'ios',
  'macos',
  'web',
  'linux',
  'windows',
};

/// Parses the `icon` section of the YAML config.
abstract final class YamlIconSectionParser {
  /// Parses the `icon` section of the YAML config.
  ///
  /// Supports:
  /// - `all_platforms` — single image fallback
  /// - `foreground` + optional `background` — adaptive layers
  /// - Platform keys (android, ios, etc.) — platform-specific overrides
  /// - Legacy `image` key — treated as `all_platforms` for backward compat
  static IconConfig parseIcon(YamlMap yaml) {
    final iconNode = yaml['icon'];
    if (iconNode == null) {
      throw ConfigValidationException(['icon']);
    }
    if (iconNode is! YamlMap) {
      throw ConfigParseException('Expected "icon" to be a map');
    }

    // Support legacy `image` key as alias for `all_platforms`.
    final allPlatforms =
        (iconNode['all_platforms'] ?? iconNode['image']) as String?;
    final foregroundPath = iconNode['foreground'] as String?;
    final backgroundValue = iconNode['background'];
    final foregroundPadding = _parsePadding(iconNode['foreground_padding']);

    BackgroundConfig? background;
    if (backgroundValue != null) {
      background = _parseBackground(backgroundValue);
    }

    // Parse platform-specific overrides.
    final platformOverrides = <Platform, PlatformIconConfig>{};
    for (final platformKey in _platformKeys) {
      final platformNode = iconNode[platformKey];
      if (platformNode == null) continue;

      if (platformNode is! YamlMap) {
        throw ConfigParseException('Expected "icon.$platformKey" to be a map');
      }

      final platformForeground = platformNode['foreground'] as String?;
      final platformBgValue = platformNode['background'];
      final platformPadding = _parsePadding(platformNode['foreground_padding']);

      // At least one field must be specified for a platform override to be meaningful.
      if (platformForeground == null &&
          platformBgValue == null &&
          platformPadding == null) {
        throw ConfigParseException(
          '"icon.$platformKey" must specify at least one of: '
          'foreground, background, foreground_padding',
        );
      }

      BackgroundConfig? platformBackground;
      if (platformBgValue != null) {
        platformBackground = _parseBackground(platformBgValue);
      }

      final platform = Platform.values.firstWhere((p) => p.name == platformKey);
      platformOverrides[platform] = PlatformIconConfig(
        foregroundPath: platformForeground,
        background: platformBackground,
        foregroundPadding: platformPadding,
      );
    }

    return IconConfig(
      allPlatforms: allPlatforms,
      foregroundPath: foregroundPath,
      background: background,
      foregroundPadding: foregroundPadding,
      platformOverrides: platformOverrides,
    );
  }

  /// Parses a background value — either a hex color string or image path.
  static BackgroundConfig _parseBackground(dynamic value) {
    final bgStr = value.toString();
    if (bgStr.startsWith('#')) {
      return BackgroundColor(bgStr);
    } else {
      return BackgroundImage(bgStr);
    }
  }

  /// Parses an optional foreground_padding value.
  ///
  /// Accepts numeric values or percentage strings (e.g. "20%").
  /// Returns null if not provided.
  /// Range validation is handled by [ConfigValidator].
  static double? _parsePadding(dynamic value) {
    if (value == null) return null;

    double parsed;
    final str = value.toString().trim();
    if (str.endsWith('%')) {
      parsed = double.parse(str.substring(0, str.length - 1)) / 100.0;
    } else {
      parsed = double.parse(str);
    }

    return parsed;
  }
}
