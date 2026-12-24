import 'package:flutter_app_icons_generator/src/config/models/config_helpers.dart';
import 'package:flutter_app_icons_generator/src/config/models/icon_config.dart';
import 'package:flutter_app_icons_generator/src/config/models/splash_config.dart';
import 'package:flutter_app_icons_generator/src/flavors/flavor_model.dart';
import 'package:flutter_app_icons_generator/src/shared/constants.dart';

/// Root configuration model parsed from flutter_app_icons_generator.yml.
class AppIconsConfig {
  /// Creates the root icon and splash configuration.
  const AppIconsConfig({
    required this.icon,
    this.splash,
    this.flavors = const {},
    this.platforms = const {Platform.android, Platform.ios},
  });

  /// Icon configuration (required: at least one source).
  final IconConfig icon;

  /// Splash screen configuration (optional).
  final SplashConfig? splash;

  /// Map of flavor name to its configuration.
  final Map<String, FlavorConfig> flavors;

  /// Target platforms. Defaults to android and ios.
  final Set<Platform> platforms;

  /// Validates that the config has sufficient icon sources.
  ///
  /// Valid when:
  /// - [IconConfig.allPlatforms] is set, OR
  /// - [IconConfig.foregroundPath] is set (background is optional)
  bool get isValid => icon.allPlatforms != null || icon.foregroundPath != null;

  /// Creates a copy of this config with the given fields replaced.
  AppIconsConfig copyWith({
    IconConfig? icon,
    SplashConfig? splash,
    Map<String, FlavorConfig>? flavors,
    Set<Platform>? platforms,
  }) {
    return AppIconsConfig(
      icon: icon ?? this.icon,
      splash: splash ?? this.splash,
      flavors: flavors ?? this.flavors,
      platforms: platforms ?? this.platforms,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AppIconsConfig) return false;
    return icon == other.icon &&
        splash == other.splash &&
        configMapEquals(flavors, other.flavors) &&
        configSetEquals(platforms, other.platforms);
  }

  @override
  int get hashCode => Object.hash(
    icon,
    splash,
    configMapHash(flavors),
    Object.hashAllUnordered(platforms),
  );

  @override
  String toString() =>
      'AppIconsConfig(icon: $icon, splash: $splash, flavors: $flavors, platforms: $platforms)';
}
