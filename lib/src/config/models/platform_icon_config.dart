import 'package:flutter_app_icons_generator/src/config/models/background_config.dart';

/// Platform-specific icon configuration override.
///
/// All fields are optional — unset fields inherit from the top-level
/// [IconConfig] via `ConfigResolver.resolve`.
class PlatformIconConfig {
  /// Creates per-platform icon overrides.
  const PlatformIconConfig({
    this.foregroundPath,
    this.background,
    this.foregroundPadding,
  });

  /// Platform-specific foreground image path.
  /// Null means inherit from the top-level config.
  final String? foregroundPath;

  /// Platform-specific background (optional).
  /// If null, foreground is used as-is (transparency preserved).
  final BackgroundConfig? background;

  /// Platform-specific foreground padding override (0.0–1.0).
  /// If null, falls back to the top-level [IconConfig.foregroundPadding].
  final double? foregroundPadding;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PlatformIconConfig) return false;
    return foregroundPath == other.foregroundPath &&
        background == other.background &&
        foregroundPadding == other.foregroundPadding;
  }

  @override
  int get hashCode =>
      Object.hash(foregroundPath, background, foregroundPadding);

  @override
  String toString() =>
      'PlatformIconConfig(foregroundPath: $foregroundPath, background: $background, foregroundPadding: $foregroundPadding)';
}
