/// Flutter App Icons Generator - Platform-specific app icon and splash screen generator.
///
/// A Dart CLI tool that generates correctly sized, optimized,
/// standards-compliant icon and splash screen assets for iOS, Android,
/// macOS, Linux, Windows, and Web from a single YAML configuration file.
///
/// This library exposes the configuration model, parsers, generator
/// interfaces and exceptions for programmatic use. The command-line
/// pipeline, console printers and file patchers are internal and may change
/// without notice.
library;

export 'src/cli/logger.dart';
export 'src/config/config_model.dart';
export 'src/config/config_parser.dart';
export 'src/config/yaml_config_parser.dart';
export 'src/core/asset_cleaner.dart';
export 'src/core/icon_generator.dart';
export 'src/core/image_optimizer.dart';
export 'src/core/image_processor.dart';
export 'src/core/platform_updater.dart';
export 'src/core/splash_generator.dart';
export 'src/flavors/flavor_model.dart';
export 'src/flavors/flavor_parser.dart';
export 'src/shared/constants.dart' show Platform;
export 'src/shared/exceptions.dart';
