/// Build modes cloned for every flavor.
const macosFlavorModes = ['Debug', 'Release', 'Profile'];

/// Whether [productType] is a target embedded in the app, such as an app
/// extension.
bool isMacosEmbeddedProductType(String? productType) =>
    productType != null &&
    (productType.contains('app-extension') ||
        productType.contains('extensionkit-extension') ||
        productType.contains('xpc-service'));

/// Deterministic pbxproj object IDs for one macOS flavor.
///
/// The same flavor always gets the same IDs, so running the tool twice
/// writes identical files.
class MacosFlavorIds {
  /// Derives the IDs for [flavor].
  MacosFlavorIds(this.flavor);

  /// The flavor these IDs belong to.
  final String flavor;

  /// ID of the cloned PBXProject configuration for [mode].
  String project(String mode) => _hash('project', mode);

  /// ID of the cloned Runner target configuration for [mode].
  String target(String mode) => _hash('target', mode);

  /// ID of the cloned configuration of the embedded target [targetId].
  String embedded(String targetId, String mode) => _hash('ext_$targetId', mode);

  /// ID of the xcconfig `PBXFileReference` for [mode].
  String xcconfigRef(String mode) => _hash('fileref', mode);

  String _hash(String scope, String mode) {
    final input = 'faig_macos_${flavor}_${scope}_${mode.toLowerCase()}';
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
}
