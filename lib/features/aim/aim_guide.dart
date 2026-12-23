import 'dart:math';

/// Arah yang perlu dilakukan supaya mata orang pas di titik target.
enum AimHint { aligned, moveLeft, moveRight, raise, lower }

/// Jarak (pecahan lebar atau tinggi layar) yang masih dianggap pas.
const double aimTolerance = 0.05;

/// Seberapa jauh wajah harus melewati tengah sebelum target pindah sisi,
/// supaya titik target tidak lompat-lompat saat wajah di tengah.
const double _switchMargin = 0.08;

const Point<double> _upperLeft = Point(1 / 3, 1 / 3);
const Point<double> _upperRight = Point(2 / 3, 1 / 3);

/// Titik rule of thirds atas yang paling dekat dengan wajah.
///
/// Semua koordinat ternormalisasi: (0,0) kiri atas, (1,1) kanan bawah.
Point<double> aimTargetFor(Point<double> eye, {Point<double>? previous}) {
  if (previous == _upperLeft && eye.x < 0.5 + _switchMargin) return previous!;
  if (previous == _upperRight && eye.x > 0.5 - _switchMargin) return previous!;
  return eye.x < 0.5 ? _upperLeft : _upperRight;
}

class AimGuide {
  const AimGuide({required this.eye, required this.target, required this.hint});

  final Point<double> eye;
  final Point<double> target;
  final AimHint hint;

  bool get aligned => hint == AimHint.aligned;
}

/// Membandingkan posisi mata dengan [target] dan memilih satu arahan,
/// dari sumbu yang selisihnya paling besar.
AimGuide aimGuide(
  Point<double> eye,
  Point<double> target, {
  double tolerance = aimTolerance,
}) {
  final dx = eye.x - target.x;
  final dy = eye.y - target.y;
  final AimHint hint;
  if (dx.abs() <= tolerance && dy.abs() <= tolerance) {
    hint = AimHint.aligned;
  } else if (dx.abs() >= dy.abs()) {
    // Wajah di kanan target: HP digeser ke kanan supaya wajah pindah ke kiri.
    hint = dx > 0 ? AimHint.moveRight : AimHint.moveLeft;
  } else {
    // Mata terlalu bawah: HP diturunkan supaya wajah naik di layar.
    hint = dy > 0 ? AimHint.lower : AimHint.raise;
  }
  return AimGuide(eye: eye, target: target, hint: hint);
}

/// Kalimat arahan. Kamera depan memakai wajah sebagai acuan arah kiri dan
/// kanan, karena preview-nya seperti cermin.
String aimHintText(AimHint hint, {required bool frontCamera}) => switch (hint) {
  AimHint.aligned => 'Pas! Mata sudah di titik. Jepret sekarang',
  AimHint.moveRight =>
    frontCamera ? 'Geser wajahmu ke kiri layar' : 'Geser HP ke kanan',
  AimHint.moveLeft =>
    frontCamera ? 'Geser wajahmu ke kanan layar' : 'Geser HP ke kiri',
  AimHint.lower => 'Turunkan HP sedikit',
  AimHint.raise => 'Naikkan HP sedikit',
};
