import 'dart:io';
import 'package:flutter_app_icons_generator/src/core/flavor_aware_updater.dart';
import 'package:flutter_app_icons_generator/src/flavors/flavor_model.dart';
import 'package:flutter_app_icons_generator/src/platforms/android/android_gradle_groovy_patcher.dart';
import 'package:flutter_app_icons_generator/src/platforms/android/android_gradle_kts_patcher.dart';
import 'package:flutter_app_icons_generator/src/platforms/android/android_manifest_updater.dart';

/// Android platform configuration updater.
///
/// Ensures the `AndroidManifest.xml` references `@mipmap/ic_launcher`
/// as the application icon after icon generation, and configures
/// `productFlavors` in `build.gradle.kts` when flavors are used.
class AndroidUpdater implements FlavorAwareUpdater {
  static const _manifestUpdater = AndroidManifestUpdater();
  static const _ktsPatcher = AndroidGradleKtsPatcher();
  static const _groovyPatcher = AndroidGradleGroovyPatcher();

  /// Path to `AndroidManifest.xml` relative to the project root.
  String _getManifestPath(String? flavorName) =>
      'android/app/src/${flavorName ?? "main"}/AndroidManifest.xml';

  @override
  Future<void> update(String projectRoot, {String? flavorName}) async {
    final manifestFile = File('$projectRoot/${_getManifestPath(flavorName)}');
    if (!manifestFile.existsSync()) {
      // Platform may not be initialized — nothing to update.
      return;
    }

    final content = manifestFile.readAsStringSync();
    final updatedContent = _manifestUpdater.ensureIconAttribute(content);
    if (updatedContent != content) {
      manifestFile.writeAsStringSync(updatedContent);
    }
  }

  @override
  Future<void> configureFlavors(
    String projectRoot,
    Map<String, FlavorConfig> flavors,
  ) => configureProductFlavors(projectRoot, flavors);

  /// Configures `productFlavors` in `build.gradle.kts` for all flavors.
  ///
  /// This should be called once after all flavor icons have been generated.
  /// It adds a `flavorDimensions` declaration and a `productFlavors` block
  /// with each flavor's `applicationId`. Falls back to Groovy
  /// `build.gradle` when no Kotlin script exists.
  Future<void> configureProductFlavors(
    String projectRoot,
    Map<String, FlavorConfig> flavors,
  ) async {
    final ktsFile = File('$projectRoot/android/app/build.gradle.kts');
    if (ktsFile.existsSync()) {
      ktsFile.writeAsStringSync(
        _ktsPatcher.patch(ktsFile.readAsStringSync(), flavors),
      );
      return;
    }
    final groovyFile = File('$projectRoot/android/app/build.gradle');
    if (groovyFile.existsSync()) {
      groovyFile.writeAsStringSync(
        _groovyPatcher.patch(groovyFile.readAsStringSync(), flavors),
      );
    }
  }
}
