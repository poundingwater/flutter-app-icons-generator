import 'package:flutter_app_icons_generator/src/platforms/android/android_colors_xml_editor.dart';
import 'package:test/test.dart';

void main() {
  const editor = AndroidColorsXmlEditor();

  test('updates an existing entry and keeps the rest', () {
    const input = '''<resources>
    <!-- brand -->
    <color name="ic_launcher_background">#000000</color>
    <color name="other">#111111</color>
</resources>
''';
    final output = editor.setLauncherBackground(input, '#FFFFFF');
    expect(output, input.replaceFirst('#000000', '#FFFFFF'));
    expect(editor.setLauncherBackground(output, '#FFFFFF'), output);
  });

  test('appends an entry when missing', () {
    const input =
        '<resources>\n    <color name="other">#111111</color>\n</resources>\n';
    final output = editor.setLauncherBackground(input, '#FFFFFF');
    expect(
      output,
      '<resources>\n    <color name="other">#111111</color>\n'
      '    <color name="ic_launcher_background">#FFFFFF</color>\n</resources>\n',
    );
    expect(editor.setLauncherBackground(output, '#FFFFFF'), output);
  });

  test('returns invalid or non-resources content unchanged', () {
    expect(editor.setLauncherBackground('<resources>', '#FFF'), '<resources>');
    expect(editor.setLauncherBackground('<a/>', '#FFF'), '<a/>');
  });
}
