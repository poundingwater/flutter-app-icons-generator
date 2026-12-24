/// A value in a pbxproj document, with its source span.
sealed class PbxValue {
  /// Creates a value spanning `[start, end)` of the source text.
  const PbxValue(this.start, this.end);

  /// Offset of the first character of this value.
  final int start;

  /// Offset just after the last character of this value.
  final int end;
}

/// A bare or quoted string.
class PbxString extends PbxValue {
  /// Creates a string with source text [raw] (quotes included if quoted).
  const PbxString(this.raw, super.start, super.end);

  /// Exact source text.
  final String raw;

  /// Whether the source text is double-quoted.
  bool get isQuoted => raw.startsWith('"');

  /// The string content without quotes and with common escapes decoded.
  String get value {
    if (!isQuoted) return raw;
    return raw
        .substring(1, raw.length - 1)
        .replaceAllMapped(
          RegExp(r'\\(.)', dotAll: true),
          (m) => switch (m[1]) {
            'n' => '\n',
            't' => '\t',
            final c => c!,
          },
        );
  }

  @override
  String toString() => raw;
}

/// An ordered `( a, b, )` list.
class PbxArray extends PbxValue {
  /// Creates an array of [items].
  const PbxArray(this.items, super.start, super.end);

  /// Elements in source order.
  final List<PbxValue> items;
}

/// An ordered `{ key = value; }` dictionary.
class PbxDict extends PbxValue {
  /// Creates a dictionary of [entries] with their comments and spans.
  const PbxDict(
    this.entries,
    this.keyComments,
    this.entrySpans,
    super.start,
    super.end,
  );

  /// Values by key, in source order.
  final Map<String, PbxValue> entries;

  /// The `/* ... */` text right after a key, without delimiters.
  final Map<String, String> keyComments;

  /// Offsets of each `key = value;` entry: the key start and just after `;`.
  final Map<String, ({int start, int end})> entrySpans;

  /// The string at [key], or null if absent or not a string.
  String? string(String key) {
    final v = entries[key];
    return v is PbxString ? v.value : null;
  }
}

/// One entry of the top-level `objects` dictionary.
class PbxObject {
  /// Creates an object parsed from [body].
  PbxObject({
    required this.id,
    required this.comment,
    required this.isa,
    required this.body,
    required this.start,
    required this.end,
  });

  /// 24-character object ID.
  final String id;

  /// Comment after the ID, e.g. `Runner`, or null.
  final String? comment;

  /// The `isa` class name, e.g. `PBXNativeTarget`.
  final String isa;

  /// The object's `{ ... }` value.
  final PbxDict body;

  /// Offset of the ID and the offset just after the terminating `;`.
  final int start;

  /// See [start].
  final int end;

  /// All fields including `isa`.
  Map<String, PbxValue> get fields => body.entries;
}
