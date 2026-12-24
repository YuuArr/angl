import 'package:angl/features/aim/aim_controller.dart';
import 'package:angl/features/composition/grid_type.dart';

/// Keadaan kamera yang dipakai untuk mengecek langkah tutorial.
class TutorialSignals {
  const TutorialSignals({
    this.level = false,
    this.faceVisible = false,
    this.aim,
    this.aimAligned = false,
  });

  /// HP tegak dan lurus terhadap horizon.
  final bool level;
  final bool faceVisible;

  /// Acuan titik arah yang sedang aktif, bila ada.
  final AimSubject? aim;
  final bool aimAligned;
}

/// Cara sebuah langkah dianggap selesai.
enum TutorialCheck {
  /// Pengguna menekan "Sudah".
  manual(Duration.zero),
  level(Duration(milliseconds: 800)),
  face(Duration(milliseconds: 500)),
  faceOnThirds(Duration(milliseconds: 800)),
  objectTapped(Duration.zero),
  objectOnThirds(Duration(milliseconds: 800)),
  horizonOnThirds(Duration(milliseconds: 800)),

  /// Pengguna menekan tombol jepret.
  photo(Duration.zero);

  const TutorialCheck(this.hold);

  /// Berapa lama keadaannya harus bertahan sebelum langkah selesai.
  final Duration hold;

  bool isMetBy(TutorialSignals s) => switch (this) {
    manual || photo => false,
    level => s.level,
    face => s.faceVisible,
    faceOnThirds => s.aim == AimSubject.face && s.aimAligned,
    objectTapped => s.aim == AimSubject.object,
    objectOnThirds =>
      (s.aim == AimSubject.object || s.aim == AimSubject.detected) &&
          s.aimAligned,
    horizonOnThirds => s.aim == AimSubject.horizon && s.aimAligned,
  };

  /// Langkah yang dicek sendiri oleh aplikasi.
  bool get isAutomatic => this != manual && this != photo;
}

/// Animasi contoh kecil yang digambar di kartu langkah.
enum TutorialDemo {
  none,
  thirds,
  level,
  horizon,
  face,
  tap,
  lines,
  frame,
  zoom,
  tilt,
  sun,
}

class TutorialStep {
  const TutorialStep(
    this.text, {
    required this.check,
    this.demo = TutorialDemo.none,
  });

  final String text;
  final TutorialCheck check;
  final TutorialDemo demo;

  bool get isManual => check == TutorialCheck.manual;
}

/// Tutorial langsung di kamera untuk satu materi belajar.
class Tutorial {
  const Tutorial({required this.lessonId, required this.steps, this.grid});

  final String lessonId;

  /// Garis bantu yang dipasang selama tutorial.
  final GridType? grid;
  final List<TutorialStep> steps;
}
