import 'pbxproj_build_settings.dart';
import 'pbxproj_file.dart';

/// Points the app target's build configurations at an asset catalog icon.
class PbxprojAppIconSetting {
  /// Creates the helper. [addIfMissing] adds the setting to configurations
  /// that lack it, instead of only correcting existing values.
  const PbxprojAppIconSetting({this.addIfMissing = false});

  static const _key = 'ASSETCATALOG_COMPILER_APPICON_NAME';

  /// Whether to add the setting where it is absent.
  final bool addIfMissing;

  /// Sets `ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon` on the Runner
  /// target's build configurations in the pbxproj at [path].
  ///
  /// Other targets (RunnerTests, extensions) are left untouched. The file is
  /// only written when something changed.
  void apply(String path, {String iconName = 'AppIcon'}) {
    final pbx = PbxprojFile.load(path);
    final target = pbx.findNativeTarget();
    if (target == null) return;
    var changed = false;
    for (final config in pbx.buildConfigurations(target)) {
      final current = pbx.getBuildSetting(config, _key);
      if (current == iconName) continue;
      if (current == null && !addIfMissing) continue;
      changed = pbx.setBuildSetting(config, _key, iconName) || changed;
    }
    if (changed) pbx.save();
  }
}
