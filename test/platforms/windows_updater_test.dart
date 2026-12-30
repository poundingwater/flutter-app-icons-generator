import 'dart:io';

import 'package:flutter_app_icons_generator/src/platforms/windows/windows_updater.dart';
import 'package:test/test.dart';

import '../helpers/fixture_loader.dart';

void main() {
  late Directory project;
  late WindowsUpdater updater;

  setUp(() {
    project = FixtureLoader.createProject();
    updater = WindowsUpdater();
  });
  tearDown(() => project.deleteSync(recursive: true));

  File rc() => File('${project.path}/windows/runner/Runner.rc');
  const iconLine =
      r'IDI_APP_ICON            ICON                    '
      r'"resources\\app_icon.ico"';

  test('keeps the fixture Runner.rc unchanged', () async {
    final before = rc().readAsStringSync();
    expect(before, contains(iconLine));

    await updater.update(project.path);

    expect(rc().readAsStringSync(), before);
  });

  test('replaces a different icon file and keeps the spacing', () async {
    rc().writeAsStringSync(
      rc().readAsStringSync().replaceFirst(
        r'resources\\app_icon.ico',
        r'resources\\old.ico',
      ),
    );

    await updater.update(project.path);

    final content = rc().readAsStringSync();
    expect(content, contains(iconLine));
    expect(content, isNot(contains('old.ico')));
    await updater.update(project.path);
    expect(rc().readAsStringSync(), content);
  });

  test('leaves a Runner.rc without IDI_APP_ICON unchanged', () async {
    rc().writeAsStringSync('#include "resource.h"\n');

    await updater.update(project.path);

    expect(rc().readAsStringSync(), '#include "resource.h"\n');
  });

  test('does nothing when Runner.rc does not exist', () async {
    rc().deleteSync();

    await updater.update(project.path);

    expect(rc().existsSync(), isFalse);
  });
}
