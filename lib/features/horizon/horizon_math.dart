import 'dart:math' as math;

/// Batas kemiringan (derajat) yang masih dianggap lurus.
const double levelToleranceDegrees = 1.0;

/// Di atas sudut ini (derajat dari tegak) HP dianggap mendatar,
/// misalnya saat memotret makanan dari atas. Horizon tidak berarti di sini.
const double _flatThresholdDegrees = 60;

/// Satu sampel akselerometer (m/s²) pada sumbu HP.
typedef Accel = ({double x, double y, double z});

/// Hasil baca kemiringan HP terhadap horizon.
class HorizonReading {
  const HorizonReading({required this.rollDegrees, required this.tiltDegrees});

  /// Putaran HP searah jarum jam dari posisi tegak, -180..180.
  /// Dipakai untuk memutar garis horizon di layar.
  final double rollDegrees;

  /// Selisih dari posisi lurus terdekat (tegak atau menyamping), -45..45.
  /// Positif berarti HP miring searah jarum jam.
  final double tiltDegrees;

  bool get isLevel => tiltDegrees.abs() < levelToleranceDegrees;
}

/// Membaca kemiringan dari akselerometer, atau null bila HP mendatar.
HorizonReading? readHorizon(double x, double y, double z) {
  final inPlane = math.sqrt(x * x + y * y);
  final fromUpright = math.atan2(z.abs(), inPlane) * 180 / math.pi;
  if (fromUpright > _flatThresholdDegrees) return null;

  final roll = math.atan2(-x, y) * 180 / math.pi;
  final tilt = roll - (roll / 90).round() * 90;
  return HorizonReading(rollDegrees: roll, tiltDegrees: tilt);
}

/// Low-pass filter supaya garis horizon tidak bergetar.
/// [alpha] kecil berarti lebih halus tapi lebih lambat bereaksi.
Accel smoothAccel(Accel? previous, Accel sample, {double alpha = 0.15}) {
  if (previous == null) return sample;
  double mix(double old, double fresh) => old + alpha * (fresh - old);
  return (
    x: mix(previous.x, sample.x),
    y: mix(previous.y, sample.y),
    z: mix(previous.z, sample.z),
  );
}
