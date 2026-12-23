import 'dart:math';
import 'dart:ui';

import 'package:angl/features/pose/mlkit_skeleton.dart';
import 'package:angl/features/pose/skeleton.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

PoseLandmark _lm(PoseLandmarkType t, double x, double y, [double l = 0.9]) =>
    PoseLandmark(type: t, x: x, y: y, z: 0, likelihood: l);

void main() {
  group('uprightImageSize', () {
    test('swaps width and height for sensors rotated 90 or 270 degrees', () {
      expect(
        uprightImageSize(const Size(1920, 1080), 90),
        const Size(1080, 1920),
      );
      expect(
        uprightImageSize(const Size(1920, 1080), 270),
        const Size(1080, 1920),
      );
    });

    test('keeps the size for 0 and 180 degrees', () {
      expect(uprightImageSize(const Size(640, 480), 0), const Size(640, 480));
      expect(uprightImageSize(const Size(640, 480), 180), const Size(640, 480));
    });
  });

  group('skeletonFromPose', () {
    final pose = Pose(
      landmarks: {
        PoseLandmarkType.leftShoulder: _lm(
          PoseLandmarkType.leftShoulder,
          300,
          400,
        ),
        PoseLandmarkType.rightShoulder: _lm(
          PoseLandmarkType.rightShoulder,
          200,
          400,
          0.2,
        ),
        PoseLandmarkType.leftEye: _lm(PoseLandmarkType.leftEye, 10, 10),
      },
    );

    test('keeps confident joints and drops unsure ones', () {
      final s = skeletonFromPose(pose, imageWidth: 1000, mirror: false);

      expect(s[Joint.leftShoulder]!.x, 300);
      expect(s[Joint.leftShoulder]!.y, 400);
      expect(s[Joint.rightShoulder], isNull);
    });

    test('ignores landmarks that are not used for matching', () {
      final s = skeletonFromPose(pose, imageWidth: 1000, mirror: false);

      expect(s.joints.keys, [Joint.leftShoulder]);
    });

    test('mirrors x for the front camera so it lines up with the preview', () {
      final s = skeletonFromPose(pose, imageWidth: 1000, mirror: true);

      expect(s[Joint.leftShoulder]!.x, 700);
    });
  });

  group('eyeCenterFromPose', () {
    test('is the middle of both eyes', () {
      final pose = Pose(
        landmarks: {
          PoseLandmarkType.leftEye: _lm(PoseLandmarkType.leftEye, 100, 50),
          PoseLandmarkType.rightEye: _lm(PoseLandmarkType.rightEye, 60, 54),
          PoseLandmarkType.nose: _lm(PoseLandmarkType.nose, 80, 70),
        },
      );

      expect(
        eyeCenterFromPose(pose, imageWidth: 200, mirror: false),
        const Point(80.0, 52.0),
      );
    });

    test('is mirrored for the front camera', () {
      final pose = Pose(
        landmarks: {
          PoseLandmarkType.leftEye: _lm(PoseLandmarkType.leftEye, 100, 50),
          PoseLandmarkType.rightEye: _lm(PoseLandmarkType.rightEye, 60, 50),
        },
      );

      expect(
        eyeCenterFromPose(pose, imageWidth: 200, mirror: true),
        const Point(120.0, 50.0),
      );
    });

    test('falls back to the nose when an eye is unsure', () {
      final pose = Pose(
        landmarks: {
          PoseLandmarkType.leftEye: _lm(PoseLandmarkType.leftEye, 100, 50, 0.2),
          PoseLandmarkType.rightEye: _lm(PoseLandmarkType.rightEye, 60, 50),
          PoseLandmarkType.nose: _lm(PoseLandmarkType.nose, 80, 70),
        },
      );

      expect(
        eyeCenterFromPose(pose, imageWidth: 200, mirror: false),
        const Point(80.0, 70.0),
      );
    });

    test('is null when neither eyes nor nose are visible', () {
      expect(
        eyeCenterFromPose(Pose(landmarks: {}), imageWidth: 200, mirror: false),
        isNull,
      );
    });
  });
}
