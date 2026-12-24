import 'package:flutter_app_icons_generator/src/platforms/android/android_manifest_updater.dart';
import 'package:test/test.dart';

void main() {
  const updater = AndroidManifestUpdater();
  const icon = 'android:icon="@mipmap/ic_launcher"';

  String manifest(String applicationAttrs) =>
      '''<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- keep me -->
    <application$applicationAttrs>
        <activity android:name=".MainActivity" android:icon="@drawable/other"/>
    </application>
</manifest>
''';

  test('adds android:icon when missing', () {
    final input = manifest('\n        android:label="app"');
    final output = updater.ensureIconAttribute(input);
    expect(output, contains(icon));
    expect(output, contains('android:label="app"'));
    expect(output, contains('<!-- keep me -->'));
    expect(output, contains('android:icon="@drawable/other"'));
    expect(updater.ensureIconAttribute(output), output);
  });

  test('replaces a different value only on <application>', () {
    final input = manifest(' android:icon="@drawable/old" android:label="a"');
    final output = updater.ensureIconAttribute(input);
    expect(output, contains(icon));
    expect(output, isNot(contains('@drawable/old')));
    expect(output, contains('android:label="a"'));
    expect(output, contains('android:icon="@drawable/other"'));
    expect(output, contains('<!-- keep me -->'));
    expect(updater.ensureIconAttribute(output), output);
  });

  test('leaves a correct manifest byte-identical', () {
    final input = manifest('\n        android:label="a"\n        $icon');
    expect(updater.ensureIconAttribute(input), input);
  });

  test('handles a multi-line application tag', () {
    final input = manifest('\n  android:label="a"\n  android:name="x"\n');
    final output = updater.ensureIconAttribute(input);
    expect(output, contains(icon));
    expect(output, contains('android:name="x"'));
  });

  test('ignores an "<application" inside a comment', () {
    const input =
        '<manifest><!-- <application android:icon="x"> -->'
        '<application android:label="a"/></manifest>';
    final output = updater.ensureIconAttribute(input);
    expect(output, contains('<!-- <application android:icon="x"> -->'));
    expect(output, contains(icon));
  });

  test('returns invalid XML and missing application unchanged', () {
    expect(
      updater.ensureIconAttribute('<manifest><application'),
      '<manifest><application',
    );
    const noApp = '<manifest/>';
    expect(updater.ensureIconAttribute(noApp), noApp);
  });
}
