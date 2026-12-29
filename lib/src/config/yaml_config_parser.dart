import 'dart:io';

import 'package:flutter_app_icons_generator/src/config/config_model.dart';
import 'package:flutter_app_icons_generator/src/config/config_parser.dart';
import 'package:flutter_app_icons_generator/src/config/yaml_icon_section_parser.dart';
import 'package:flutter_app_icons_generator/src/config/yaml_section_parsers.dart';
import 'package:flutter_app_icons_generator/src/flavors/flavor_model.dart';
import 'package:flutter_app_icons_generator/src/flavors/flavor_parser.dart';
import 'package:flutter_app_icons_generator/src/shared/exceptions.dart';
import 'package:yaml/yaml.dart';

/// Default config file name looked up in the project root.
const String _configFileName = 'flutter_app_icons_generator.yml';

/// Concrete implementation of [ConfigParser] that reads and validates
/// a `flutter_app_icons_generator.yml` file using the `yaml` package.
class YamlConfigParser implements ConfigParser {
  /// Creates a [YamlConfigParser].
  const YamlConfigParser();

  @override
  Future<AppIconsConfig> parse(String projectRoot) async {
    final configPath = '$projectRoot/$_configFileName';
    final file = File(configPath);

    if (!file.existsSync()) {
      throw ConfigNotFoundException(configPath);
    }

    final content = await file.readAsString();

    final YamlMap yaml;
    try {
      final parsed = loadYaml(content);
      if (parsed is! YamlMap) {
        throw ConfigParseException('Expected a YAML map at root level');
      }
      yaml = parsed;
    } on YamlException catch (e) {
      final line = e.span?.start.line;
      throw ConfigParseException(
        e.message,
        lineNumber: line != null ? line + 1 : null,
      );
    }

    return _buildConfig(yaml);
  }

  /// Constructs an [AppIconsConfig] from the parsed YAML map.
  AppIconsConfig _buildConfig(YamlMap yaml) {
    // Determine if we have flavors. If flavors are present, root icon/splash
    // are only required if there's an unflavored platform, but for simplicity
    // we can parse them if they exist.
    IconConfig? iconConfig;
    try {
      iconConfig = YamlIconSectionParser.parseIcon(yaml);
    } catch (e) {
      // If flavors exist, we can ignore the missing root icon error.
      // But we need to ensure at least flavors exist.
    }

    final splashConfig = YamlSectionParsers.parseSplash(yaml);
    final platforms = YamlSectionParsers.parsePlatforms(yaml);

    var flavors = FlavorParser.parseFlavors(
      yaml,
      parseIcon: YamlIconSectionParser.parseIcon,
      parseSplash: YamlSectionParsers.parseSplash,
    );
    // Flavors inherit foreground_padding from the top-level icon.
    final baseIcon = iconConfig;
    if (baseIcon != null) {
      flavors = {
        for (final e in flavors.entries)
          e.key: FlavorConfig(
            icon: e.value.icon.withPaddingDefaultsFrom(baseIcon),
            bundleIdentifier: e.value.bundleIdentifier,
            splash: e.value.splash,
          ),
      };
    }

    if (iconConfig == null && flavors.isEmpty) {
      throw ConfigValidationException(['icon']);
    }

    // Default icon config if missing (only allowed when flavors are present
    // and all platforms support flavors)
    iconConfig ??= const IconConfig();

    return AppIconsConfig(
      icon: iconConfig,
      splash: splashConfig,
      flavors: flavors,
      platforms: platforms,
    );
  }
}
