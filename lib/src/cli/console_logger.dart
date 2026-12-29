import 'dart:io' as io;

import 'package:flutter_app_icons_generator/src/cli/logger.dart';
import 'package:flutter_app_icons_generator/src/shared/constants.dart';

/// Concrete implementation of [Logger] that writes to stdout/io.stderr.
///
/// Uses color and bold text only when attached to a terminal that supports
/// ANSI escapes and `NO_COLOR` is unset. Piped output stays plain text.
class ConsoleLogger implements Logger {
  /// Creates a [ConsoleLogger] with optional verbose output.
  ///
  /// [useColor] overrides terminal detection (for tests).
  ConsoleLogger({bool verbose = false, bool? useColor})
    : _verbose = verbose,
      _color = useColor ?? _detectColor();

  /// Whether verbose output is enabled.
  final bool _verbose;
  final bool _color;

  /// True when the last stdout line was blank (or nothing was printed yet).
  /// Used to collapse consecutive blank lines into one.
  bool _atBlank = true;

  void _out(String line) {
    if (line.isEmpty) {
      if (_atBlank) return;
      _atBlank = true;
    } else {
      _atBlank = false;
    }
    io.stdout.writeln(line);
  }

  static bool _detectColor() =>
      io.stdout.hasTerminal &&
      io.stdout.supportsAnsiEscapes &&
      !io.Platform.environment.containsKey('NO_COLOR');

  String _style(String text, String code) =>
      _color ? '\x1B[${code}m$text\x1B[0m' : text;

  String _dim(String text) => _style(text, '2');

  /// Indents continuation lines of [text] under the first line.
  String _indent(String text, String pad) => text.replaceAll('\n', '\n$pad');

  @override
  void platformStart(Platform platform) =>
      _out('  ${_dim('…')} ${platform.name}');

  @override
  void fileGenerated(String path) {
    if (_verbose) _out(_dim('    $path'));
  }

  @override
  void platformComplete(Platform platform) => success(platform.name);

  @override
  void summary(int totalFiles, Duration elapsed) {
    final seconds = (elapsed.inMilliseconds / 1000).toStringAsFixed(1);
    final noun = totalFiles == 1 ? 'target' : 'targets';
    _out('');
    _out(
      _style('✨ Done', '1;32') +
          _dim(' · generated $totalFiles $noun in ${seconds}s'),
    );
  }

  @override
  void platformError(Platform platform, String message) =>
      io.stderr.writeln('  ${_style('✗', '31')} ${platform.name}: $message');

  @override
  void fatalError(String message) =>
      io.stderr.writeln('${_style('✗ Error:', '1;31')} $message');

  @override
  void info(String message) => _out(message);

  @override
  void verbose(String message) {
    if (_verbose) _out(_dim(message));
  }

  @override
  void heading(String title) {
    _out('');
    _out(_style(title, '1'));
  }

  @override
  void success(String message) => _out('  ${_style('✓', '32')} $message');

  @override
  void warning(String message, {List<String> details = const []}) {
    _out('${_style('⚠', '33')} ${_style(message, '1')}');
    for (final detail in details) {
      _out(detail.isEmpty ? '' : _dim('  ${_indent(detail, '  ')}'));
    }
    _out('');
  }

  @override
  void notice(String message) {
    _out('${_style('ℹ', '36')} ${_indent(message, '  ')}');
    _out('');
  }

  @override
  void listItem(String text) => _out('  ${_dim('•')} $text');

  @override
  void prompt(String message) {
    io.stdout.write(message);
    // The user's Enter ends the line, so a blank line is now needed again.
    _atBlank = false;
  }
}
