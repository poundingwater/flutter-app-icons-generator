import 'dart:io' hide Platform;

import 'package:flutter_app_icons_generator/src/cli/logger.dart';
import 'package:flutter_app_icons_generator/src/config/config_model.dart';
import 'package:flutter_app_icons_generator/src/config/config_resolver.dart';
import 'package:flutter_app_icons_generator/src/core/asset_cleaner.dart';
import 'package:flutter_app_icons_generator/src/core/icon_generator.dart';
import 'package:flutter_app_icons_generator/src/core/platform_updater.dart';
import 'package:flutter_app_icons_generator/src/core/splash_generator.dart';
import 'package:flutter_app_icons_generator/src/shared/constants.dart';
import 'package:flutter_app_icons_generator/src/shared/exceptions.dart';

/// Cleans, generates and updates assets for one platform/flavor combination.
class PlatformProcessor {
  /// Creates a processor; omitted dependencies use the defaults.
  PlatformProcessor({
    required AssetCleaner assetCleaner,
    required Map<Platform, IconGenerator> iconGenerators,
    required Map<Platform, PlatformUpdater> platformUpdaters,
    required Map<Platform, SplashGenerator> splashGenerators,
  }) : _assetCleaner = assetCleaner,
       _iconGenerators = iconGenerators,
       _platformUpdaters = platformUpdaters,
       _splashGenerators = splashGenerators;

  final AssetCleaner _assetCleaner;
  final Map<Platform, IconGenerator> _iconGenerators;
  final Map<Platform, PlatformUpdater> _platformUpdaters;
  final Map<Platform, SplashGenerator> _splashGenerators;

  /// Processes a single platform for a specific configuration.
  Future<bool> process({
    required Platform platform,
    required IconConfig iconConfig,
    required SplashConfig? splashConfig,
    required String? flavorName,
    required String projectRoot,
    required Logger logger,
    required List<PlatformGenerationException> errors,
  }) async {
    final resolvedIcon = ConfigResolver.resolve(iconConfig, platform);

    // Validate sources
    if (resolvedIcon.foregroundPath == null) {
      logger.fatalError(
        'No icon source configured for ${platform.name}${flavorName != null ? ' (flavor: $flavorName)' : ''}.',
      );
      return false;
    }
    final foregroundFile = File(resolvedIcon.foregroundPath!);
    if (!foregroundFile.existsSync()) {
      logger.fatalError(
        'Source image not found: ${resolvedIcon.foregroundPath}',
      );
      return false;
    }
    if (resolvedIcon.background is BackgroundImage) {
      final bgPath = (resolvedIcon.background! as BackgroundImage).imagePath;
      final bgFile = File(bgPath);
      if (!bgFile.existsSync()) {
        logger.fatalError('Background image not found: $bgPath');
        return false;
      }
    }

    final platformLogName = flavorName != null
        ? '${platform.name} [$flavorName]'
        : platform.name;

    try {
      logger.info('Running for $platformLogName...');

      await _assetCleaner.clean(platform, projectRoot, flavorName: flavorName);
      logger.verbose('  Cleaned old assets for $platformLogName');

      final generator = _iconGenerators[platform];
      if (generator != null) {
        await generator.generate(
          resolvedIcon,
          projectRoot,
          flavorName: flavorName,
        );
        logger.verbose('  Generated icons for $platformLogName');
      }

      final updater = _platformUpdaters[platform];
      if (updater != null) {
        await updater.update(projectRoot, flavorName: flavorName);
        logger.verbose('  Updated config for $platformLogName');
      }

      if (splashConfig != null) {
        final splashGenerator = _splashGenerators[platform];
        if (splashGenerator != null) {
          await splashGenerator.generate(
            splashConfig,
            projectRoot,
            flavorName: flavorName,
          );
          logger.verbose('  Generated splash for $platformLogName');
        }
      }

      logger.info('✓ Completed $platformLogName');
      return true;
    } on Exception catch (e) {
      final platformError = PlatformGenerationException(
        platform: platform,
        error: e.toString(),
      );
      errors.add(platformError);
      logger.platformError(platform, platformError.error);
      return false;
    }
  }
}
