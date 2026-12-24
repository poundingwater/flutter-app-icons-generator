import 'dart:io' hide Platform;

import 'package:flutter_app_icons_generator/src/cli/git_status_step.dart';
import 'package:flutter_app_icons_generator/src/cli/pipeline_step.dart';
import 'package:test/test.dart';

import '../helpers/pipeline_fakes.dart';

void main() {
  late Directory root;
  late RecordingLogger logger;

  setUp(() {
    root = Directory.systemTemp.createTempSync('git_status_step_test_');
    Directory('${root.path}/android').createSync();
    logger = RecordingLogger();
  });
  tearDown(() => root.deleteSync(recursive: true));

  PipelineContext context() =>
      PipelineContext(projectRoot: root.path, logger: logger);

  test('warns when native directories are dirty', () async {
    await GitStatusStep(
      skip: false,
      runner: (_, _) => ' M android/app/build.gradle\n',
    ).run(context());
    expect(logger.infos.join('\n'), contains('Uncommitted changes'));
  });

  test('stays silent when clean, unknown, or skipped', () async {
    await GitStatusStep(skip: false, runner: (_, _) => '').run(context());
    await GitStatusStep(skip: false, runner: (_, _) => null).run(context());
    await GitStatusStep(skip: true, runner: (_, _) => ' M x').run(context());
    expect(logger.infos, isEmpty);
  });
}
