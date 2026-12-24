import 'dart:math' as math;

import 'package:angl/features/horizon/horizon_math.dart';

/// Sudut pandang kamera (radian) dalam posisi HP tegak.
class CameraFov {
  const CameraFov({required this.horizontal, required this.vertical});

  final double horizontal;
  final double vertical;
}

/// Perkiraan kamera utama HP (setara 24 mm, foto 4:3) dalam posisi tegak:
/// sisi pendek sekitar 59°, sisi panjang sekitar 74°. Plugin kamera tidak
/// memberi tahu sudut aslinya, jadi angka ini hanya perkiraan untuk zoom 1×.
const CameraFov defaultBackFov = CameraFov(
  horizontal: 58.7 * math.pi / 180,
  vertical: 73.7 * math.pi / 180,
);

/// Arah sebuah titik dari kamera: yaw positif ke kanan layar, pitch
/// positif ke bawah layar.
typedef ViewAngles = ({double yaw, double pitch});

/// Titik layar ternormalisasi (0..1) menjadi arah dari kamera.
ViewAngles screenToAngles(math.Point<double> p, CameraFov fov) => (
  yaw: math.atan((p.x - 0.5) * 2 * math.tan(fov.horizontal / 2)),
  pitch: math.atan((p.y - 0.5) * 2 * math.tan(fov.vertical / 2)),
);

/// Arah dari kamera menjadi titik layar ternormalisasi, null bila arah itu
/// ada di samping atau belakang kamera.
math.Point<double>? anglesToScreen(ViewAngles a, CameraFov fov) {
  if (a.yaw.abs() >= math.pi / 2 || a.pitch.abs() >= math.pi / 2) return null;
  return math.Point(
    0.5 + math.tan(a.yaw) / (2 * math.tan(fov.horizontal / 2)),
    0.5 + math.tan(a.pitch) / (2 * math.tan(fov.vertical / 2)),
  );
}

/// Titik potong rule of thirds yang paling dekat dengan [p].
math.Point<double> nearestThirdsPoint(math.Point<double> p) =>
    math.Point(p.x < 0.5 ? 1 / 3 : 2 / 3, p.y < 0.5 ? 1 / 3 : 2 / 3);

/// Perkiraan letak horizon (0 atas, 1 bawah layar) dari gravitasi, untuk
/// kamera belakang dengan HP tegak. Null bila HP menyamping, terbalik, atau
/// horizon jauh di luar layar.
///
/// Akselerometer menunjuk ke atas saat diam. Kamera belakang melihat ke
/// arah -z, jadi sudut dongaknya asin(-z / |g|).
double? horizonScreenY(Accel g, CameraFov fov) {
  final n = math.sqrt(g.x * g.x + g.y * g.y + g.z * g.z);
  if (n == 0 || g.y <= g.x.abs()) return null;
  final elevation = math.asin((-g.z / n).clamp(-1.0, 1.0));
  if (elevation.abs() >= math.pi / 2 - 0.01) return null;
  return 0.5 + math.tan(elevation) / (2 * math.tan(fov.vertical / 2));
}

/// Garis sepertiga (atas atau bawah) untuk horizon, tidak berpindah
/// sebelum horizon jelas melewati tengah layar.
double horizonTargetFor(double horizonY, {double? previous}) {
  const margin = 0.08;
  if (previous == 2 / 3 && horizonY > 0.5 - margin) return previous!;
  if (previous == 1 / 3 && horizonY < 0.5 + margin) return previous!;
  return horizonY < 0.5 ? 1 / 3 : 2 / 3;
}

/// Titik potong rule of thirds untuk objek yang bergerak, dengan aturan
/// tidak-mudah-pindah yang sama dengan horizon di tiap sumbu.
math.Point<double> thirdsTargetFor(
  math.Point<double> p, {
  math.Point<double>? previous,
}) => math.Point(
  horizonTargetFor(p.x, previous: previous?.x),
  horizonTargetFor(p.y, previous: previous?.y),
);
