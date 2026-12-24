import 'dart:async';

import 'package:angl/features/aim/object_picker.dart';
import 'package:angl/features/pose/camera_image_input.dart';
import 'package:angl/features/pose/mlkit_skeleton.dart';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';

/// Menjalankan deteksi objek ML Kit (model bawaan, di HP, tanpa internet)
/// pada frame kamera dan melaporkan kotak objek ternormalisasi.
class ObjectSession {
  ObjectSession({required this.onResult});

  /// Dipanggil dengan semua kotak objek dari satu frame.
  final void Function(List<ObjectBox> boxes) onResult;

  final ObjectDetector _detector = ObjectDetector(
    options: ObjectDetectorOptions(
      mode: DetectionMode.stream,
      classifyObjects: true,
      multipleObjects: true,
    ),
  );

  /// Hanya berjalan saat titik arah pemandangan dipakai.
  bool enabled = false;

  /// Pesan galat terakhir, null bila deteksi berjalan normal.
  String? error;

  bool _busy = false;
  bool _closed = false;

  Future<void> process(CameraImage image, CameraDescription camera) async {
    if (!enabled || _busy || _closed) return;
    _busy = true;
    try {
      final input = inputImageFrom(image, camera.sensorOrientation);
      if (input == null) return;
      final objects = await _detector.processImage(input);
      if (!enabled || _closed) return;
      error = null;
      final size = uprightImageSize(
        Size(image.width.toDouble(), image.height.toDouble()),
        camera.sensorOrientation,
      );
      onResult([
        for (final o in objects)
          ObjectBox(
            rect: Rect.fromLTRB(
              o.boundingBox.left / size.width,
              o.boundingBox.top / size.height,
              o.boundingBox.right / size.width,
              o.boundingBox.bottom / size.height,
            ),
            trackingId: o.trackingId,
            label: _bestLabel(o.labels),
          ),
      ]);
    } on PlatformException catch (e) {
      error = 'Deteksi objek gagal (${e.code}).';
      onResult(const []);
    } finally {
      _busy = false;
    }
  }

  static String? _bestLabel(List<Label> labels) {
    if (labels.isEmpty) return null;
    return labels.reduce((a, b) => b.confidence > a.confidence ? b : a).text;
  }

  void close() {
    _closed = true;
    unawaited(_detector.close());
  }
}
