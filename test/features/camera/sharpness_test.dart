import 'dart:typed_data';

import 'package:angl/features/camera/sharpness.dart';
import 'package:flutter_test/flutter_test.dart';

Uint8List _image(int w, int h, int Function(int x, int y) f, {int stride = 0}) {
  final rowStride = stride == 0 ? w : stride;
  final out = Uint8List(rowStride * h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      out[y * rowStride + x] = f(x, y);
    }
  }
  return out;
}

void main() {
  group('sharpnessOf', () {
    test('a flat image has no sharpness', () {
      final flat = _image(64, 48, (_, _) => 120);
      expect(
        sharpnessOf(flat, width: 64, height: 48, rowStride: 64, step: 1),
        0,
      );
    });

    test('a crisp checkerboard is sharper than a soft gradient', () {
      final crisp = _image(64, 48, (x, y) => (x + y).isEven ? 230 : 20);
      final soft = _image(64, 48, (x, _) => x * 3);
      final a = sharpnessOf(
        crisp,
        width: 64,
        height: 48,
        rowStride: 64,
        step: 1,
      );
      final b = sharpnessOf(
        soft,
        width: 64,
        height: 48,
        rowStride: 64,
        step: 1,
      );
      expect(a, greaterThan(b! * 10));
    });

    test('row padding does not change the result', () {
      int f(int x, int y) => (x ~/ 2 + y).isEven ? 200 : 40;
      final tight = _image(40, 30, f);
      final padded = _image(40, 30, f, stride: 48);
      expect(
        sharpnessOf(padded, width: 40, height: 30, rowStride: 48, step: 1),
        sharpnessOf(tight, width: 40, height: 30, rowStride: 40, step: 1),
      );
    });

    test('too little data gives null', () {
      expect(
        sharpnessOf(Uint8List(10), width: 64, height: 48, rowStride: 64),
        isNull,
      );
    });
  });

  group('BlurMonitor', () {
    final t0 = DateTime(2026);
    DateTime at(int ms) => t0.add(Duration(milliseconds: ms));

    test('steady and sharp means no warning', () {
      final m = BlurMonitor();
      for (var ms = 0; ms <= 2000; ms += 100) {
        m.feed(sharpness: 80, shake: 0.05, now: at(ms));
      }
      expect(m.warning, BlurWarning.none);
    });

    test('shaking for a moment warns about shake', () {
      final m = BlurMonitor();
      for (var ms = 0; ms <= 600; ms += 50) {
        m.feed(sharpness: 80, shake: 1.2, now: at(ms));
      }
      expect(m.warning, BlurWarning.shaky);
    });

    test('a single jolt does not warn', () {
      final m = BlurMonitor()
        ..feed(sharpness: 80, shake: 0.05, now: at(0))
        ..feed(sharpness: 80, shake: 2, now: at(50))
        ..feed(sharpness: 80, shake: 0.05, now: at(100));
      expect(m.warning, BlurWarning.none);
    });

    test('sharpness falling well below its recent peak warns about blur', () {
      final m = BlurMonitor();
      for (var ms = 0; ms <= 500; ms += 100) {
        m.feed(sharpness: 100, shake: 0.05, now: at(ms));
      }
      for (var ms = 600; ms <= 1600; ms += 100) {
        m.feed(sharpness: 20, shake: 0.05, now: at(ms));
      }
      expect(m.warning, BlurWarning.blurry);
    });

    test('a plain scene with little detail never counts as blurry', () {
      final m = BlurMonitor();
      for (var ms = 0; ms <= 3000; ms += 100) {
        m.feed(sharpness: ms < 500 ? 6 : 1, shake: 0.05, now: at(ms));
      }
      expect(m.warning, BlurWarning.none);
    });

    test('an old peak is forgotten after the scene changes', () {
      final m = BlurMonitor()..feed(sharpness: 100, shake: 0, now: at(0));
      for (var ms = 100; ms <= 5000; ms += 100) {
        m.feed(sharpness: 30, shake: 0, now: at(ms));
      }
      expect(m.warning, BlurWarning.none);
    });

    test('the warning clears once the image is sharp again', () {
      final m = BlurMonitor();
      for (var ms = 0; ms <= 600; ms += 50) {
        m.feed(sharpness: 80, shake: 1.2, now: at(ms));
      }
      for (var ms = 650; ms <= 1200; ms += 50) {
        m.feed(sharpness: 80, shake: 0.02, now: at(ms));
      }
      expect(m.warning, BlurWarning.none);
    });
  });

  test('every warning has a short instruction', () {
    expect(blurWarningText(BlurWarning.none), isNull);
    expect(blurWarningText(BlurWarning.shaky), contains('Tahan'));
    expect(blurWarningText(BlurWarning.blurry), contains('buram'));
  });
}
