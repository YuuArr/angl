import 'package:sensors_plus/sensors_plus.dart';

import 'package:angl/features/horizon/horizon_math.dart';

/// Aliran pembacaan horizon dari akselerometer, sudah dihaluskan.
Stream<HorizonReading?> horizonStream() {
  Accel? smoothed;
  return accelerometerEventStream(samplingPeriod: SensorInterval.gameInterval)
      .map((e) {
        smoothed = smoothAccel(smoothed, (x: e.x, y: e.y, z: e.z));
        final s = smoothed!;
        return readHorizon(s.x, s.y, s.z);
      });
}
