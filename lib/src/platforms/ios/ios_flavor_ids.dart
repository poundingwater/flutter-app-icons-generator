/// Build modes cloned for every flavor.
const iosFlavorModes = ['Debug', 'Release', 'Profile'];

/// `PBXFileReference` fields of the xcconfig for [mode] and [flavor].
Map<String, Object> iosXcconfigFields(String mode, String flavor) => {
  'lastKnownFileType': 'text.xcconfig',
  'name': '$mode-$flavor.xcconfig',
  'path': 'Flutter/$mode-$flavor.xcconfig',
  'sourceTree': 'SOURCE_ROOT',
};

/// Deterministic pbxproj IDs for all artifacts of a single flavor.
class IosFlavorIds {
  /// Derives all IDs for [flavor].
  IosFlavorIds(String flavor)
    : projectDebug = _hash(flavor, 'project', 'debug'),
      projectRelease = _hash(flavor, 'project', 'release'),
      projectProfile = _hash(flavor, 'project', 'profile'),
      targetDebug = _hash(flavor, 'target', 'debug'),
      targetRelease = _hash(flavor, 'target', 'release'),
      targetProfile = _hash(flavor, 'target', 'profile'),
      debugXcconfigRef = _hash(flavor, 'fileref', 'debug'),
      releaseXcconfigRef = _hash(flavor, 'fileref', 'release'),
      profileXcconfigRef = _hash(flavor, 'fileref', 'profile');

  /// Project-level Debug configuration ID.
  final String projectDebug;

  /// Project-level Release configuration ID.
  final String projectRelease;

  /// Project-level Profile configuration ID.
  final String projectProfile;

  /// Target-level Debug configuration ID.
  final String targetDebug;

  /// Target-level Release configuration ID.
  final String targetRelease;

  /// Target-level Profile configuration ID.
  final String targetProfile;

  /// Debug xcconfig file reference ID.
  final String debugXcconfigRef;

  /// Release xcconfig file reference ID.
  final String releaseXcconfigRef;

  /// Profile xcconfig file reference ID.
  final String profileXcconfigRef;

  /// Generates a deterministic 24-character hex ID.
  ///
  /// Uses FNV-1a hashing to produce stable IDs across repeated runs,
  /// preventing duplicate entries in the pbxproj.
  static String _hash(String flavor, String scope, String mode) {
    final input = 'faig_ios_${flavor}_${scope}_$mode';
    var h = 0x811c9dc5;
    for (var i = 0; i < input.length; i++) {
      h ^= input.codeUnitAt(i);
      h = (h * 0x01000193) & 0xFFFFFFFF;
    }
    final h2 = (h * 0x5bd1e995) & 0xFFFFFFFF;
    final h3 = (h * 0x1b873593) & 0xFFFFFFFF;
    return '${h.toRadixString(16).padLeft(8, '0')}'
            '${h2.toRadixString(16).padLeft(8, '0')}'
            '${h3.toRadixString(16).padLeft(8, '0')}'
        .toUpperCase();
  }

  /// ID of the cloned PBXProject configuration for [mode].
  String project(String mode) => switch (mode) {
    'Debug' => projectDebug,
    'Release' => projectRelease,
    _ => projectProfile,
  };

  /// ID of the cloned Runner target configuration for [mode].
  String target(String mode) => switch (mode) {
    'Debug' => targetDebug,
    'Release' => targetRelease,
    _ => targetProfile,
  };

  /// ID of the xcconfig `PBXFileReference` for [mode].
  String xcconfigRef(String mode) => switch (mode) {
    'Debug' => debugXcconfigRef,
    'Release' => releaseXcconfigRef,
    _ => profileXcconfigRef,
  };
}
