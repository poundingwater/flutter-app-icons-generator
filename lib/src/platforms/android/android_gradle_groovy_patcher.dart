import 'package:flutter_app_icons_generator/src/flavors/flavor_model.dart';
import 'package:flutter_app_icons_generator/src/platforms/android/android_gradle_utils.dart';

/// Patches Groovy `build.gradle` content with `productFlavors`.
///
/// Gradle scripts are not XML, so this stays text-based.
class AndroidGradleGroovyPatcher {
  /// Creates an [AndroidGradleGroovyPatcher].
  const AndroidGradleGroovyPatcher();

  /// Returns [content] with a `productFlavors` block for [flavors].
  ///
  /// Updates an existing block when present, otherwise inserts a new one.
  String patch(String content, Map<String, FlavorConfig> flavors) {
    return content.contains('productFlavors')
        ? _updateExisting(content, flavors)
        : _insert(content, flavors);
  }

  /// Inserts a Groovy-style `productFlavors` block.
  String _insert(String content, Map<String, FlavorConfig> flavors) {
    return insertAfterDefaultConfig(content, _buildBlock(flavors)) ?? content;
  }

  /// Updates an existing Groovy-style `productFlavors` block.
  String _updateExisting(String content, Map<String, FlavorConfig> flavors) {
    // Remove the existing flavorDimensions line (its own line only, so the
    // spacing around the block is the same after every run).
    content = content.replaceAll(
      RegExp(r'''[ \t]*flavorDimensions\s+['"][^'"]*['"][ \t]*\r?\n?'''),
      '',
    );
    // Brace-counting handles arbitrarily nested flavor entries.
    content = removeBlockByBraceCounting(content, 'productFlavors');
    return insertAfterDefaultConfig(content, _buildBlock(flavors)) ?? content;
  }

  /// Builds the Groovy `productFlavors` block string.
  String _buildBlock(Map<String, FlavorConfig> flavors) {
    final buffer = StringBuffer();
    buffer.writeln('    flavorDimensions "app"');
    buffer.writeln('    productFlavors {');
    for (final entry in flavors.entries) {
      final name = entry.key;
      final config = entry.value;
      buffer.writeln('        $name {');
      buffer.writeln('            dimension "app"');
      buffer.writeln('            applicationId "${config.bundleIdentifier}"');
      buffer.writeln('        }');
    }
    buffer.writeln('    }');
    return buffer.toString();
  }
}
