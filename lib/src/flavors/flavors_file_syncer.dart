import 'dart:io';
import 'package:flutter_app_icons_generator/src/flavors/flavor_dart_templates.dart';

/// Outcome of [FlavorsFileSyncer.sync].
class FlavorsFileSync {
  /// Creates a sync outcome.
  const FlavorsFileSync({this.updated = false, this.missing = const []});

  /// Whether `lib/flavors.dart` was rewritten.
  final bool updated;

  /// Flavors that the existing `Flavor` enum lacks and that could not be
  /// added because the file was edited by the user.
  final List<String> missing;
}

/// Keeps an existing `lib/flavors.dart` in step with the configured flavors.
///
/// The file is rewritten only while it is byte-identical to what
/// [FlavorDartTemplates.flavorsFile] generates for its current enum values.
/// A user-edited file is never touched; its missing values are reported.
abstract final class FlavorsFileSyncer {
  static final _enumPattern = RegExp(r'enum\s+Flavor\s*\{([^}]*)\}');

  /// Syncs [file] (which must exist) with [flavors].
  static FlavorsFileSync sync(File file, Set<String> flavors) {
    final content = file.readAsStringSync();
    final declared = _declaredValues(content);
    final missing = [
      for (final f in flavors)
        if (!declared.contains(f)) f,
    ];
    if (missing.isEmpty) return const FlavorsFileSync();
    final isGenerated =
        declared.isNotEmpty &&
        content == FlavorDartTemplates.flavorsFile(declared);
    if (!isGenerated) return FlavorsFileSync(missing: missing);
    file.writeAsStringSync(
      FlavorDartTemplates.flavorsFile({...declared, ...missing}),
    );
    return const FlavorsFileSync(updated: true);
  }

  /// Enum value names in declaration order (empty when no enum is found).
  static Set<String> _declaredValues(String content) {
    final body = _enumPattern.firstMatch(content)?.group(1);
    if (body == null) return {};
    return {
      for (final v in body.split(','))
        if (v.trim().isNotEmpty) v.trim(),
    };
  }
}
