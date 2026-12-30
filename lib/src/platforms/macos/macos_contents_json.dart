/// Required icon sizes for the macOS asset catalog.
///
/// Each entry is (point size, scale factor). The pixel size is
/// pointSize × scale.
const List<(int, int)> macosIconSizes = [
  (16, 1),
  (16, 2),
  (32, 1),
  (32, 2),
  (128, 1),
  (128, 2),
  (256, 1),
  (256, 2),
  (512, 1),
  (512, 2),
];

/// Returns the PNG filename for a given point size and scale factor.
String macosPngFilename(int pointSize, int scale) {
  return 'app_icon_${pointSize}x$pointSize${scale > 1 ? '@${scale}x' : ''}.png';
}

/// Generates a Contents.json manifest with individual PNG entries
/// at all required sizes and scale factors.
///
/// This format is understood natively by the asset catalog compiler
/// and produces no warnings.
String macosContentsJson() {
  final entries = <String>[];
  for (final (pointSize, scale) in macosIconSizes) {
    final filename = macosPngFilename(pointSize, scale);
    entries.add('''    {
      "filename" : "$filename",
      "idiom" : "mac",
      "scale" : "${scale}x",
      "size" : "${pointSize}x$pointSize"
    }''');
  }
  return '''{
  "images" : [
${entries.join(',\n')}
  ],
  "info" : {
    "author" : "flutter_app_icons_generator",
    "version" : 1
  }
}
''';
}
