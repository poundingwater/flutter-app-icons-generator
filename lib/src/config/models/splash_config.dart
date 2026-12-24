/// Splash screen configuration.
class SplashConfig {
  /// Creates a splash configuration for the image at [imagePath].
  const SplashConfig({required this.imagePath, this.backgroundColor});

  /// Path to the splash source image.
  final String imagePath;

  /// Optional background color for the splash screen.
  final String? backgroundColor;

  /// Creates a copy of this config with the given fields replaced.
  SplashConfig copyWith({String? imagePath, String? backgroundColor}) {
    return SplashConfig(
      imagePath: imagePath ?? this.imagePath,
      backgroundColor: backgroundColor ?? this.backgroundColor,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SplashConfig) return false;
    return imagePath == other.imagePath &&
        backgroundColor == other.backgroundColor;
  }

  @override
  int get hashCode => Object.hash(imagePath, backgroundColor);

  @override
  String toString() =>
      'SplashConfig(imagePath: $imagePath, backgroundColor: $backgroundColor)';
}
