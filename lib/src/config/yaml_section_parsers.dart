import 'package:yaml/yaml.dart';

import 'package:flutter_app_icons_generator/src/config/config_model.dart';
import 'package:flutter_app_icons_generator/src/shared/constants.dart';
import 'package:flutter_app_icons_generator/src/shared/exceptions.dart';

/// Parses the `splash` and `platforms` sections of the YAML config.
abstract final class YamlSectionParsers {
  /// Parses the optional `splash` section of the YAML config.
  static SplashConfig? parseSplash(YamlMap yaml) {
    final splashNode = yaml['splash'];
    if (splashNode == null) return null;
    if (splashNode is! YamlMap) {
      throw ConfigParseException('Expected "splash" to be a map');
    }

    final imagePath = splashNode['image'] as String?;
    if (imagePath == null) {
      throw ConfigValidationException(['splash.image']);
    }

    final backgroundColor = splashNode['background_color'] as String?;

    return SplashConfig(imagePath: imagePath, backgroundColor: backgroundColor);
  }

  /// Parses the optional `platforms` list.
  /// Defaults to android and ios if omitted.
  static Set<Platform> parsePlatforms(YamlMap yaml) {
    final platformsNode = yaml['platforms'];
    if (platformsNode == null) {
      return const {Platform.android, Platform.ios};
    }

    if (platformsNode is! YamlList) {
      throw ConfigParseException('Expected "platforms" to be a list');
    }

    final platforms = <Platform>{};
    for (final entry in platformsNode) {
      final name = entry.toString().toLowerCase();
      final matched = Platform.values.where((p) => p.name == name);
      if (matched.isEmpty) {
        throw ConfigParseException(
          'Unknown platform "$name". '
          'Supported: ${Platform.values.map((p) => p.name).join(", ")}',
        );
      }
      platforms.add(matched.first);
    }

    return platforms;
  }
}
