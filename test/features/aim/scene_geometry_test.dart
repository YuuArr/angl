import 'dart:math';

import 'package:angl/features/aim/scene_geometry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const fov = CameraFov(horizontal: 1.0, vertical: 1.3);

  test('screen point and view angles convert both ways', () {
    for (final p in const [Point(0.5, 0.5), Point(0.1, 0.9), Point(0.8, 0.2)]) {
      final back = anglesToScreen(screenToAngles(p, fov), fov);
      expect(back!.x, closeTo(p.x, 1e-9));
      expect(back.y, closeTo(p.y, 1e-9));
    }
    final centre = screenToAngles(const Point(0.5, 0.5), fov);
    expect(centre.yaw, 0);
    expect(centre.pitch, 0);
  });

  test('a point behind the camera has no screen position', () {
    expect(anglesToScreen((yaw: 2.0, pitch: 0.0), fov), isNull);
  });

  test('nearestThirdsPoint picks the closest intersection', () {
    expect(
      nearestThirdsPoint(const Point(0.2, 0.8)),
      const Point(1 / 3, 2 / 3),
    );
    expect(
      nearestThirdsPoint(const Point(0.9, 0.1)),
      const Point(2 / 3, 1 / 3),
    );
  });

  group('horizonScreenY', () {
    test('is the middle when the phone is upright and level', () {
      expect(horizonScreenY((x: 0, y: 9.8, z: 0), fov), closeTo(0.5, 1e-9));
    });

    test('moves down when the camera looks up', () {
      // Layar sedikit menghadap ke bawah: kamera belakang mendongak.
      final y = horizonScreenY((x: 0, y: 9.0, z: -3.0), fov)!;
      expect(y, greaterThan(0.5));
    });

    test('moves up when the camera looks down', () {
      final y = horizonScreenY((x: 0, y: 9.0, z: 3.0), fov)!;
      expect(y, lessThan(0.5));
    });

    test('is null when the phone is sideways or upside down', () {
      expect(horizonScreenY((x: 9.8, y: 0.5, z: 0), fov), isNull);
      expect(horizonScreenY((x: 0, y: -9.8, z: 0), fov), isNull);
      expect(horizonScreenY((x: 0, y: 0, z: 0), fov), isNull);
    });
  });

  test('horizonTargetFor keeps its third until the line clearly crosses', () {
    expect(horizonTargetFor(0.6), 2 / 3);
    expect(horizonTargetFor(0.3), 1 / 3);
    expect(horizonTargetFor(0.45, previous: 2 / 3), 2 / 3);
    expect(horizonTargetFor(0.38, previous: 2 / 3), 1 / 3);
    expect(horizonTargetFor(0.55, previous: 1 / 3), 1 / 3);
  });
}
