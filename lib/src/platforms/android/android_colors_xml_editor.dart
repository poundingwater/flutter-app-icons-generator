import 'package:xml/xml.dart';

/// Edits Android `values/colors.xml` content using `package:xml`.
class AndroidColorsXmlEditor {
  /// Creates an [AndroidColorsXmlEditor].
  const AndroidColorsXmlEditor();

  static const _colorName = 'ic_launcher_background';

  /// Returns [content] with `ic_launcher_background` set to [colorValue].
  ///
  /// Updates the existing `<color>` entry or appends one inside
  /// `<resources>`. Untouched text, comments and whitespace are preserved.
  /// Content that is not valid XML or lacks `<resources>` is returned
  /// unchanged.
  String setLauncherBackground(String content, String colorValue) {
    final XmlDocument document;
    try {
      document = XmlDocument.parse(content);
    } on XmlException {
      return content;
    }
    final resources = document.rootElement;
    if (resources.name.local != 'resources') return content;

    final existing = resources
        .findElements('color')
        .where((e) => e.getAttribute('name') == _colorName)
        .firstOrNull;
    if (existing != null) {
      existing.children
        ..clear()
        ..add(XmlText(colorValue));
    } else {
      final entry = XmlElement(
        const XmlName.parts('color'),
        [XmlAttribute(const XmlName.parts('name'), _colorName)],
        [XmlText(colorValue)],
      );
      final last = resources.children.lastOrNull;
      final endsWithWhitespace = last is XmlText && last.value.trim().isEmpty;
      // Keep the trailing whitespace before `</resources>` in place.
      final at = endsWithWhitespace
          ? resources.children.length - 1
          : resources.children.length;
      resources.children.insertAll(at, [
        XmlText('\n    '),
        entry,
        if (!endsWithWhitespace) XmlText('\n'),
      ]);
    }
    return document.toXmlString();
  }
}
