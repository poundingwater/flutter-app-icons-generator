import 'package:flutter_app_icons_generator/src/flavors/flavor_model.dart';
import 'package:flutter_app_icons_generator/src/platforms/android/android_gradle_utils.dart';

/// Patches Kotlin DSL `build.gradle.kts` content with `productFlavors`.
///
/// Gradle scripts are not XML, so this stays text-based.
class AndroidGradleKtsPatcher {
  /// Creates an [AndroidGradleKtsPatcher].
  const AndroidGradleKtsPatcher();

  /// Returns [content] with a `productFlavors` block for [flavors].
  ///
  /// Updates an existing block when present, otherwise inserts a new one.
  String patch(String content, Map<String, FlavorConfig> flavors) {
    return content.contains('productFlavors')
        ? _updateExisting(content, flavors)
        : _insert(content, flavors);
  }

  /// Inserts the `flavorDimensions` and `productFlavors` block into the
  /// `android { }` section.
  String _insert(String content, Map<String, FlavorConfig> flavors) {
    final flavorsBlock = _buildBlock(flavors);
    final inserted = insertAfterDefaultConfig(content, flavorsBlock);
    if (inserted != null) return inserted;
    // Fallback: insert before the closing brace of the `android` block.
    final androidBlockEnd = content.lastIndexOf('}');
    if (androidBlockEnd > 0) {
      return '${content.substring(0, androidBlockEnd)}$flavorsBlock\n${content.substring(androidBlockEnd)}';
    }
    return content;
  }

  /// Updates an existing `productFlavors` block.
  String _updateExisting(String content, Map<String, FlavorConfig> flavors) {
    // Remove the existing flavorDimensions line (its own line only, so the
    // spacing around the block is the same after every run).
    content = content.replaceAll(
      RegExp(r'[ \t]*flavorDimensions\s*\+?=\s*listOf\([^)]*\)[ \t]*\r?\n?'),
      '',
    );
    // Brace-counting handles arbitrarily nested `create(...)` entries.
    content = removeBlockByBraceCounting(content, 'productFlavors');
    return insertAfterDefaultConfig(content, _buildBlock(flavors)) ?? content;
  }

  /// Builds the Kotlin DSL `productFlavors` block string.
  String _buildBlock(Map<String, FlavorConfig> flavors) {
    final buffer = StringBuffer();
    buffer.writeln('    flavorDimensions += listOf("app")');
    buffer.writeln('    productFlavors {');
    for (final entry in flavors.entries) {
      final name = entry.key;
      final config = entry.value;
      buffer.writeln('        create("$name") {');
      buffer.writeln('            dimension = "app"');
      buffer.writeln(
        '            applicationId = "${config.bundleIdentifier}"',
      );
      buffer.writeln('        }');
    }
    buffer.writeln('    }');
    return buffer.toString();
  }
}
