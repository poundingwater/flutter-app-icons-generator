import 'dart:io';

/// Gradle build script flavors available as fixtures.
enum GradleFlavor { kts, groovy }

/// Copies native-file fixtures from `test/fixtures/` into a temp project.
///
/// `base/` holds the files shared by every project. `variants/` holds files
/// with several versions (pbxproj variants, Groovy `build.gradle`) that are
/// overlaid on top of `base/` according to the arguments.
class FixtureLoader {
  const FixtureLoader._();

  static const String _fixturesPath = 'test/fixtures';

  /// Pbxproj variants committed for both `ios/` and `macos/`.
  static const List<String> pbxprojVariants = [
    'default',
    'with_runner_tests',
    'with_extension',
    'flavored',
  ];

  /// Creates a temp Flutter project directory populated from fixtures.
  ///
  /// [iosPbxproj] and [macosPbxproj] name a file in `variants/<platform>/`
  /// without the `.pbxproj` suffix. With [gradle] set to
  /// [GradleFlavor.groovy] the Kotlin script is replaced by `build.gradle`.
  /// The caller deletes the returned directory.
  static Directory createProject({
    String iosPbxproj = 'default',
    String macosPbxproj = 'default',
    GradleFlavor gradle = GradleFlavor.kts,
  }) {
    final root = Directory.systemTemp.createTempSync('fixture_project_');
    _copyTree(Directory('$_fixturesPath/base'), root);

    _copyFile(
      '$_fixturesPath/variants/ios/$iosPbxproj.pbxproj',
      '${root.path}/ios/Runner.xcodeproj/project.pbxproj',
    );
    _copyFile(
      '$_fixturesPath/variants/macos/$macosPbxproj.pbxproj',
      '${root.path}/macos/Runner.xcodeproj/project.pbxproj',
    );
    if (gradle == GradleFlavor.groovy) {
      File('${root.path}/android/app/build.gradle.kts').deleteSync();
      _copyFile(
        '$_fixturesPath/variants/android/build.gradle',
        '${root.path}/android/app/build.gradle',
      );
    }
    return root;
  }

  /// Reads a fixture file relative to `test/fixtures/`.
  static String read(String relativePath) =>
      File('$_fixturesPath/$relativePath').readAsStringSync();

  /// Text content of every file under [root], keyed by relative path.
  static Map<String, String> snapshot(Directory root) => {
    for (final entity in root.listSync(recursive: true))
      if (entity is File)
        entity.path.substring(root.path.length): entity.readAsStringSync(),
  };

  static void _copyFile(String from, String to) {
    final source = File(from);
    if (!source.existsSync()) {
      throw ArgumentError('Fixture not found: $from');
    }
    File(to).parent.createSync(recursive: true);
    source.copySync(to);
  }

  static void _copyTree(Directory from, Directory to) {
    for (final entity in from.listSync(recursive: true)) {
      if (entity is! File) continue;
      final relative = entity.path.substring(from.path.length + 1);
      _copyFile(entity.path, '${to.path}/$relative');
    }
  }
}
