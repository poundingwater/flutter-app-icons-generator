/// Validates flavor names before they reach file names, Gradle, Xcode scheme
/// names and Dart identifiers.
class FlavorNameValidator {
  const FlavorNameValidator._();

  /// A lowercase ASCII letter followed by letters and digits. This is valid
  /// as a Dart enum value, a Gradle flavor and an Xcode scheme suffix, and
  /// cannot contain path separators, spaces or shell metacharacters.
  static final RegExp pattern = RegExp(r'^[a-z][a-zA-Z0-9]*$');

  /// Dart reserved words that are not usable as enum values.
  static const _reserved = {
    'default', 'new', 'class', 'enum', 'switch', 'case', 'var', 'void', //
    'null', 'true', 'false', 'in', 'is', 'as', 'if', 'else', 'for', 'while',
    'do', 'final', 'const', 'this', 'super', 'return', 'try', 'catch',
    'throw', 'with', 'break', 'continue', 'assert', 'extends', 'rethrow',
  };

  /// Returns one message per invalid name in [names].
  static List<String> findProblems(Iterable<String> names) {
    final problems = <String>[];
    for (final name in names) {
      if (!pattern.hasMatch(name)) {
        problems.add(
          'flavor name "$name" is invalid. Use a lowercase letter followed '
          'by letters and digits only (for example "dev" or "stagingEu")',
        );
      } else if (_reserved.contains(name)) {
        problems.add('flavor name "$name" is a reserved Dart keyword');
      }
    }
    return problems;
  }
}
