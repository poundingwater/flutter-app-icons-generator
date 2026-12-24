import 'dart:io';

import 'package:flutter_app_icons_generator/src/flavors/flavor_dart_generator.dart';
import 'package:test/test.dart';

void main() {
  late Directory root;
  const generator = FlavorDartGenerator();

  FlavorDartResult generate(Set<String> flavors) => generator.generate(
    projectRoot: root.path,
    flavors: flavors,
    packageName: 'my_app',
  );

  String read(String relative) =>
      File('${root.path}/$relative').readAsStringSync();

  Map<String, String> libSnapshot() => {
    for (final entity in Directory('${root.path}/lib').listSync())
      if (entity is File) entity.path: entity.readAsStringSync(),
  };

  setUp(() => root = Directory.systemTemp.createTempSync('flavor_dart_test_'));
  tearDown(() => root.deleteSync(recursive: true));

  group('one flavor', () {
    test('creates flavors.dart and one entry point', () {
      final result = generate({'dev'});

      expect(result.createdFiles, ['lib/flavors.dart', 'lib/main_dev.dart']);
      expect(result.skippedFiles, isEmpty);
      expect(read('lib/flavors.dart'), contains('enum Flavor {\n  dev,\n}'));
      expect(read('lib/flavors.dart'), contains("return 'Dev';"));
    });

    test('entry point sets the flavor and delegates to main.dart', () {
      generate({'dev'});

      final entry = read('lib/main_dev.dart');
      expect(entry, contains("import 'package:my_app/flavors.dart';"));
      expect(entry, contains("import 'main.dart' as runner;"));
      expect(entry, contains('F.appFlavor = Flavor.dev;'));
      expect(entry, contains('await runner.main();'));
    });
  });

  group('several flavors', () {
    test('lists every flavor in the enum, in order', () {
      generate({'dev', 'staging', 'prod'});

      expect(
        read('lib/flavors.dart'),
        contains('enum Flavor {\n  dev,\n  staging,\n  prod,\n}'),
      );
    });

    test('adds a title case branch and an entry point per flavor', () {
      generate({'dev', 'staging', 'prod'});

      for (final flavor in ['dev', 'staging', 'prod']) {
        final title = flavor[0].toUpperCase() + flavor.substring(1);
        expect(
          read('lib/flavors.dart'),
          contains('case Flavor.$flavor:\n        return \'$title\';'),
        );
        expect(
          read('lib/main_$flavor.dart'),
          contains('F.appFlavor = Flavor.$flavor;'),
        );
      }
    });
  });

  group('main.dart', () {
    test('is not created when it does not exist', () {
      generate({'dev'});

      expect(File('${root.path}/lib/main.dart').existsSync(), isFalse);
    });

    test('gets FutureOr<void> and the dart:async import', () {
      Directory('${root.path}/lib').createSync();
      File('${root.path}/lib/main.dart').writeAsStringSync(
        "import 'package:flutter/material.dart';\n\nvoid main() {\n  runApp(const MyApp());\n}\n",
      );

      final result = generate({'dev'});

      expect(result.createdFiles, contains('lib/main.dart (updated)'));
      final main = read('lib/main.dart');
      expect(main, contains('FutureOr<void> main()'));
      expect(main, startsWith("import 'dart:async';"));
    });

    test('is left alone when main() has an unknown shape', () {
      Directory('${root.path}/lib').createSync();
      const source = 'int run() => 0;\n';
      File('${root.path}/lib/main.dart').writeAsStringSync(source);

      generate({'dev'});

      expect(read('lib/main.dart'), source);
    });
  });

  group('second run', () {
    test('changes no file and reports everything as skipped', () {
      Directory('${root.path}/lib').createSync();
      File('${root.path}/lib/main.dart').writeAsStringSync('void main() {}\n');
      generate({'dev', 'prod'});
      final first = libSnapshot();

      final result = generate({'dev', 'prod'});

      expect(libSnapshot(), first);
      expect(result.createdFiles, isEmpty);
      expect(result.allSkipped, isTrue);
    });

    test('does not overwrite a customised flavors.dart', () {
      generate({'dev'});
      File('${root.path}/lib/flavors.dart').writeAsStringSync('// custom\n');

      generate({'dev'});

      expect(read('lib/flavors.dart'), '// custom\n');
    });

    test('adds a newly added flavor to a generated flavors.dart', () {
      generate({'dev'});
      final result = generate({'dev', 'prod'});
      expect(result.createdFiles, [
        'lib/flavors.dart (updated)',
        'lib/main_prod.dart',
      ]);
      expect(result.skippedFiles, ['lib/main_dev.dart']);
      expect(result.missingEnumValues, isEmpty);
      expect(
        read('lib/flavors.dart'),
        contains('enum Flavor {\n  dev,\n  prod,\n}'),
      );
      expect(read('lib/flavors.dart'), contains("return 'Prod';"));
    });
    test('reports missing enum values of a user-edited flavors.dart', () {
      generate({'dev'});
      const custom = 'enum Flavor { dev }\n// custom\n';
      File('${root.path}/lib/flavors.dart').writeAsStringSync(custom);
      final result = generate({'dev', 'prod'});
      expect(read('lib/flavors.dart'), custom);
      expect(result.missingEnumValues, ['prod']);
      expect(result.createdFiles, ['lib/main_prod.dart']);
    });
  });
}
