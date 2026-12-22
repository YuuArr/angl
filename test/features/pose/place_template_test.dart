import 'dart:math';
import 'dart:ui';

import 'package:angl/features/pose/place_template.dart';
import 'package:angl/features/pose/skeleton.dart';
import 'package:flutter_test/flutter_test.dart';

const _template = Skeleton({
  Joint.leftShoulder: Point(60, 20),
  Joint.rightShoulder: Point(40, 20),
  Joint.leftHip: Point(55, 50),
  Joint.rightHip: Point(45, 50),
  Joint.leftWrist: Point(65, 50),
});

void main() {
  test(
    'places the template on the person: same hip centre and torso length',
    () {
      const live = Skeleton({
        Joint.leftShoulder: Point(560, 400),
        Joint.rightShoulder: Point(440, 400),
        Joint.leftHip: Point(530, 700),
        Joint.rightHip: Point(470, 700),
      });

      final placed = placeTemplate(_template, live, const Size(1000, 2000));

      expect(placed.hipCenter, const Point<double>(500, 700));
      expect(placed.shoulderCenter, const Point<double>(500, 400));
      expect(placed[Joint.leftWrist], const Point<double>(650, 700));
    },
  );

  test('without a person, centres the template in the frame', () {
    final placed = placeTemplate(_template, null, const Size(1000, 2000));

    expect(placed.hipCenter!.x, closeTo(500, 0.001));
    expect(placed.hipCenter!.y, greaterThan(1000));
    expect(placed.shoulderCenter!.y, lessThan(placed.hipCenter!.y));
  });
}
