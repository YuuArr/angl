import 'dart:math' as math;

import 'package:angl/features/horizon/horizon_math.dart';
import 'package:flutter_test/flutter_test.dart';

const double g = 9.81;

/// Accelerometer reading for a phone held upright and turned clockwise
/// by [degrees] (as seen by the person holding it).
({double x, double y, double z}) uprightRotatedBy(double degrees) {
  final r = degrees * math.pi / 180;
  return (x: -g * math.sin(r), y: g * math.cos(r), z: 0);
}

void main() {
  group('readHorizon', () {
    test('upright phone is level with a roll of 0 degrees', () {
      final a = uprightRotatedBy(0);
      final reading = readHorizon(a.x, a.y, a.z)!;

      expect(reading.rollDegrees, closeTo(0, 0.01));
      expect(reading.tiltDegrees, closeTo(0, 0.01));
      expect(reading.isLevel, isTrue);
    });

    test('phone turned 5 degrees clockwise reports a 5 degree tilt', () {
      final a = uprightRotatedBy(5);
      final reading = readHorizon(a.x, a.y, a.z)!;

      expect(reading.rollDegrees, closeTo(5, 0.01));
      expect(reading.tiltDegrees, closeTo(5, 0.01));
      expect(reading.isLevel, isFalse);
    });

    test('phone turned counter-clockwise reports a negative tilt', () {
      final a = uprightRotatedBy(-3);

      expect(readHorizon(a.x, a.y, a.z)!.tiltDegrees, closeTo(-3, 0.01));
    });

    test('phone held sideways (landscape) counts as level', () {
      final a = uprightRotatedBy(90);
      final reading = readHorizon(a.x, a.y, a.z)!;

      expect(reading.rollDegrees, closeTo(90, 0.01));
      expect(reading.tiltDegrees, closeTo(0, 0.01));
      expect(reading.isLevel, isTrue);
    });

    test('landscape with a small tilt reports the tilt from landscape', () {
      final a = uprightRotatedBy(-88);

      expect(readHorizon(a.x, a.y, a.z)!.tiltDegrees, closeTo(2, 0.01));
    });

    test('tilt within the tolerance counts as level', () {
      final a = uprightRotatedBy(levelToleranceDegrees - 0.1);

      expect(readHorizon(a.x, a.y, a.z)!.isLevel, isTrue);
    });

    test(
      'returns null when the phone lies almost flat (shooting straight down)',
      () {
        expect(readHorizon(0.3, 0.5, g), isNull);
      },
    );
  });

  group('smoothAccel', () {
    test('first sample passes through unchanged', () {
      final s = smoothAccel(null, (x: 1.0, y: 2.0, z: 3.0));

      expect(s, (x: 1.0, y: 2.0, z: 3.0));
    });

    test('moves only part of the way toward a new sample', () {
      final s = smoothAccel(
        (x: 0.0, y: 0.0, z: 0.0),
        (x: 10.0, y: 10.0, z: 10.0),
        alpha: 0.2,
      );

      expect(s.x, closeTo(2, 1e-9));
      expect(s.y, closeTo(2, 1e-9));
      expect(s.z, closeTo(2, 1e-9));
    });
  });
}
