import 'package:angl/features/pose/pose_matching.dart';
import 'package:angl/features/pose/pose_templates.dart';
import 'package:angl/features/pose/skeleton.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('there is a handful of templates with unique ids and names', () {
    expect(poseTemplates.length, greaterThanOrEqualTo(5));
    expect(
      poseTemplates.map((t) => t.id).toSet(),
      hasLength(poseTemplates.length),
    );
    expect(
      poseTemplates.map((t) => t.name).toSet(),
      hasLength(poseTemplates.length),
    );
  });

  for (final t in poseTemplates) {
    test('${t.name} has every joint it needs and matches itself', () {
      final needed = t.usesLegs ? Joint.values : upperBodyJoints;
      for (final j in needed) {
        expect(t.skeleton.joints, contains(j), reason: '${t.id} lacks $j');
      }

      final self = matchPose(t.skeleton, t.skeleton, usesLegs: t.usesLegs);
      expect(self.score, closeTo(100, 0.001));
    });
  }

  test('templates differ enough from each other to tell apart', () {
    for (final a in poseTemplates) {
      for (final b in poseTemplates) {
        if (identical(a, b) || !a.usesLegs || !b.usesLegs) continue;
        final score = matchPose(a.skeleton, b.skeleton).score!;
        expect(score, lessThan(95), reason: '${a.id} vs ${b.id}');
      }
    }
  });

  test('mirrored template swaps sides and matches a mirrored person', () {
    final t = poseTemplates.firstWhere((t) => t.id == 'melambai');
    final mirrored = mirrorSkeleton(t.skeleton);

    expect(mirrored[Joint.leftWrist]!.y, t.skeleton[Joint.rightWrist]!.y);
    expect(mirrored.hipCenter, t.skeleton.hipCenter);
    expect(matchPose(t.skeleton, mirrored).score, lessThan(95));
    expect(
      matchPose(mirrored, mirrorSkeleton(t.skeleton)).score,
      closeTo(100, 0.001),
    );
  });

  test('mirroring twice gives the original pose back', () {
    final s = poseTemplates.first.skeleton;
    final back = mirrorSkeleton(mirrorSkeleton(s));

    for (final j in s.joints.keys) {
      expect(back[j]!.x, closeTo(s[j]!.x, 1e-9));
      expect(back[j]!.y, closeTo(s[j]!.y, 1e-9));
    }
  });
}
