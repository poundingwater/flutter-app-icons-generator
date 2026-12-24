import 'package:xml/xml.dart';
import 'package:xml/xml_events.dart';

/// Edits `AndroidManifest.xml` content using `package:xml`.
///
/// The DOM decides what to change. The edit is then spliced into the original
/// text at the `<application>` start tag location, because
/// `XmlDocument.toXmlString` would normalize whitespace in the whole file
/// (attribute line breaks are not kept in the DOM). Everything outside the
/// start tag stays byte-identical.
class AndroidManifestUpdater {
  /// Creates an [AndroidManifestUpdater].
  const AndroidManifestUpdater();

  static const _iconName = 'android:icon';
  static const _iconValue = '@mipmap/ic_launcher';
  static const _attrIndent = '        ';

  /// Ensures the `<application>` element has `android:icon="@mipmap/ic_launcher"`.
  ///
  /// If the attribute is missing, it is added. If it references a different
  /// value, it is replaced. Unparseable content or a manifest without an
  /// `<application>` element is returned unchanged.
  String ensureIconAttribute(String content) {
    final XmlElement? application;
    try {
      application = XmlDocument.parse(
        content,
      ).findAllElements('application').firstOrNull;
    } on XmlException {
      return content;
    }
    if (application == null) return content;
    final icon = application.getAttributeNode(_iconName);
    if (icon?.value == _iconValue) return content;

    final range = _applicationTagRange(content);
    if (range == null) return content;
    final (start, stop) = range;
    final tag = content.substring(start, stop);

    if (icon == null) {
      // Insert right after `<application`, before the first attribute.
      const nameEnd = '<application'.length;
      return content.replaceRange(
        start,
        stop,
        '${tag.substring(0, nameEnd)}\n$_attrIndent$_iconName="$_iconValue"'
        '${tag.substring(nameEnd)}',
      );
    }
    // Rewrite the start tag from DOM attributes with the corrected icon.
    icon.value = _iconValue;
    final attrs = application.attributes
        .map((a) => '\n$_attrIndent${a.toXmlString()}')
        .join();
    final close = application.isSelfClosing ? '/>' : '>';
    return content.replaceRange(start, stop, '<application$attrs$close');
  }

  /// Returns the `[start, stop)` offsets of the first `<application>` start
  /// tag, or `null` when the event stream has none.
  (int, int)? _applicationTagRange(String content) {
    for (final event in parseEvents(content, withLocation: true)) {
      if (event is XmlStartElementEvent && event.name == 'application') {
        final start = event.start;
        final stop = event.stop;
        if (start == null || stop == null) return null;
        return (start, stop);
      }
    }
    return null;
  }
}
