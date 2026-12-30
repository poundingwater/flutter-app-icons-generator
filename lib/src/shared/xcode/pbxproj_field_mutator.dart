import 'pbxproj_object.dart';
import 'pbxproj_object_mutator.dart';
import 'pbxproj_text_edit.dart';
import 'pbxproj_value_writer.dart';

/// Text-level edits to fields of one object and to its arrays.
///
/// Every method returns the new source text; unchanged input gives
/// unchanged output, so each operation is idempotent.
class PbxprojFieldMutator {
  /// Creates a stateless mutator.
  const PbxprojFieldMutator();

  static const _writer = PbxprojValueWriter();

  /// Sets [key] on [object] to [value], replacing or appending the entry.
  String setField(String source, PbxObject object, String key, Object value) {
    final body = object.body;
    final existing = body.entries[key];
    final inline = !source.substring(body.start, body.end).contains('\n');
    if (existing != null) {
      final indent = indentOf(source, body.entrySpans[key]!.start);
      final text = _writer.render(value, indent: indent, inline: inline);
      // A reference carries its own comment, so the old one is replaced too.
      final end = value is PbxRef && existing is PbxString
          ? PbxprojObjectMutator.afterComment(source, existing.end)
          : existing.end;
      return source.replaceRange(existing.start, end, text);
    }
    final close = body.end - 1;
    if (inline) {
      final at = body.entrySpans.values.last.end;
      final text =
          ' ${_writer.scalar(key)} = ${_writer.render(value, inline: true)};';
      return source.replaceRange(at, at, text);
    }
    final indent = '${indentOf(source, close)}\t';
    final text = _writer.render(value, indent: indent);
    return source.replaceRange(
      lineStart(source, close),
      lineStart(source, close),
      '$indent${_writer.scalar(key)} = $text;\n',
    );
  }

  /// Appends [value] to the array [key]. No-op if already present.
  String addToArray(
    String source,
    PbxObject object,
    String key,
    String value, {
    String? comment,
  }) {
    final array = object.fields[key];
    if (array == null) {
      return setField(source, object, key, [PbxRef(value, comment)]);
    }
    if (array is! PbxArray) throw ArgumentError('$key is not an array');
    if (array.items.any((i) => i is PbxString && i.value == value)) {
      return source;
    }
    final item = _writer.render(PbxRef(value, comment));
    final close = array.end - 1;
    final last = array.items.isEmpty ? null : array.items.last;
    final lastEnd = last == null
        ? 0
        : PbxprojObjectMutator.afterComment(source, last.end);
    final comma = last == null
        ? null
        : PbxprojObjectMutator.afterComma(source, last.end);
    if (startsLine(source, close)) {
      final at = lineStart(source, close);
      return applyEdits(source, [
        // Keep the file's style: with no comma after the last item, the new
        // last item has none either.
        if (last != null && comma == null) PbxEdit(lastEnd, lastEnd, ','),
        PbxEdit(
          at,
          at,
          '${indentOf(source, close)}\t$item${last != null && comma == null ? '' : ','}\n',
        ),
      ]);
    }
    if (last == null) return source.replaceRange(close, close, '$item,');
    return comma == null
        ? source.replaceRange(lastEnd, lastEnd, ', $item')
        : source.replaceRange(comma, comma, ' $item,');
  }

  /// Removes every occurrence of [value] from the array [key].
  String removeFromArray(
    String source,
    PbxObject object,
    String key,
    String value,
  ) {
    final array = object.fields[key];
    if (array is! PbxArray) return source;
    return applyEdits(
      source,
      PbxprojObjectMutator.removalEdits(source, array, value),
    );
  }
}
