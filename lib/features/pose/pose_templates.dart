import 'dart:math';

import 'package:angl/features/pose/skeleton.dart';

/// Contoh pose bawaan. Koordinat dibuat sendiri dalam kotak 100 satuan,
/// y ke bawah, orang menghadap kamera (sisi kiri tubuh ada di kanan gambar).
class PoseTemplate {
  const PoseTemplate({
    required this.id,
    required this.name,
    required this.tip,
    required this.skeleton,
    this.usesLegs = true,
  });

  final String id;
  final String name;

  /// Kenapa pose ini bagus dan bagaimana melakukannya.
  final String tip;
  final Skeleton skeleton;

  /// False untuk pose setengah badan: kaki boleh tidak terlihat.
  final bool usesLegs;
}

const _head = Point<double>(50, 10);
const _shoulders = {
  Joint.leftShoulder: Point<double>(61, 22),
  Joint.rightShoulder: Point<double>(39, 22),
};
const _hips = {
  Joint.leftHip: Point<double>(57, 52),
  Joint.rightHip: Point<double>(43, 52),
};
const _leftArmDown = {
  Joint.leftElbow: Point<double>(64, 37),
  Joint.leftWrist: Point<double>(65, 51),
};
const _rightArmDown = {
  Joint.rightElbow: Point<double>(36, 37),
  Joint.rightWrist: Point<double>(35, 51),
};
const _leftHandOnHip = {
  Joint.leftElbow: Point<double>(75, 38),
  Joint.leftWrist: Point<double>(60, 50),
};
const _rightHandOnHip = {
  Joint.rightElbow: Point<double>(25, 38),
  Joint.rightWrist: Point<double>(40, 50),
};
const _legsApart = {
  Joint.leftKnee: Point<double>(60, 74),
  Joint.leftAnkle: Point<double>(62, 96),
  Joint.rightKnee: Point<double>(40, 74),
  Joint.rightAnkle: Point<double>(38, 96),
};

Skeleton _body(Map<Joint, Point<double>> parts) =>
    Skeleton({Joint.nose: _head, ..._shoulders, ..._hips, ...parts});

final List<PoseTemplate> poseTemplates = [
  PoseTemplate(
    id: 'santai',
    name: 'Berdiri santai',
    tip:
        'Tumpukan berat badan ke satu kaki, tekuk sedikit lutut yang lain. '
        'Badan terlihat rileks, tidak kaku seperti foto KTP.',
    skeleton: _body({
      ..._leftArmDown,
      ..._rightArmDown,
      Joint.leftKnee: const Point(58, 74),
      Joint.leftAnkle: const Point(58, 96),
      Joint.rightKnee: const Point(49, 72),
      Joint.rightAnkle: const Point(44, 95),
    }),
  ),
  PoseTemplate(
    id: 'pinggang-dua',
    name: 'Tangan di pinggang',
    tip:
        'Kedua tangan di pinggang, siku keluar, kaki selebar bahu. '
        'Celah antara lengan dan badan memperjelas bentuk tubuh, dan '
        'postur terbuka seperti ini terlihat percaya diri.',
    skeleton: _body({..._leftHandOnHip, ..._rightHandOnHip, ..._legsApart}),
  ),
  PoseTemplate(
    id: 'pinggang-satu',
    name: 'Satu tangan di pinggang',
    tip:
        'Satu tangan di pinggang, tangan lain lemas. '
        'Silangkan kaki sedikit supaya pose terlihat santai.',
    skeleton: _body({
      ..._leftHandOnHip,
      ..._rightArmDown,
      Joint.leftKnee: const Point(57, 74),
      Joint.leftAnkle: const Point(56, 96),
      Joint.rightKnee: const Point(49, 74),
      Joint.rightAnkle: const Point(55, 95),
    }),
  ),
  PoseTemplate(
    id: 'melambai',
    name: 'Melambai',
    tip:
        'Angkat satu tangan tinggi seperti menyapa. '
        'Cocok untuk foto ceria di depan landmark.',
    skeleton: _body({
      ..._leftArmDown,
      Joint.rightElbow: const Point(27, 12),
      Joint.rightWrist: const Point(24, -2),
      ..._legsApart,
    }),
  ),
  PoseTemplate(
    id: 'lipat-tangan',
    name: 'Lipat tangan',
    tip:
        'Lipat tangan di depan dada dan berdiri tegak. '
        'Cocok untuk kesan serius di foto profil. Untuk kesan ramah, pilih '
        'pose yang lebih terbuka.',
    skeleton: _body({
      Joint.leftElbow: const Point(64, 40),
      Joint.leftWrist: const Point(42, 37),
      Joint.rightElbow: const Point(36, 40),
      Joint.rightWrist: const Point(58, 37),
      Joint.leftKnee: const Point(57, 74),
      Joint.leftAnkle: const Point(57, 96),
      Joint.rightKnee: const Point(43, 74),
      Joint.rightAnkle: const Point(43, 96),
    }),
  ),
  PoseTemplate(
    id: 'jalan',
    name: 'Jalan candid',
    tip:
        'Melangkah pelan ke arah kamera seolah tidak sadar difoto. '
        'Ambil beberapa jepretan, pilih langkah yang paling luwes. Senyum '
        'spontan yang sampai ke mata terlihat lebih tulus.',
    skeleton: _body({
      Joint.leftElbow: const Point(68, 35),
      Joint.leftWrist: const Point(73, 47),
      Joint.rightElbow: const Point(36, 37),
      Joint.rightWrist: const Point(40, 50),
      Joint.leftKnee: const Point(63, 73),
      Joint.leftAnkle: const Point(70, 94),
      Joint.rightKnee: const Point(44, 75),
      Joint.rightAnkle: const Point(36, 95),
    }),
  ),
  PoseTemplate(
    id: 'tangan-dagu',
    name: 'Tangan di dagu',
    tip:
        'Setengah badan. Satu tangan menopang dagu, tangan lain menyilang '
        'di bawahnya. Cocok untuk foto close-up di kafe.',
    usesLegs: false,
    skeleton: _body({
      Joint.rightElbow: const Point(40, 42),
      Joint.rightWrist: const Point(48, 16),
      Joint.leftElbow: const Point(62, 40),
      Joint.leftWrist: const Point(40, 42),
    }),
  ),
];
