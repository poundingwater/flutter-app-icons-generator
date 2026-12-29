import 'package:flutter_app_icons_generator/src/cli/logger.dart';
import 'package:flutter_app_icons_generator/src/config/config_model.dart';
import 'package:flutter_app_icons_generator/src/core/flavor_aware_updater.dart';
import 'package:flutter_app_icons_generator/src/core/icon_generator.dart';
import 'package:flutter_app_icons_generator/src/core/splash_generator.dart';
import 'package:flutter_app_icons_generator/src/flavors/flavor_model.dart';
import 'package:flutter_app_icons_generator/src/shared/constants.dart';

/// Records every call so tests can assert what the pipeline did.
class FakeIconGenerator implements IconGenerator {
  final calls = <String>[];

  @override
  Future<void> generate(
    ResolvedIconConfig config,
    String projectRoot, {
    String? flavorName,
  }) async {
    calls.add('icon:${flavorName ?? "-"}');
  }
}

class FakeUpdater implements FlavorAwareUpdater {
  final calls = <String>[];

  @override
  Future<void> configureFlavors(
    String projectRoot,
    Map<String, FlavorConfig> flavors,
  ) async {
    calls.add('configureFlavors:${flavors.keys.join(",")}');
  }

  @override
  Future<void> update(String projectRoot, {String? flavorName}) async {
    calls.add('update:${flavorName ?? "-"}');
  }
}

class FakeSplashGenerator implements SplashGenerator {
  @override
  Future<void> generate(
    SplashConfig config,
    String projectRoot, {
    String? flavorName,
  }) async {}
}

class ThrowingIconGenerator implements IconGenerator {
  @override
  Future<void> generate(
    ResolvedIconConfig config,
    String projectRoot, {
    String? flavorName,
  }) async {
    throw Exception('boom');
  }
}

class RecordingLogger implements Logger {
  final fatal = <String>[];
  final platformErrors = <String>[];
  final infos = <String>[];
  var summaries = 0;

  @override
  void fatalError(String message) => fatal.add(message);

  @override
  void platformError(Platform platform, String message) =>
      platformErrors.add('${platform.name}: $message');

  @override
  void info(String message) => infos.add(message);

  @override
  void summary(int totalFiles, Duration elapsed) => summaries++;

  @override
  void fileGenerated(String path) {}

  @override
  void platformComplete(Platform platform) {}

  @override
  void platformStart(Platform platform) {}

  @override
  void verbose(String message) {}

  @override
  void heading(String title) {}

  @override
  void success(String message) => infos.add('✓ $message');

  @override
  void warning(String message, {List<String> details = const []}) =>
      infos.add('⚠ $message${details.map((d) => '\n$d').join()}');

  @override
  void notice(String message) => infos.add('ℹ $message');

  @override
  void prompt(String message) {}

  @override
  void listItem(String text) => infos.add('• $text');
}
