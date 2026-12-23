import 'dart:typed_data';
import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

/// Mengubah frame NV21 menjadi susunan rapat yang diminta ML Kit
/// (lebar × tinggi × 1,5 byte).
///
/// Di beberapa HP, setiap baris diberi padding sampai [bytesPerRow].
/// ML Kit menolak data seperti itu dengan `InputImageConverterError`,
/// jadi padding dibuang di sini. Null bila datanya terlalu pendek.
Uint8List? packNv21(
  Uint8List bytes, {
  required int width,
  required int height,
  required int bytesPerRow,
}) {
  final expected = width * height * 3 ~/ 2;
  if (bytesPerRow <= width) {
    if (bytes.length < expected) return null;
    return bytes.length == expected
        ? bytes
        : Uint8List.sublistView(bytes, 0, expected);
  }

  final rows = height + height ~/ 2;
  final needed = (rows - 1) * bytesPerRow + width;
  if (bytes.length < needed) return null;
  final out = Uint8List(expected);
  for (var row = 0; row < rows; row++) {
    final from = row * bytesPerRow;
    out.setRange(row * width, row * width + width, bytes, from);
  }
  return out;
}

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
  final size = Size(image.width.toDouble(), image.height.toDouble());
  if (format == InputImageFormat.bgra8888) {
    return InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: size,
        rotation: rotation,
        format: format,
        bytesPerRow: plane.bytesPerRow,
      ),
    );
  }

  final packed = packNv21(
    plane.bytes,
    width: image.width,
    height: image.height,
    bytesPerRow: plane.bytesPerRow,
  );
  if (packed == null) return null;
  return InputImage.fromBytes(
    bytes: packed,
    metadata: InputImageMetadata(
      size: size,
      rotation: rotation,
      format: format,
      bytesPerRow: image.width,
    ),
  );
}
