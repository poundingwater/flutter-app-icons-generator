/// Background configuration for adaptive icons.
sealed class BackgroundConfig {
  const BackgroundConfig();
}

/// Background specified as an image file path.
class BackgroundImage extends BackgroundConfig {
  /// Creates a background from the image at [imagePath].
  const BackgroundImage(this.imagePath);

  /// Path to the background image file.
  final String imagePath;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! BackgroundImage) return false;
    return imagePath == other.imagePath;
  }

  @override
  int get hashCode => imagePath.hashCode;

  @override
  String toString() => 'BackgroundImage(imagePath: $imagePath)';
}

/// Background specified as a solid hex color.
class BackgroundColor extends BackgroundConfig {
  /// Creates a background from the hex color [hexColor].
  const BackgroundColor(this.hexColor);

  /// Hex color string, e.g. "#FFFFFF".
  final String hexColor;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! BackgroundColor) return false;
    return hexColor == other.hexColor;
  }

  @override
  int get hashCode => hexColor.hashCode;

  @override
  String toString() => 'BackgroundColor(hexColor: $hexColor)';
}
