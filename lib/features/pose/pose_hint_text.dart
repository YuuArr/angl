import 'package:angl/features/pose/pose_matching.dart';

/// Kalimat saran untuk ditampilkan atau dibacakan.
/// Kiri dan kanan mengikuti tubuh orang yang difoto.
String poseHintText(PoseMatch match) {
  final side = switch (match.side) {
    BodySide.left => ' kiri',
    BodySide.right => ' kanan',
    null => '',
  };
  return switch (match.hint) {
    PoseHint.hold => 'Pas! Tahan posisi',
    PoseHint.showWholeBody => 'Pastikan seluruh badan terlihat di kamera',
    PoseHint.raiseArm => 'Angkat lengan$side',
    PoseHint.lowerArm => 'Turunkan lengan$side',
    PoseHint.bendElbow => 'Tekuk siku$side',
    PoseHint.straightenElbow => 'Luruskan siku$side',
    PoseHint.widenLeg => 'Buka kaki$side lebih lebar',
    PoseHint.narrowLeg => 'Rapatkan kaki$side',
    PoseHint.bendKnee => 'Tekuk lutut$side',
    PoseHint.straightenKnee => 'Luruskan lutut$side',
  };
}
