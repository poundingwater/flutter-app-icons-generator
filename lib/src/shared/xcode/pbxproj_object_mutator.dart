import 'pbxproj_document.dart';
import 'pbxproj_object.dart';
import 'pbxproj_serializer.dart';
import 'pbxproj_text_edit.dart';

/// Text-level edits that add or remove whole objects.
///
/// Every method returns the new source text and leaves untouched text as is.
/// Offsets come from the parsed [PbxprojDocument], never from patterns.
class PbxprojObjectMutator {
  /// Creates a stateless mutator.
  const PbxprojObjectMutator();

  static const _serializer = PbxprojSerializer();

  /// Adds an object to the `Begin/End <isa> section` block, creating the
  /// block in alphabetical position when missing. No-op if [id] exists.
  String add(
    String source,
    PbxprojDocument doc, {
    required String id,
    required String isa,
    required Map<String, Object> fields,
    String? comment,
  }) {
    if (doc.objects.containsKey(id)) return source;
    final entry = _serializer.serializeObject(
      id: id,
      isa: isa,
      fields: fields,
      comment: comment,
    );
    final end = _marker(source, doc, 'End $isa section');
    if (end != null) {
      return source.replaceRange(end, end, entry);
    }
    final at = _newSectionOffset(source, doc, isa);
    final block = '/* Begin $isa section */\n$entry/* End $isa section */\n';
    return source.replaceRange(at, at, block);
  }

  /// Removes object [id], drops its section when that becomes empty, and
  /// deletes [id] from every array that references it.
  String remove(String source, PbxprojDocument doc, String id) {
    final object = doc.objects[id];
    if (object == null) return source;
    final edits = <PbxEdit>[_objectEdit(source, object)];
    for (final other in doc.objects.values) {
      if (other.id != id) _collectRefs(source, other.body, id, edits);
    }
    return applyEdits(source, edits);
  }

  /// Start offset of the line holding `/* [text] */`, or null.
  int? _marker(String source, PbxprojDocument doc, String text) {
    final root = doc.root.entries['objects']!;
    final at = source.indexOf('/* $text */', root.start);
    if (at == -1 || at >= root.end || !startsLine(source, at)) return null;
    return lineStart(source, at);
  }

  int _newSectionOffset(String source, PbxprojDocument doc, String isa) {
    final root = doc.root.entries['objects']!;
    var from = root.start;
    while (true) {
      final at = source.indexOf('/* Begin ', from);
      if (at == -1 || at >= root.end) return lineStart(source, root.end - 1);
      final name = source.substring(at + 9, source.indexOf(' ', at + 9));
      if (startsLine(source, at) && name.compareTo(isa) > 0) {
        return lineStart(source, at);
      }
      from = at + 9;
    }
  }

  PbxEdit _objectEdit(String source, PbxObject o) {
    final line = deleteSpan(source, o.start, o.end);
    final begin = '/* Begin ${o.isa} section */';
    final end = '/* End ${o.isa} section */';
    final b = source.lastIndexOf(begin, line.start);
    final e = source.indexOf(end, line.end);
    if (b != -1 && e != -1 && startsLine(source, b) && startsLine(source, e)) {
      final bodyStart = lineEndAfter(source, b + begin.length);
      if (bodyStart == line.start && lineStart(source, e) == line.end) {
        return PbxEdit(
          lineStart(source, b),
          lineEndAfter(source, e + end.length),
          '',
        );
      }
    }
    return line;
  }

  void _collectRefs(String source, PbxValue v, String id, List<PbxEdit> out) {
    switch (v) {
      case PbxArray():
        out.addAll(removalEdits(source, v, id));
        for (final item in v.items) {
          _collectRefs(source, item, id, out);
        }
      case PbxDict():
        for (final child in v.entries.values) {
          _collectRefs(source, child, id, out);
        }
      case PbxString():
        break;
    }
  }

  /// Edits that remove every string equal to [value] from [array].
  ///
  /// Each removal takes its comma and its line when it is alone on it. When
  /// the last item has no comma, the comma before it goes too, which keeps
  /// the style of the file.
  static List<PbxEdit> removalEdits(
    String source,
    PbxArray array,
    String value,
  ) {
    bool hit(PbxValue v) => v is PbxString && v.value == value;
    final items = array.items;
    final edits = <PbxEdit>[];
    for (var i = 0; i < items.length; i++) {
      if (!hit(items[i])) continue;
      final comma = afterComma(source, items[i].end);
      edits.add(
        deleteSpan(
          source,
          items[i].start,
          comma ?? afterComment(source, items[i].end),
        ),
      );
      if (comma == null && i > 0 && !hit(items[i - 1])) {
        final prev = afterComma(source, items[i - 1].end)!;
        edits.add(PbxEdit(prev - 1, prev, ''));
      }
    }
    return edits;
  }

  /// [from], or the offset after a `/* ... */` that follows it on the line.
  static int afterComment(String source, int from) {
    var i = from;
    while (i < source.length && (source[i] == ' ' || source[i] == '\t')) {
      i++;
    }
    return source.startsWith('/*', i) ? source.indexOf('*/', i) + 2 : from;
  }

  /// Offset after the comma that follows [from] (skipping spaces and
  /// comments), or null if the next significant character is not a comma.
  static int? afterComma(String source, int from) {
    var i = from;
    while (i < source.length) {
      if (source.startsWith('/*', i)) {
        i = source.indexOf('*/', i) + 2;
      } else if (' \t\r\n'.contains(source[i])) {
        i++;
      } else {
        return source[i] == ',' ? i + 1 : null;
      }
    }
    return null;
  }
}
