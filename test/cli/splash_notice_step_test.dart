import 'package:flutter_app_icons_generator/src/cli/pipeline_step.dart';
import 'package:flutter_app_icons_generator/src/cli/splash_notice_step.dart';
import 'package:flutter_app_icons_generator/src/config/config_model.dart';
import 'package:test/test.dart';

import '../helpers/pipeline_fakes.dart';

void main() {
  late RecordingLogger logger;

  setUp(() => logger = RecordingLogger());

  Future<void> run(AppIconsConfig config) async {
    final context = PipelineContext(projectRoot: '/tmp', logger: logger)
      ..config = config;
    await SplashNoticeStep().run(context);
  }

  const icon = IconConfig(allPlatforms: 'icon.png');

  test('reports that splash is not configured', () async {
    await run(const AppIconsConfig(icon: icon));
    expect(logger.infos.single, contains('not configured'));
  });

  test('warns that splash is experimental when configured', () async {
    await run(
      const AppIconsConfig(
        icon: icon,
        splash: SplashConfig(imagePath: 'splash.png'),
      ),
    );
    expect(logger.infos.single, contains('experimental'));
  });
}
