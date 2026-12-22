import 'dart:math';

import 'package:angl/features/pose/skeleton.dart';

/// Selisih sudut (derajat) yang membuat skor satu bagian tubuh jadi 0.
const double _zeroScoreDegrees = 60;

/// Selisih sudut di bawah ini dianggap sudah pas.
const double _closeEnoughDegrees = 15;

/// Lengan atas atau paha yang melenceng lebih dari ini diperbaiki dulu,
/// sebelum lengan bawah atau betis.
const double _fixUpperFirstDegrees = 20;

enum BodySide { left, right }

enum PoseHint {
  hold,
  showWholeBody,
  raiseArm,
  lowerArm,
  bendElbow,
  straightenElbow,
  widenLeg,
  narrowLeg,
  bendKnee,
  straightenKnee,
}

/// Hasil pencocokan pose orang di kamera dengan contoh pose.
class PoseMatch {
  const PoseMatch({required this.score, required this.hint, this.side});

  /// 0..100, null bila badan tidak terlihat lengkap.
  final double? score;

  /// Saran paling penting saat ini.
  final PoseHint hint;

  /// Sisi tubuh yang perlu diperbaiki, bila ada.
  final BodySide? side;
}

enum _Part { upperArm, forearm, thigh, shin }

class _Segment {
  const _Segment(this.part, this.side, this.from, this.to, this.parent);

  final _Part part;
  final BodySide side;
  final Joint from;
  final Joint to;

  /// Titik sebelum [from], untuk menghitung tekukan sendi.
  final Joint parent;

  bool get isUpper => part == _Part.upperArm || part == _Part.thigh;
  bool get isLeg => part == _Part.thigh || part == _Part.shin;
}

const List<_Segment> _segments = [
  _Segment(
    _Part.upperArm,
    BodySide.left,
    Joint.leftShoulder,
    Joint.leftElbow,
    Joint.leftHip,
  ),
  _Segment(
    _Part.forearm,
    BodySide.left,
    Joint.leftElbow,
    Joint.leftWrist,
    Joint.leftShoulder,
  ),
  _Segment(
    _Part.upperArm,
    BodySide.right,
    Joint.rightShoulder,
    Joint.rightElbow,
    Joint.rightHip,
  ),
  _Segment(
    _Part.forearm,
    BodySide.right,
    Joint.rightElbow,
    Joint.rightWrist,
    Joint.rightShoulder,
  ),
  _Segment(
    _Part.thigh,
    BodySide.left,
    Joint.leftHip,
    Joint.leftKnee,
    Joint.leftShoulder,
  ),
  _Segment(
    _Part.shin,
    BodySide.left,
    Joint.leftKnee,
    Joint.leftAnkle,
    Joint.leftHip,
  ),
  _Segment(
    _Part.thigh,
    BodySide.right,
    Joint.rightHip,
    Joint.rightKnee,
    Joint.rightShoulder,
  ),
  _Segment(
    _Part.shin,
    BodySide.right,
    Joint.rightKnee,
    Joint.rightAnkle,
    Joint.rightHip,
  ),
];

/// Membandingkan pose [live] dengan [target].
///
/// Setiap bagian tubuh diukur sebagai sudut terhadap sumbu badan
/// (pinggul ke bahu), jadi hasilnya tidak terpengaruh posisi, jarak,
/// atau kemiringan kamera.
PoseMatch matchPose(Skeleton live, Skeleton target, {bool usesLegs = true}) {
  final needed = {...upperBodyJoints, if (usesLegs) ...legJoints};
  if (!live.hasAll(needed) || !target.hasAll(needed)) {
    return const PoseMatch(score: null, hint: PoseHint.showWholeBody);
  }

  final liveDown = _torsoDown(live);
  final targetDown = _torsoDown(target);
  final used = _segments.where((s) => usesLegs || !s.isLeg).toList();

  var total = 0.0;
  _Segment? worst;
  _Segment? worstUpper;
  var worstDiff = -1.0;
  var worstUpperDiff = -1.0;

  for (final s in used) {
    final diff = _angleDiff(
      _signedAngle(liveDown, _vector(live, s.from, s.to)),
      _signedAngle(targetDown, _vector(target, s.from, s.to)),
    );
    total += max(0, 1 - diff / _zeroScoreDegrees);
    if (diff > worstDiff) {
      worstDiff = diff;
      worst = s;
    }
    if (s.isUpper && diff > worstUpperDiff) {
      worstUpperDiff = diff;
      worstUpper = s;
    }
  }

  final score = total / used.length * 100;
  if (worst == null || worstDiff < _closeEnoughDegrees) {
    return PoseMatch(score: score, hint: PoseHint.hold);
  }
  final focus = worstUpperDiff >= _fixUpperFirstDegrees ? worstUpper! : worst;
  return PoseMatch(
    score: score,
    hint: _hintFor(focus, live, target, liveDown, targetDown),
    side: focus.side,
  );
}

PoseHint _hintFor(
  _Segment s,
  Skeleton live,
  Skeleton target,
  Point<double> liveDown,
  Point<double> targetDown,
) {
  switch (s.part) {
    case _Part.upperArm:
    case _Part.thigh:
      final liveOpen = _signedAngle(
        liveDown,
        _vector(live, s.from, s.to),
      ).abs();
      final targetOpen = _signedAngle(
        targetDown,
        _vector(target, s.from, s.to),
      ).abs();
      final opens = targetOpen > liveOpen;
      if (s.part == _Part.upperArm) {
        return opens ? PoseHint.raiseArm : PoseHint.lowerArm;
      }
      return opens ? PoseHint.widenLeg : PoseHint.narrowLeg;
    case _Part.forearm:
    case _Part.shin:
      final bendsMore = _bend(target, s) > _bend(live, s);
      if (s.part == _Part.forearm) {
        return bendsMore ? PoseHint.bendElbow : PoseHint.straightenElbow;
      }
      return bendsMore ? PoseHint.bendKnee : PoseHint.straightenKnee;
  }
}

/// Seberapa tertekuk sendi di [s.from]: 0 lurus, 180 terlipat penuh.
double _bend(Skeleton sk, _Segment s) {
  final into = _vector(sk, s.parent, s.from);
  final out = _vector(sk, s.from, s.to);
  return _signedAngle(into, out).abs();
}

Point<double> _torsoDown(Skeleton sk) {
  final hip = sk.hipCenter!;
  final shoulder = sk.shoulderCenter!;
  return Point(hip.x - shoulder.x, hip.y - shoulder.y);
}

Point<double> _vector(Skeleton sk, Joint from, Joint to) {
  final a = sk[from]!;
  final b = sk[to]!;
  return Point(b.x - a.x, b.y - a.y);
}

/// Sudut bertanda (derajat) dari vektor [a] ke vektor [b], -180..180.
double _signedAngle(Point<double> a, Point<double> b) {
  final cross = a.x * b.y - a.y * b.x;
  final dot = a.x * b.x + a.y * b.y;
  return atan2(cross, dot) * 180 / pi;
}

double _angleDiff(double a, double b) {
  final d = (a - b).abs() % 360;
  return d > 180 ? 360 - d : d;
}
