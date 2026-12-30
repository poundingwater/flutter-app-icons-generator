import 'package:flutter_app_icons_generator/src/config/models/background_config.dart';
import 'package:flutter_app_icons_generator/src/config/models/config_helpers.dart';
import 'package:flutter_app_icons_generator/src/config/models/platform_icon_config.dart';
import 'package:flutter_app_icons_generator/src/config/models/resolved_icon_config.dart';
import 'package:flutter_app_icons_generator/src/shared/constants.dart';

/// Icon source configuration.
///
/// Supports three modes:
/// 1. `all_platforms` — single image used everywhere (simplest)
/// 2. `foreground` + `background` — adaptive layers, composited per platform
/// 3. Platform-specific overrides — fine-grained control
///
/// Resolution order per platform:
/// 1. Platform-specific override (if defined)
/// 2. Top-level foreground/background
/// 3. all_platforms fallback
class IconConfig {
  /// Creates an icon configuration.
  const IconConfig({
    this.allPlatforms,
    this.foregroundPath,
    this.background,
    this.foregroundPadding,
    this.platformOverrides = const {},
  });

  /// Single source image for all platforms (pre-composited).
  final String? allPlatforms;

  /// Top-level foreground layer path.
  final String? foregroundPath;

  /// Top-level background — either an image path or hex color.
  final BackgroundConfig? background;

  /// Foreground padding as a fraction (0.0–1.0) of the canvas size.
  ///
  /// Controls how much the foreground is inset from the edges when
  /// composited onto a background. Default is ~0.167 (Android's 72/108
  /// safe zone ratio = 16.7% padding per side).
  ///
  /// - `0.0` — foreground fills the entire canvas (no padding)
  /// - `0.5` — foreground is 0% of canvas (invisible, extreme)
  /// - Typical values: 0.1–0.25
  final double? foregroundPadding;

  /// Platform-specific overrides.
  final Map<Platform, PlatformIconConfig> platformOverrides;

  /// Returns true if this has adaptive layers at the top level.
  bool get isAdaptive => foregroundPath != null && background != null;

  /// Resolves the effective icon config for a given [platform].
  ///
  /// Delegates to `ConfigResolver` for intelligent hierarchical fallback.
  /// Kept for backward compatibility; prefer `ConfigResolver.resolve` directly.
  ResolvedIconConfig resolve(Platform platform) {
    // Inline import would be circular; replicate the cascade logic here
    // for backward compat. New code should use ConfigResolver.resolve().
    final override = platformOverrides[platform];

    final resolvedForeground =
        override?.foregroundPath ?? foregroundPath ?? allPlatforms;
    final resolvedBackground = override != null
        ? (override.background ?? background)
        : background;
    final resolvedPadding = override != null
        ? (override.foregroundPadding ?? foregroundPadding)
        : foregroundPadding;

    return ResolvedIconConfig(
      foregroundPath: resolvedForeground,
      background: resolvedBackground,
      foregroundPadding: resolvedPadding,
    );
  }

  /// Returns a copy that inherits `foreground_padding` values from [base].
  ///
  /// Used so a top-level `icon.foreground_padding` (and per-platform padding)
  /// also applies to flavors that do not set their own. Precedence per
  /// platform: this platform padding, this top-level padding, [base] platform
  /// padding, [base] top-level padding. Only padding is inherited. Sources and
  /// backgrounds stay per flavor.
  IconConfig withPaddingDefaultsFrom(IconConfig base) {
    final overrides = Map<Platform, PlatformIconConfig>.of(platformOverrides);
    // Base platform padding only applies when this config has no top-level
    // padding, otherwise it would beat the flavor's own top-level value.
    if (foregroundPadding == null) {
      for (final entry in base.platformOverrides.entries) {
        final padding = entry.value.foregroundPadding;
        if (padding == null) continue;
        final own = overrides[entry.key];
        if (own == null) {
          overrides[entry.key] = PlatformIconConfig(foregroundPadding: padding);
        } else if (own.foregroundPadding == null) {
          overrides[entry.key] = PlatformIconConfig(
            foregroundPath: own.foregroundPath,
            background: own.background,
            foregroundPadding: padding,
          );
        }
      }
    }
    return IconConfig(
      allPlatforms: allPlatforms,
      foregroundPath: foregroundPath,
      background: background,
      foregroundPadding: foregroundPadding ?? base.foregroundPadding,
      platformOverrides: overrides,
    );
  }

  /// Legacy compatibility: returns imagePath equivalent.
  /// Used by generators that expect the old IconConfig interface.
  String? get imagePath => allPlatforms;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! IconConfig) return false;
    return allPlatforms == other.allPlatforms &&
        foregroundPath == other.foregroundPath &&
        background == other.background &&
        foregroundPadding == other.foregroundPadding &&
        configMapEquals(platformOverrides, other.platformOverrides);
  }

  @override
  int get hashCode => Object.hash(
    allPlatforms,
    foregroundPath,
    background,
    foregroundPadding,
    platformOverrides,
  );

  @override
  String toString() =>
      'IconConfig(allPlatforms: $allPlatforms, foregroundPath: $foregroundPath, '
      'background: $background, platformOverrides: $platformOverrides)';
}
