import 'package:angl/features/pose/pose_hint_text.dart';
import 'package:angl/features/pose/pose_matching.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every hint has a non-empty text', () {
    for (final h in PoseHint.values) {
      for (final side in [null, ...BodySide.values]) {
        expect(
          poseHintText(PoseMatch(score: 50, hint: h, side: side)),
          isNotEmpty,
        );
      }
    }
  });

  test('names the side of the body', () {
    expect(
      poseHintText(
        const PoseMatch(
          score: 40,
          hint: PoseHint.raiseArm,
          side: BodySide.left,
        ),
      ),
      'Angkat lengan kiri',
    );
    expect(
      poseHintText(
        const PoseMatch(
          score: 40,
          hint: PoseHint.bendKnee,
          side: BodySide.right,
        ),
      ),
      'Tekuk lutut kanan',
    );
  });

  test('hold tells the person to stay still', () {
    expect(
      poseHintText(const PoseMatch(score: 95, hint: PoseHint.hold)),
      'Pas! Tahan posisi',
    );
  });
}
