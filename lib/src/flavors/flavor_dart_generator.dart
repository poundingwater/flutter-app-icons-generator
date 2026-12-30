import 'dart:io';

import 'package:flutter_app_icons_generator/src/flavors/flavor_dart_templates.dart';
import 'package:flutter_app_icons_generator/src/flavors/flavor_main_dart_updater.dart';
import 'package:flutter_app_icons_generator/src/flavors/flavors_file_syncer.dart';

/// Generates flavor-related Dart source files in the user's Flutter project.
///
/// When flavors are configured, this scaffolds the standard entry point
/// pattern used in Flutter flavor setups:
///
/// 1. `lib/flavors.dart` — Defines the `Flavor` enum and a static accessor
///    class `F` with a `late final` flavor field and convenience getters.
///
/// 2. `lib/main_<flavor>.dart` — Thin entry points for each flavor that set
///    `F.appFlavor` and delegate to `main.dart`.
///
/// This follows the industry-standard pattern for Flutter flavor management
/// where each flavor has its own entry point that configures the environment
/// before delegating to the shared `main()`.
///
/// Files are only generated if they don't already exist, to avoid overwriting
/// user customizations. The exception is `lib/flavors.dart`, which is
/// regenerated to add new flavors while it still matches generated output.
class FlavorDartGenerator {
  /// Creates a [FlavorDartGenerator].
  const FlavorDartGenerator();

  /// Generates flavor Dart files in the given [projectRoot].
  ///
  /// [flavors] is the set of flavor names (e.g., `{'dev', 'prod'}`).
  /// [packageName] is the Dart package name used in imports (from pubspec.yaml).
  ///
  /// Returns a [FlavorDartResult] indicating which files were created.
  FlavorDartResult generate({
    required String projectRoot,
    required Set<String> flavors,
    required String packageName,
  }) {
    final libDir = Directory('$projectRoot/lib');
    if (!libDir.existsSync()) {
      libDir.createSync(recursive: true);
    }

    final createdFiles = <String>[];
    final skippedFiles = <String>[];
    var missingEnumValues = const <String>[];

    // 1. Generate lib/flavors.dart
    final flavorsFile = File('$projectRoot/lib/flavors.dart');
    if (!flavorsFile.existsSync()) {
      flavorsFile.writeAsStringSync(FlavorDartTemplates.flavorsFile(flavors));
      createdFiles.add('lib/flavors.dart');
    } else {
      // Rewrite only a still-generated file; report values missing from an
      // edited one so the new entry points don't reference undefined values.
      final sync = FlavorsFileSyncer.sync(flavorsFile, flavors);
      missingEnumValues = sync.missing;
      if (sync.updated) {
        createdFiles.add('lib/flavors.dart (updated)');
      } else {
        skippedFiles.add('lib/flavors.dart');
      }
    }

    // 2. Generate lib/main_<flavor>.dart for each flavor
    for (final flavor in flavors) {
      final entryFile = File('$projectRoot/lib/main_$flavor.dart');
      if (!entryFile.existsSync()) {
        entryFile.writeAsStringSync(
          FlavorDartTemplates.entryPoint(flavor, packageName),
        );
        createdFiles.add('lib/main_$flavor.dart');
      } else {
        skippedFiles.add('lib/main_$flavor.dart');
      }
    }

    // 3. Update lib/main.dart to use FutureOr<void> return type
    //    so flavor entry points can `await runner.main()`.
    final mainFile = File('$projectRoot/lib/main.dart');
    if (mainFile.existsSync()) {
      final updated = FlavorMainDartUpdater.update(mainFile);
      if (updated) {
        createdFiles.add('lib/main.dart (updated)');
      }
    }

    return FlavorDartResult(
      createdFiles: createdFiles,
      skippedFiles: skippedFiles,
      missingEnumValues: missingEnumValues,
    );
  }
}

/// Result of flavor Dart file generation.
class FlavorDartResult {
  /// Creates the result of a flavor Dart file generation.
  const FlavorDartResult({
    required this.createdFiles,
    required this.skippedFiles,
    this.missingEnumValues = const [],
  });

  /// Files that were successfully created.
  final List<String> createdFiles;

  /// Files that were skipped because they already exist.
  final List<String> skippedFiles;

  /// Flavors missing from a user-edited `lib/flavors.dart` `Flavor` enum.
  final List<String> missingEnumValues;

  /// Whether any files were created.
  bool get hasCreatedFiles => createdFiles.isNotEmpty;

  /// Whether all files were skipped.
  bool get allSkipped => createdFiles.isEmpty && skippedFiles.isNotEmpty;
}
