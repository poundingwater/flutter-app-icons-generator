/// Source templates for generated flavor Dart files.
abstract final class FlavorDartTemplates {
  /// Generates the content of `lib/flavors.dart`.
  ///
  /// Defines:
  /// - A `Flavor` enum with one value per flavor name.
  /// - A static `F` class with `appFlavor` accessor and convenience getters.
  static String flavorsFile(Set<String> flavors) {
    final enumValues = flavors.join(',\n  ');
    final titleCases = flavors
        .map((f) {
          final capitalized = f[0].toUpperCase() + f.substring(1);
          return "      case Flavor.$f:\n        return '$capitalized';";
        })
        .join('\n');

    return '''enum Flavor {
  $enumValues,
}

class F {
  static late final Flavor appFlavor;

  static String get name => appFlavor.name;

  static String get title {
    switch (appFlavor) {
$titleCases
    }
  }
}
''';
  }

  /// Generates a flavor-specific entry point (e.g., `lib/main_dev.dart`).
  ///
  /// This thin file sets `F.appFlavor` and delegates to the shared `main()`.
  static String entryPoint(String flavor, String packageName) {
    return '''import 'dart:async';

import 'package:$packageName/flavors.dart';

import 'main.dart' as runner;

FutureOr<void> main() async {
  F.appFlavor = Flavor.$flavor;
  await runner.main();
}
''';
  }
}
