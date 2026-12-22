import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

/// Mengubah frame kamera menjadi input ML Kit.
///
/// Mengembalikan null bila formatnya tidak didukung. Kamera harus dibuka
/// dengan `ImageFormatGroup.nv21` (Android) atau `bgra8888` (iOS), yang
/// keduanya menghasilkan satu plane.
InputImage? inputImageFrom(CameraImage image, int sensorOrientation) {
  final rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
  final raw = image.format.raw;
  final format = raw is int ? InputImageFormatValue.fromRawValue(raw) : null;
  if (rotation == null || format == null) return null;
  if (format != InputImageFormat.nv21 && format != InputImageFormat.bgra8888) {
    return null;
  }
  if (image.planes.length != 1) return null;

  final plane = image.planes.first;
  return InputImage.fromBytes(
    bytes: plane.bytes,
    metadata: InputImageMetadata(
      size: Size(image.width.toDouble(), image.height.toDouble()),
      rotation: rotation,
      format: format,
      bytesPerRow: plane.bytesPerRow,
    ),
  );
}
