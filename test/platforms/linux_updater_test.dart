import 'dart:io';

import 'package:flutter_app_icons_generator/src/platforms/linux/linux_updater.dart';
import 'package:test/test.dart';

import '../helpers/fixture_loader.dart';

void main() {
  late Directory project;
  late LinuxUpdater updater;

  setUp(() {
    project = FixtureLoader.createProject();
    updater = LinuxUpdater();
  });
  tearDown(() => project.deleteSync(recursive: true));

  File runner() => File('${project.path}/linux/runner/my_application.cc');
  const iconCall =
      'gtk_window_set_icon_from_file(GTK_WINDOW(window), "app_icon.png", nullptr);';

  test('fixture has no icon call before the update', () {
    expect(runner().readAsStringSync(), isNot(contains('app_icon.png')));
  });

  test('inserts the icon call after set_default_size', () async {
    await updater.update(project.path);

    final content = runner().readAsStringSync();
    expect(content, contains(iconCall));
    expect('app_icon.png'.allMatches(content), hasLength(1));
    expect(
      content.indexOf(iconCall),
      greaterThan(content.indexOf('gtk_window_set_default_size')),
    );
  });

  test('second update leaves the file unchanged', () async {
    await updater.update(project.path);
    final once = runner().readAsStringSync();

    await updater.update(project.path);

    expect(runner().readAsStringSync(), once);
  });

  test('replaces an existing icon call with a different file', () async {
    runner().writeAsStringSync(
      runner().readAsStringSync().replaceFirst(
        RegExp(r'gtk_window_set_default_size\([^;]*;'),
        'gtk_window_set_icon_from_file(GTK_WINDOW(window), "old.png", nullptr);',
      ),
    );

    await updater.update(project.path);

    final content = runner().readAsStringSync();
    // Regression: a nested `GTK_WINDOW(window)` used to end the match early
    // and leave `, "old.png", nullptr)` behind in the source.
    expect(content, contains(iconCall));
    expect(content, isNot(contains('old.png')));
    await updater.update(project.path);
    expect(runner().readAsStringSync(), content);
  });

  group('fallback anchors', () {
    const show = '  gtk_widget_show(GTK_WIDGET(window));\n';
    const decl =
        '  GtkWindow* window = GTK_WINDOW(gtk_application_window_new(application));\n';

    Future<String> run(String source) async {
      runner().writeAsStringSync(source);
      await updater.update(project.path);
      return runner().readAsStringSync();
    }

    test('inserts before gtk_widget_show without set_default_size', () async {
      final content = await run('void f() {\n$decl$show}\n');
      expect(content, contains(iconCall));
      expect(
        content.indexOf(iconCall),
        lessThan(content.indexOf('gtk_widget_show')),
      );
      expect(
        content.indexOf(iconCall),
        greaterThan(content.indexOf('GtkWindow*')),
      );
      expect(await run(content), content);
    });

    test('inserts after the window declaration without widget_show', () async {
      final content = await run('void f() {\n$decl}\n');
      expect(content, contains(iconCall));
      expect(
        content.indexOf(iconCall),
        greaterThan(content.indexOf('GtkWindow*')),
      );
      expect('app_icon.png'.allMatches(content), hasLength(1));
      expect(await run(content), content);
    });
  });

  test('skips a runner without an insertion point', () async {
    runner().writeAsStringSync('int main() { return 0; }\n');

    await updater.update(project.path);

    expect(runner().readAsStringSync(), 'int main() { return 0; }\n');
  });

  test('does nothing when the linux directory does not exist', () async {
    Directory('${project.path}/linux').deleteSync(recursive: true);

    await updater.update(project.path);

    expect(Directory('${project.path}/linux').existsSync(), isFalse);
  });
}
