import 'dart:io';
import 'package:flutter_app_icons_generator/src/config/config_model.dart';

/// Writes Android resource files (PNG, adaptive XML, colors.xml).
class AndroidResourceWriter {
  /// Creates a writer rooted at [projectRoot] for the optional [flavorName].
  const AndroidResourceWriter(this.projectRoot, this.flavorName);

  /// Project root directory.
  final String projectRoot;

  /// Flavor name, or `null` for the `main` source set.
  final String? flavorName;

  /// Base resource path relative to the project root.
  String get _resPath => 'android/app/src/${flavorName ?? "main"}/res';

  Directory _ensureDir(String name) {
    final dir = Directory('$projectRoot/$_resPath/$name');
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return dir;
  }

  /// Writes [bytes] to `<res>/[bucketDir]/[fileName]`.
  void writePng(String bucketDir, String fileName, List<int> bytes) {
    File('${_ensureDir(bucketDir).path}/$fileName').writeAsBytesSync(bytes);
  }

  /// Writes the adaptive icon XML descriptor.
  void writeAdaptiveXml(ResolvedIconConfig config) {
    final outputDir = _ensureDir('mipmap-anydpi-v26');
    final backgroundDrawable = config.background is BackgroundColor
        ? '@color/ic_launcher_background'
        : '@mipmap/ic_launcher_background';
    final xml =
        '''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="$backgroundDrawable"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
''';
    File('${outputDir.path}/ic_launcher.xml').writeAsStringSync(xml);
  }

  /// Generates or updates `values/colors.xml` with the adaptive icon
  /// background color.
  void writeColorsXml(BackgroundColor background) {
    final valuesDir = _ensureDir('values');
    final colorsFile = File('${valuesDir.path}/colors.xml');
    final colorValue = background.hexColor.startsWith('#')
        ? background.hexColor
        : '#${background.hexColor}';

    if (colorsFile.existsSync()) {
      final existingContent = colorsFile.readAsStringSync();
      final colorEntry =
          '    <color name="ic_launcher_background">$colorValue</color>';
      final updatedContent =
          existingContent.contains('name="ic_launcher_background"')
          ? existingContent.replaceFirst(
              RegExp(r'<color name="ic_launcher_background">.*?</color>'),
              '<color name="ic_launcher_background">$colorValue</color>',
            )
          : existingContent.replaceFirst(
              '</resources>',
              '$colorEntry\n</resources>',
            );
      colorsFile.writeAsStringSync(updatedContent);
    } else {
      final xml =
          '''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">$colorValue</color>
</resources>
''';
      colorsFile.writeAsStringSync(xml);
    }
  }
}
