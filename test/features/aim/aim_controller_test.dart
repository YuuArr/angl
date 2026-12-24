import 'dart:math';

import 'package:angl/features/aim/aim_controller.dart';
import 'package:angl/features/aim/aim_guide.dart';
import 'package:angl/features/aim/scene_geometry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const fov = CameraFov(horizontal: 1.0, vertical: 1.3);
  late AimController aim;
  late int alignedCount;

  setUp(() {
    alignedCount = 0;
    aim = AimController(fov: fov, onAligned: () => alignedCount++);
  });

  test('shows nothing without a face, subject, or horizon', () {
    expect(aim.view, isNull);
    expect(aim.idleText, contains('wajah'));
  });

  test('guides the face to the nearest upper thirds point', () {
    aim.updateFace(const Point(0.1, 0.4));

    expect(aim.view!.subject, AimSubject.face);
    expect(aim.view!.guide.target, const Point(1 / 3, 1 / 3));
    expect(aim.view!.guide.hint, AimHint.moveLeft);
  });

  group('scene mode', () {
    setUp(() => aim.setContext(scene: true, frontCamera: false));

    test('idle text invites tapping the main object', () {
      expect(aim.idleText, contains('ketuk'));
      expect(aim.idleText, contains('objek'));
    });

    test('shows the horizon guide when the phone is upright', () {
      aim.updateGravity((x: 0, y: 9.8, z: 0));

      final view = aim.view!;
      expect(view.subject, AimSubject.horizon);
      expect(view.guide.eye.y, closeTo(0.5, 1e-9));
      expect(view.guide.hint, isNot(AimHint.aligned));
    });

    test('a tapped object wins over face and horizon', () {
      aim
        ..updateGravity((x: 0, y: 9.8, z: 0))
        ..updateFace(const Point(0.5, 0.5))
        ..tap(const Point(0.7, 0.75));

      expect(aim.view!.subject, AimSubject.object);
      expect(aim.view!.guide.target, const Point(2 / 3, 2 / 3));
    });

    test('a detected object wins over the horizon', () {
      aim
        ..updateGravity((x: 0, y: 9.8, z: 0))
        ..updateDetected(const Point(0.25, 0.3), label: 'Tanaman');

      final view = aim.view!;
      expect(view.subject, AimSubject.detected);
      expect(view.label, 'Tanaman');
      expect(view.guide.target, const Point(1 / 3, 1 / 3));
    });

    test('a face wins over a detected object', () {
      aim
        ..updateDetected(const Point(0.25, 0.3))
        ..updateFace(const Point(0.6, 0.4));

      expect(aim.view!.subject, AimSubject.face);
    });

    test('a tapped object wins over a detected one', () {
      aim
        ..updateDetected(const Point(0.25, 0.3))
        ..tap(const Point(0.7, 0.75));

      expect(aim.view!.subject, AimSubject.object);
    });

    test('the detected target does not flip near the middle', () {
      aim.updateDetected(const Point(0.4, 0.4));
      expect(aim.view!.guide.target, const Point(1 / 3, 1 / 3));

      aim.updateDetected(const Point(0.55, 0.55));
      expect(aim.view!.guide.target, const Point(1 / 3, 1 / 3));

      aim.updateDetected(const Point(0.62, 0.62));
      expect(aim.view!.guide.target, const Point(2 / 3, 2 / 3));
    });

    test('losing the detected object falls back to the horizon', () {
      aim
        ..updateGravity((x: 0, y: 9.8, z: 0))
        ..updateDetected(const Point(0.25, 0.3))
        ..updateDetected(null);

      expect(aim.view!.subject, AimSubject.horizon);
    });

    test('detected objects are ignored outside scene mode', () {
      aim
        ..setContext(scene: false, frontCamera: false)
        ..updateDetected(const Point(0.25, 0.3));

      expect(aim.view, isNull);
    });

    test('turning the phone moves the tapped object on screen', () {
      aim.tap(const Point(0.5, 0.5));
      // Positive y rotation turns the back camera left: objects move right.
      aim.rotate(wx: 0, wy: 0.2, seconds: 1);

      expect(aim.view!.guide.eye.x, greaterThan(0.5));
      expect(aim.view!.guide.eye.y, closeTo(0.5, 1e-9));

      // Positive x rotation tilts the camera up: objects move down.
      aim.rotate(wx: 0.2, wy: 0, seconds: 1);
      expect(aim.view!.guide.eye.y, greaterThan(0.5));
    });

    test('the object is dropped once it leaves the screen', () {
      aim
        ..tap(const Point(0.5, 0.5))
        ..rotate(wx: 0, wy: 1.2, seconds: 1);

      expect(aim.view, isNull);
    });

    test('vibrates once when the object reaches the target', () {
      aim.tap(const Point(0.3, 0.3));
      expect(aim.view!.guide.aligned, isTrue);
      aim.rotate(wx: 0, wy: 0.001, seconds: 1);

      expect(alignedCount, 1);
    });

    test('clearSubject goes back to the horizon', () {
      aim
        ..updateGravity((x: 0, y: 9.8, z: 0))
        ..tap(const Point(0.7, 0.7))
        ..clearSubject();

      expect(aim.view!.subject, AimSubject.horizon);
    });
  });

  test('taps are ignored outside scene mode and on the front camera', () {
    aim.tap(const Point(0.7, 0.7));
    expect(aim.view, isNull);

    aim
      ..setContext(scene: true, frontCamera: true)
      ..tap(const Point(0.7, 0.7))
      ..updateGravity((x: 0, y: 9.8, z: 0));
    expect(aim.view, isNull);
  });

  test('leaving scene mode drops the tapped object', () {
    aim
      ..setContext(scene: true, frontCamera: false)
      ..tap(const Point(0.7, 0.7))
      ..setContext(scene: false, frontCamera: false);

    expect(aim.view, isNull);
  });

  test('hint text depends on what is being aimed', () {
    expect(
      aimViewText(
        const AimView(
          subject: AimSubject.horizon,
          guide: AimGuide(
            eye: Point(0.5, 0.2),
            target: Point(0.5, 2 / 3),
            hint: AimHint.raise,
          ),
        ),
        frontCamera: false,
      ),
      contains('ke atas'),
    );
    expect(
      aimViewText(
        const AimView(
          subject: AimSubject.object,
          guide: AimGuide(
            eye: Point(0.5, 0.5),
            target: Point(0.5, 0.5),
            hint: AimHint.aligned,
          ),
        ),
        frontCamera: false,
      ),
      contains('Objek'),
    );
  });
}
