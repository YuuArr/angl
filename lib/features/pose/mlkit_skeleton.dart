import 'dart:math';
import 'dart:ui';

import 'package:angl/features/pose/skeleton.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

/// Titik dengan keyakinan di bawah ini dianggap tidak terlihat.
const double minLandmarkLikelihood = 0.5;

const Map<PoseLandmarkType, Joint> _jointFor = {
  PoseLandmarkType.nose: Joint.nose,
  PoseLandmarkType.leftShoulder: Joint.leftShoulder,
  PoseLandmarkType.rightShoulder: Joint.rightShoulder,
  PoseLandmarkType.leftElbow: Joint.leftElbow,
  PoseLandmarkType.rightElbow: Joint.rightElbow,
  PoseLandmarkType.leftWrist: Joint.leftWrist,
  PoseLandmarkType.rightWrist: Joint.rightWrist,
  PoseLandmarkType.leftHip: Joint.leftHip,
  PoseLandmarkType.rightHip: Joint.rightHip,
  PoseLandmarkType.leftKnee: Joint.leftKnee,
  PoseLandmarkType.rightKnee: Joint.rightKnee,
  PoseLandmarkType.leftAnkle: Joint.leftAnkle,
  PoseLandmarkType.rightAnkle: Joint.rightAnkle,
};

/// Ukuran gambar setelah diputar tegak sesuai orientasi sensor kamera.
Size uprightImageSize(Size raw, int sensorOrientation) =>
    sensorOrientation % 180 == 0 ? raw : Size(raw.height, raw.width);

/// Mengubah hasil ML Kit menjadi [Skeleton] dalam piksel gambar tegak.
///
/// [mirror] membalik sumbu x untuk kamera depan, karena preview kamera
/// depan ditampilkan seperti cermin.
Skeleton skeletonFromPose(
  Pose pose, {
  required double imageWidth,
  required bool mirror,
}) {
  final joints = <Joint, Point<double>>{};
  for (final MapEntry(key: type, value: lm) in pose.landmarks.entries) {
    final joint = _jointFor[type];
    if (joint == null || lm.likelihood < minLandmarkLikelihood) continue;
    joints[joint] = Point(mirror ? imageWidth - lm.x : lm.x, lm.y);
  }
  return Skeleton(joints);
}
