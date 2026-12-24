import 'package:args/args.dart';
import 'package:flutter_app_icons_generator/src/cli/arg_parser.dart';
import 'package:test/test.dart';

void main() {
  final parser = CliArgParser().build();

  group('defaults', () {
    test('all flags are off and project-root is unset', () {
      final args = parser.parse([]);

      expect(args['init'], isFalse);
      expect(args['verbose'], isFalse);
      expect(args['help'], isFalse);
      expect(args['skip-git-check'], isFalse);
      expect(args['project-root'], isNull);
    });
  });

  group('flags and options', () {
    test('parses long and short forms', () {
      final long = parser.parse(['--verbose', '--help', '--init']);
      expect(long['verbose'], isTrue);
      expect(long['help'], isTrue);
      expect(long['init'], isTrue);

      final short = parser.parse(['-v', '-h']);
      expect(short['verbose'], isTrue);
      expect(short['help'], isTrue);
    });

    test(
      'reads project-root as --project-root=x, --project-root x and -p x',
      () {
        expect(parser.parse(['--project-root=/a'])['project-root'], '/a');
        expect(parser.parse(['--project-root', '/b'])['project-root'], '/b');
        expect(parser.parse(['-p', '/c'])['project-root'], '/c');
      },
    );
  });

  group('invalid input', () {
    test('rejects an unknown flag', () {
      expect(() => parser.parse(['--nope']), throwsFormatException);
    });

    test('rejects an unknown short flag', () {
      expect(() => parser.parse(['-x']), throwsFormatException);
    });

    test('rejects project-root without a value', () {
      expect(() => parser.parse(['--project-root']), throwsFormatException);
    });

    test('rejects a value on a flag', () {
      expect(() => parser.parse(['--verbose=yes']), throwsFormatException);
    });

    test('keeps stray positional arguments in rest', () {
      final ArgResults args = parser.parse(['extra']);
      expect(args.rest, ['extra']);
    });
  });

  group('usage', () {
    test('documents every option', () {
      final usage = parser.usage;

      for (final name in ['init', 'verbose', 'help', 'project-root']) {
        expect(usage, contains('--$name'));
      }
      expect(usage, contains('-v'));
      expect(usage, contains('-h'));
      expect(usage, contains('-p'));
    });
  });
}
