import 'dart:io';

import 'package:flutter_app_icons_generator/src/core/default_image_processor.dart';
import 'package:flutter_app_icons_generator/src/shared/exceptions.dart';
import 'package:image/image.dart' as img;
import 'package:test/test.dart';

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('image_limits_'));
  tearDown(() => dir.deleteSync(recursive: true));

  String png(int size) {
    final image = img.Image(width: size, height: size, numChannels: 4);
    final path = '${dir.path}/i$size.png';
    File(path).writeAsBytesSync(img.encodePng(image));
    return path;
  }

  test('rejects a zero-byte file with a message', () {
    final path = '${dir.path}/empty.png';
    File(path).writeAsBytesSync([]);
    expect(
      DefaultImageProcessor().loadAndValidate(path),
      throwsA(isA<ImageCorruptException>()),
    );
  });

  test('rejects a truncated PNG with a message', () {
    final path = png(1024);
    final bytes = File(path).readAsBytesSync();
    File(path).writeAsBytesSync(bytes.sublist(0, bytes.length ~/ 3));
    expect(
      DefaultImageProcessor().loadAndValidate(path),
      throwsA(isA<ImageCorruptException>()),
    );
  });

  test('rejects a file above the size cap before reading it', () {
    final path = png(1024);
    expect(
      DefaultImageProcessor(maxFileBytes: 100).loadAndValidate(path),
      throwsA(
        isA<ImageLimitException>().having(
          (e) => e.message,
          'message',
          contains('bytes'),
        ),
      ),
    );
  });

  test('rejects dimensions above the cap', () {
    final path = png(1100);
    expect(
      DefaultImageProcessor(maxDimension: 1024).loadAndValidate(path),
      throwsA(
        isA<ImageLimitException>().having(
          (e) => e.message,
          'message',
          contains('1100x1100'),
        ),
      ),
    );
  });

  test('accepts an image at the cap', () async {
    final image = await DefaultImageProcessor(
      maxDimension: 1024,
    ).loadAndValidate(png(1024));
    expect(image.width, 1024);
  });
}
