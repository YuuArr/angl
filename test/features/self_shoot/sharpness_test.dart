import 'dart:io';
import 'dart:typed_data';

import 'package:angl/features/self_shoot/sharpness.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

Uint8List _image(int w, int h, int Function(int x, int y) value) =>
    Uint8List.fromList([
      for (var y = 0; y < h; y++)
        for (var x = 0; x < w; x++) value(x, y),
    ]);

void main() {
  const w = 32;
  const h = 32;

  test('a flat grey image has zero sharpness', () {
    expect(laplacianVariance(_image(w, h, (_, _) => 128), w, h), 0);
  });

  test('crisp edges score higher than soft gradients', () {
    final crisp = _image(w, h, (x, y) => (x ~/ 4 + y ~/ 4).isEven ? 0 : 255);
    final soft = _image(w, h, (x, y) => (x * 255 ~/ w));

    expect(
      laplacianVariance(crisp, w, h),
      greaterThan(laplacianVariance(soft, w, h)),
    );
  });

  test('indexOfSharpest picks the highest score and ignores failures', () {
    expect(indexOfSharpest([3.0, null, 9.5, 1.2]), 2);
  });

  test('indexOfSharpest returns null when nothing could be scored', () {
    expect(indexOfSharpest([null, null]), isNull);
    expect(indexOfSharpest([]), isNull);
  });

  test('pickSharpest picks the detailed photo over the flat one', () async {
    final dir = Directory.systemTemp.createTempSync('angl_sharp');
    addTearDown(() => dir.deleteSync(recursive: true));
    final flat = img.Image(width: 400, height: 300);
    final detailed = img.Image(width: 400, height: 300);
    for (final p in detailed) {
      final on = (p.x ~/ 4 + p.y ~/ 4).isEven;
      p.setRgb(on ? 255 : 0, on ? 255 : 0, on ? 255 : 0);
    }
    final paths = [
      for (final (i, image) in [flat, detailed, flat].indexed)
        (File(
          '${dir.path}/$i.jpg',
        )..writeAsBytesSync(img.encodeJpg(image))).path,
    ];
    File('${dir.path}/rusak.jpg').writeAsBytesSync([1, 2, 3]);

    expect(await pickSharpest(paths), 1);
    expect(await pickSharpest(['${dir.path}/rusak.jpg']), isNull);
  });
}
