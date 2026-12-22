import 'dart:math';

import 'package:angl/features/pose/pose_matching.dart';
import 'package:angl/features/pose/skeleton.dart';
import 'package:flutter_test/flutter_test.dart';

/// Badan tegak menghadap kamera, kedua lengan tergantung.
/// Satuan bebas, y ke bawah. Sisi kiri subjek ada di kanan gambar.
const Map<Joint, Point<double>> _standing = {
  Joint.nose: Point(50, 10),
  Joint.leftShoulder: Point(61, 22),
  Joint.rightShoulder: Point(39, 22),
  Joint.leftElbow: Point(63, 37),
  Joint.rightElbow: Point(37, 37),
  Joint.leftWrist: Point(64, 51),
  Joint.rightWrist: Point(36, 51),
  Joint.leftHip: Point(57, 52),
  Joint.rightHip: Point(43, 52),
  Joint.leftKnee: Point(58, 74),
  Joint.rightKnee: Point(42, 74),
  Joint.leftAnkle: Point(58, 96),
  Joint.rightAnkle: Point(42, 96),
};

Skeleton _skeleton(Map<Joint, Point<double>> joints) => Skeleton(joints);

Map<Joint, Point<double>> _with(Map<Joint, Point<double>> overrides) => {
  ..._standing,
  ...overrides,
};

void main() {
  group('matchPose', () {
    test('identical pose scores 100 and says to hold still', () {
      final result = matchPose(_skeleton(_standing), _skeleton(_standing));

      expect(result.score, closeTo(100, 0.001));
      expect(result.hint, PoseHint.hold);
    });

    test('same pose moved and scaled still scores 100', () {
      final moved = {
        for (final e in _standing.entries)
          e.key: Point(e.value.x * 3 + 200, e.value.y * 3 + 40),
      };

      expect(
        matchPose(_skeleton(moved), _skeleton(_standing)).score,
        closeTo(100, 0.001),
      );
    });

    test('arm hanging when the target raises it asks to raise that arm', () {
      final target = _with({
        Joint.rightElbow: const Point(30, 10),
        Joint.rightWrist: const Point(30, 0),
      });

      final result = matchPose(_skeleton(_standing), _skeleton(target));

      expect(result.score, lessThan(90));
      expect(result.hint, PoseHint.raiseArm);
      expect(result.side, BodySide.right);
    });

    test('raised arm when the target hangs it asks to lower that arm', () {
      final live = _with({
        Joint.leftElbow: const Point(72, 10),
        Joint.leftWrist: const Point(72, 0),
      });

      final result = matchPose(_skeleton(live), _skeleton(_standing));

      expect(result.hint, PoseHint.lowerArm);
      expect(result.side, BodySide.left);
    });

    test('straight elbow when the target bends it asks to bend the elbow', () {
      final target = _with({Joint.leftWrist: const Point(52, 40)});

      final result = matchPose(_skeleton(_standing), _skeleton(target));

      expect(result.hint, PoseHint.bendElbow);
      expect(result.side, BodySide.left);
    });

    test(
      'legs together when the target stands wide asks to widen the legs',
      () {
        final target = _with({
          Joint.rightKnee: const Point(32, 73),
          Joint.rightAnkle: const Point(24, 94),
        });

        final result = matchPose(_skeleton(_standing), _skeleton(target));

        expect(result.hint, PoseHint.widenLeg);
        expect(result.side, BodySide.right);
      },
    );

    test('a better match scores higher than a worse one', () {
      final target = _with({Joint.rightElbow: const Point(30, 10)});
      final halfway = _with({Joint.rightElbow: const Point(30, 25)});

      final near = matchPose(_skeleton(halfway), _skeleton(target)).score!;
      final far = matchPose(_skeleton(_standing), _skeleton(target)).score!;

      expect(near, greaterThan(far));
    });

    test('missing joints give no score and ask to show the whole body', () {
      final live = Map.of(_standing)..remove(Joint.leftKnee);

      final result = matchPose(_skeleton(live), _skeleton(_standing));

      expect(result.score, isNull);
      expect(result.hint, PoseHint.showWholeBody);
    });

    test('half-body pose ignores missing legs', () {
      final live = Map.of(_standing)
        ..removeWhere((j, _) => legJoints.contains(j));

      final result = matchPose(
        _skeleton(live),
        _skeleton(_standing),
        usesLegs: false,
      );

      expect(result.score, closeTo(100, 0.001));
    });
  });
}
