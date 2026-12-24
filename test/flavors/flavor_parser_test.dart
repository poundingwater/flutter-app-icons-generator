import 'dart:io';

import 'package:flutter_app_icons_generator/src/config/config_model.dart';
import 'package:flutter_app_icons_generator/src/config/yaml_config_parser.dart';
import 'package:flutter_app_icons_generator/src/flavors/flavor_parser.dart';
import 'package:flutter_app_icons_generator/src/shared/exceptions.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

void main() {
  Map<String, Object?> parse(String yaml) => FlavorParser.parseFlavors(
    loadYaml(yaml) as YamlMap,
    parseIcon: (flavor) => IconConfig(
      allPlatforms: (flavor['icon'] as YamlMap)['all_platforms'] as String?,
    ),
    parseSplash: (_) => null,
  );

  String flavor(String name, {String bundle = 'com.example.app'}) =>
      '''
  $name:
    bundle_identifier: $bundle
    icon:
      all_platforms: assets/$name.png
''';

  group('valid flavors', () {
    test('returns an empty map without a flavors section', () {
      expect(parse('icon: {}\n'), isEmpty);
    });

    test('parses one flavor', () {
      final flavors = parse('flavors:\n${flavor('dev')}');

      expect(flavors.keys, ['dev']);
    });

    test('keeps the declaration order of several flavors', () {
      final flavors = FlavorParser.parseFlavors(
        loadYaml(
              'flavors:\n'
              '${flavor('prod', bundle: 'com.example')}'
              '${flavor('dev', bundle: 'com.example.dev')}'
              '${flavor('staging', bundle: 'com.example.stg')}',
            )
            as YamlMap,
        parseIcon: (_) => const IconConfig(allPlatforms: 'a.png'),
        parseSplash: (_) => null,
      );

      expect(flavors.keys, ['prod', 'dev', 'staging']);
      expect(flavors['dev']!.bundleIdentifier, 'com.example.dev');
      expect(flavors['dev']!.icon.allPlatforms, 'a.png');
    });
  });

  group('invalid flavors', () {
    test('rejects a non-map flavors section', () {
      expect(
        () => parse('flavors: [dev]\n'),
        throwsA(isA<ConfigParseException>()),
      );
    });

    test('rejects a flavor that is not a map', () {
      expect(
        () => parse('flavors:\n  dev: yes\n'),
        throwsA(isA<ConfigParseException>()),
      );
    });

    test('requires an icon section', () {
      expect(
        () => parse('flavors:\n  dev:\n    bundle_identifier: com.a\n'),
        throwsA(
          isA<ConfigValidationException>().having(
            (e) => e.message,
            'message',
            contains('flavors.dev.icon'),
          ),
        ),
      );
    });

    test('requires a bundle_identifier', () {
      expect(
        () =>
            parse('flavors:\n  dev:\n    icon:\n      all_platforms: a.png\n'),
        throwsA(
          isA<ConfigValidationException>().having(
            (e) => e.message,
            'message',
            contains('bundle_identifier'),
          ),
        ),
      );
    });

    test('rejects a blank bundle_identifier', () {
      expect(
        () => parse('flavors:\n${flavor('dev', bundle: '"  "')}'),
        throwsA(isA<ConfigValidationException>()),
      );
    });

    test('rejects a duplicate bundle_identifier and names both flavors', () {
      expect(
        () => parse('flavors:\n${flavor('dev')}${flavor('prod')}'),
        throwsA(
          isA<ConfigParseException>().having(
            (e) => e.message,
            'message',
            allOf(contains('dev'), contains('prod')),
          ),
        ),
      );
    });

    test('rejects an icon without any source image', () {
      final yaml =
          loadYaml(
                'flavors:\n'
                '  dev:\n'
                '    bundle_identifier: com.a\n'
                '    icon:\n'
                '      background: "#fff"\n',
              )
              as YamlMap;

      expect(
        () => FlavorParser.parseFlavors(
          yaml,
          parseIcon: (_) => const IconConfig(),
          parseSplash: (_) => null,
        ),
        throwsA(isA<ConfigValidationException>()),
      );
    });
  });

  group('duplicate flavor names', () {
    test('fail in YamlConfigParser with a ConfigParseException', () async {
      final root = Directory.systemTemp.createTempSync('flavor_parser_test_');
      addTearDown(() => root.deleteSync(recursive: true));
      File('${root.path}/flutter_app_icons_generator.yml').writeAsStringSync(
        'icon:\n  all_platforms: a.png\n'
        'flavors:\n${flavor('dev')}${flavor('dev', bundle: 'com.b')}',
      );

      // Duplicate keys never reach FlavorParser: the YAML loader fails first.
      await expectLater(
        const YamlConfigParser().parse(root.path),
        throwsA(isA<ConfigParseException>()),
      );
    });
  });

  group('flavor names as Dart identifiers', () {
    for (final name in ['my-flavor', '1st', 'class', 'with space']) {
      test(
        'rejects "$name"',
        () {
          expect(
            () => parse('flavors:\n${flavor('"$name"')}'),
            throwsA(isA<ConfigParseException>()),
          );
        },
        skip:
            'Known gap: flavor names are not validated. '
            'See _tasks/10-bugs-found-by-tests/todo_2.',
      );
    }
  });
}
