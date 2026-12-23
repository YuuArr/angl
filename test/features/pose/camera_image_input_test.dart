import 'dart:typed_data';

import 'package:angl/features/pose/camera_image_input.dart';
import 'package:flutter_test/flutter_test.dart';

/// NV21 4x2 tightly packed: 8 bytes Y, then 4 bytes VU.
Uint8List _packed() =>
    Uint8List.fromList([1, 2, 3, 4, 5, 6, 7, 8, 90, 91, 92, 93]);

void main() {
  test('tightly packed frame is passed through unchanged', () {
    final bytes = _packed();

    expect(packNv21(bytes, width: 4, height: 2, bytesPerRow: 4), same(bytes));
  });

  test('row padding is removed from both the Y and VU parts', () {
    // Stride 6: every row has 2 padding bytes (0).
    final padded = Uint8List.fromList([
      1, 2, 3, 4, 0, 0, //
      5, 6, 7, 8, 0, 0, //
      90, 91, 92, 93, 0, 0, //
    ]);

    expect(packNv21(padded, width: 4, height: 2, bytesPerRow: 6), _packed());
  });

  test('last row without trailing padding is still accepted', () {
    final padded = Uint8List.fromList([
      1, 2, 3, 4, 0, 0, //
      5, 6, 7, 8, 0, 0, //
      90, 91, 92, 93, //
    ]);

    expect(packNv21(padded, width: 4, height: 2, bytesPerRow: 6), _packed());
  });

  test('extra bytes after a packed frame are trimmed', () {
    final bytes = Uint8List.fromList([..._packed(), 0, 0, 0]);

    expect(packNv21(bytes, width: 4, height: 2, bytesPerRow: 4), _packed());
  });

  test('frame that is too short gives null', () {
    expect(
      packNv21(Uint8List(10), width: 4, height: 2, bytesPerRow: 4),
      isNull,
    );
  });
}
