import 'package:flutter_app_icons_generator/src/config/models/background_config.dart';

/// Resolved icon configuration for a specific platform.
///
/// This is what generators receive after resolution:
/// - If [background] is non-null, composite foreground onto background.
/// - If [background] is null, use foreground as-is (preserve transparency).
class ResolvedIconConfig {
  /// Creates a fully merged icon configuration.
  const ResolvedIconConfig({
    required this.foregroundPath,
    this.background,
    this.foregroundPadding,
  });

  /// Path to the foreground/source image.
  final String? foregroundPath;

  /// Background config. Null means use foreground only (transparent).
  final BackgroundConfig? background;

  /// Foreground padding fraction (0.0–1.0). Null means use the default
  /// 72/108 ratio (~0.167 per side).
  final double? foregroundPadding;

  /// The effective content scale factor (1.0 - 2*padding).
  /// E.g., padding 0.167 → content occupies 66.6% of canvas.
  double get contentScale {
    final padding = foregroundPadding ?? (1.0 - 72.0 / 108.0);
    return (1.0 - 2.0 * padding).clamp(0.01, 1.0);
  }

  /// Whether this resolved config has a background to composite onto.
  bool get hasBackground => background != null;

  /// Whether this is an adaptive icon (foreground + background).
  bool get isAdaptive => foregroundPath != null && background != null;
}
