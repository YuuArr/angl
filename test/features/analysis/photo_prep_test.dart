import 'dart:typed_data';

import 'package:angl/features/analysis/photo_prep_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  test('large photo is shrunk to the upload size and keeps its shape', () {
    final big = img.encodeJpg(img.Image(width: 3000, height: 2000));

    final prepared = prepareBytes(big);

    expect(prepared, isNotNull);
    expect((prepared!.width, prepared.height), (1280, 853));
    expect(img.decodeJpg(prepared.jpeg)!.width, 1280);
  });

  test('small photo keeps its size', () {
    final small = img.encodeJpg(img.Image(width: 400, height: 600));

    expect(prepareBytes(small)!.height, 600);
  });

  test('bytes that are not an image give null', () {
    expect(prepareBytes(Uint8List.fromList([1, 2, 3])), isNull);
  });
}
