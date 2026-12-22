import 'dart:math';

/// Titik tubuh yang dipakai untuk mencocokkan pose.
/// Kiri dan kanan mengikuti tubuh orang yang difoto, bukan sisi layar.
enum Joint {
  nose,
  leftShoulder,
  rightShoulder,
  leftElbow,
  rightElbow,
  leftWrist,
  rightWrist,
  leftHip,
  rightHip,
  leftKnee,
  rightKnee,
  leftAnkle,
  rightAnkle,
}

/// Titik yang wajib terlihat untuk pose setengah badan.
const Set<Joint> upperBodyJoints = {
  Joint.leftShoulder,
  Joint.rightShoulder,
  Joint.leftElbow,
  Joint.rightElbow,
  Joint.leftWrist,
  Joint.rightWrist,
  Joint.leftHip,
  Joint.rightHip,
};

/// Titik kaki, wajib terlihat untuk pose seluruh badan.
const Set<Joint> legJoints = {
  Joint.leftKnee,
  Joint.rightKnee,
  Joint.leftAnkle,
  Joint.rightAnkle,
};

/// Garis antar titik untuk menggambar kerangka.
const List<(Joint, Joint)> skeletonBones = [
  (Joint.leftShoulder, Joint.rightShoulder),
  (Joint.leftHip, Joint.rightHip),
  (Joint.leftShoulder, Joint.leftHip),
  (Joint.rightShoulder, Joint.rightHip),
  (Joint.leftShoulder, Joint.leftElbow),
  (Joint.leftElbow, Joint.leftWrist),
  (Joint.rightShoulder, Joint.rightElbow),
  (Joint.rightElbow, Joint.rightWrist),
  (Joint.leftHip, Joint.leftKnee),
  (Joint.leftKnee, Joint.leftAnkle),
  (Joint.rightHip, Joint.rightKnee),
  (Joint.rightKnee, Joint.rightAnkle),
];

/// Posisi titik tubuh dalam satuan yang sama di sumbu x dan y
/// (piksel gambar atau satuan contoh pose), dengan y ke bawah.
class Skeleton {
  const Skeleton(this.joints);

  final Map<Joint, Point<double>> joints;

  Point<double>? operator [](Joint j) => joints[j];

  bool hasAll(Iterable<Joint> needed) => needed.every(joints.containsKey);

  /// Titik tengah pinggul, null bila salah satu pinggul tidak terlihat.
  Point<double>? get hipCenter => _mid(Joint.leftHip, Joint.rightHip);

  /// Titik tengah bahu, null bila salah satu bahu tidak terlihat.
  Point<double>? get shoulderCenter =>
      _mid(Joint.leftShoulder, Joint.rightShoulder);

  Point<double>? _mid(Joint a, Joint b) {
    final pa = joints[a];
    final pb = joints[b];
    if (pa == null || pb == null) return null;
    return Point((pa.x + pb.x) / 2, (pa.y + pb.y) / 2);
  }
}

const Map<Joint, Joint> _oppositeSide = {
  Joint.nose: Joint.nose,
  Joint.leftShoulder: Joint.rightShoulder,
  Joint.rightShoulder: Joint.leftShoulder,
  Joint.leftElbow: Joint.rightElbow,
  Joint.rightElbow: Joint.leftElbow,
  Joint.leftWrist: Joint.rightWrist,
  Joint.rightWrist: Joint.leftWrist,
  Joint.leftHip: Joint.rightHip,
  Joint.rightHip: Joint.leftHip,
  Joint.leftKnee: Joint.rightKnee,
  Joint.rightKnee: Joint.leftKnee,
  Joint.leftAnkle: Joint.rightAnkle,
  Joint.rightAnkle: Joint.leftAnkle,
};

/// Pose yang sama dengan sisi kiri dan kanan ditukar,
/// dicerminkan terhadap garis tengah pinggul.
Skeleton mirrorSkeleton(Skeleton s) {
  final axis = s.hipCenter?.x ?? 0;
  return Skeleton({
    for (final MapEntry(key: j, value: p) in s.joints.entries)
      _oppositeSide[j]!: Point(2 * axis - p.x, p.y),
  });
}
