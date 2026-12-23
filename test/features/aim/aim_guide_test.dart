import 'dart:math';

import 'package:angl/features/aim/aim_guide.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('aimTargetFor', () {
    test('picks the upper-left thirds point for a face on the left', () {
      expect(aimTargetFor(const Point(0.3, 0.6)), const Point(1 / 3, 1 / 3));
    });

    test('picks the upper-right thirds point for a face on the right', () {
      expect(aimTargetFor(const Point(0.7, 0.2)), const Point(2 / 3, 1 / 3));
    });

    test('keeps the previous target while the face is near the middle', () {
      const left = Point(1 / 3, 1 / 3);

      expect(aimTargetFor(const Point(0.55, 0.4), previous: left), left);
      expect(
        aimTargetFor(const Point(0.65, 0.4), previous: left),
        const Point(2 / 3, 1 / 3),
      );
    });
  });

  group('aimGuide', () {
    test('is aligned when the eyes are within tolerance of the target', () {
      final g = aimGuide(const Point(0.35, 0.31), const Point(1 / 3, 1 / 3));

      expect(g.aligned, isTrue);
      expect(g.hint, AimHint.aligned);
    });

    test('says to move the phone right when the face is right of target', () {
      final g = aimGuide(const Point(0.5, 0.33), const Point(1 / 3, 1 / 3));

      expect(g.hint, AimHint.moveRight);
    });

    test('says to move the phone left when the face is left of target', () {
      final g = aimGuide(const Point(0.1, 0.33), const Point(1 / 3, 1 / 3));

      expect(g.hint, AimHint.moveLeft);
    });

    test('says to lower the phone when the eyes sit too low', () {
      final g = aimGuide(const Point(0.34, 0.6), const Point(1 / 3, 1 / 3));

      expect(g.hint, AimHint.lower);
    });

    test('says to raise the phone when the eyes sit too high', () {
      final g = aimGuide(const Point(0.34, 0.1), const Point(1 / 3, 1 / 3));

      expect(g.hint, AimHint.raise);
    });

    test('the larger offset decides the hint', () {
      final g = aimGuide(const Point(0.4, 0.7), const Point(1 / 3, 1 / 3));

      expect(g.hint, AimHint.lower);
    });
  });

  group('aimHintText', () {
    test('talks about the phone for the back camera', () {
      expect(
        aimHintText(AimHint.moveRight, frontCamera: false),
        contains('HP ke kanan'),
      );
    });

    test('talks about the face for the front camera', () {
      expect(
        aimHintText(AimHint.moveRight, frontCamera: true),
        contains('wajah'),
      );
      expect(
        aimHintText(AimHint.moveRight, frontCamera: true),
        contains('kiri'),
      );
    });

    test('every hint has text', () {
      for (final h in AimHint.values) {
        expect(aimHintText(h, frontCamera: false), isNotEmpty);
        expect(aimHintText(h, frontCamera: true), isNotEmpty);
      }
    });
  });
}
