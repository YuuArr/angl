import 'dart:async';
import 'dart:math';

import 'package:angl/features/pose/auto_shutter.dart';
import 'package:angl/features/pose/camera_image_input.dart';
import 'package:angl/features/pose/mlkit_skeleton.dart';
import 'package:angl/features/pose/pose_matching.dart';
import 'package:angl/features/pose/pose_templates.dart';
import 'package:angl/features/pose/skeleton.dart';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

/// Menjalankan deteksi pose pada frame kamera dan menyimpan hasil terbaru.
class PoseSession extends ChangeNotifier {
  PoseSession({required this.onAutoCapture});

  /// Dipanggil saat pose sudah cocok cukup lama dan jepret otomatis aktif.
  final VoidCallback onAutoCapture;

  final PoseDetector _detector = PoseDetector(
    options: PoseDetectorOptions(
      mode: PoseDetectionMode.stream,
      model: PoseDetectionModel.base,
    ),
  );
  final AutoShutter _shutter = AutoShutter();

  CameraController? _controller;
  bool _busy = false;
  bool _disposed = false;

  PoseTemplate template = poseTemplates.first;
  bool autoCapture = true;

  /// Contoh pose dicerminkan, untuk melakukannya dengan sisi tubuh lain.
  bool mirrored = false;

  /// Setiap frame kamera juga diberikan ke sini (deteksi objek dan
  /// ketajaman), termasuk saat deteksi pose dimatikan.
  void Function(CameraImage image, CameraDescription camera)? onFrame;

  bool _poseEnabled = true;

  /// Deteksi pose bisa dimatikan sementara stream kamera tetap berjalan.
  bool get poseEnabled => _poseEnabled;
  set poseEnabled(bool value) {
    if (value == _poseEnabled) return;
    _poseEnabled = value;
    if (!value) {
      live = null;
      eyes = null;
      match = null;
      _notify();
    }
  }

  Skeleton? live;

  /// Titik tengah mata dalam piksel gambar tegak, untuk titik arah.
  Point<double>? eyes;
  Size? imageSize;
  PoseMatch? match;
  String? error;

  bool get isRunning => _controller != null;

  /// Contoh pose yang sedang dipakai, sudah dicerminkan bila perlu.
  Skeleton get targetSkeleton =>
      mirrored ? mirrorSkeleton(template.skeleton) : template.skeleton;
  double get progress => autoCapture ? _shutter.progress : 0;

  Future<void> start(CameraController controller) async {
    if (_controller != null) return;
    _controller = controller;
    error = null;
    try {
      await controller.startImageStream(_onImage);
    } on CameraException catch (e) {
      _controller = null;
      error = 'Deteksi pose tidak bisa dimulai (${e.code}).';
    }
    _notify();
  }

  Future<void> stop() async {
    final controller = _controller;
    _controller = null;
    live = null;
    eyes = null;
    match = null;
    if (controller != null && controller.value.isStreamingImages) {
      try {
        await controller.stopImageStream();
      } on CameraException {
        // Kamera sudah ditutup; tidak ada stream yang perlu dihentikan.
      }
    }
    _notify();
  }

  void selectTemplate(PoseTemplate t) {
    template = t;
    _notify();
  }

  void toggleMirror() {
    mirrored = !mirrored;
    _notify();
  }

  void toggleAutoCapture() {
    autoCapture = !autoCapture;
    _notify();
  }

  Future<void> _onImage(CameraImage image) async {
    final controller = _controller;
    if (controller == null) return;
    onFrame?.call(image, controller.description);
    if (_busy || !_poseEnabled) return;
    _busy = true;
    try {
      final description = controller.description;
      final input = inputImageFrom(image, description.sensorOrientation);
      if (input == null) {
        error = 'Format gambar kamera tidak didukung untuk deteksi pose.';
        return;
      }
      final poses = await _detector.processImage(input);
      if (_controller == null) return;
      error = null;
      _update(
        poses,
        uprightImageSize(
          Size(image.width.toDouble(), image.height.toDouble()),
          description.sensorOrientation,
        ),
        description.lensDirection == CameraLensDirection.front,
      );
    } on PlatformException catch (e) {
      error = 'Deteksi pose gagal (${e.code}: ${e.message ?? '-'}).';
    } finally {
      _busy = false;
      _notify();
    }
  }

  /// Posisi mata ternormalisasi (0..1), null bila wajah tidak terlihat.
  Point<double>? get eyesNormalized {
    final e = eyes;
    final size = imageSize;
    if (e == null || size == null) return null;
    return Point(e.x / size.width, e.y / size.height);
  }

  void _update(List<Pose> poses, Size size, bool mirror) {
    imageSize = size;
    eyes = poses.isEmpty
        ? null
        : eyeCenterFromPose(
            poses.first,
            imageWidth: size.width,
            mirror: mirror,
          );
    live = poses.isEmpty
        ? null
        : skeletonFromPose(poses.first, imageWidth: size.width, mirror: mirror);
    final current = live;
    match = current == null
        ? const PoseMatch(score: null, hint: PoseHint.showWholeBody)
        : matchPose(current, targetSkeleton, usesLegs: template.usesLegs);
    final fire = _shutter.update(match?.score, DateTime.now());
    if (fire && autoCapture) onAutoCapture();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_detector.close());
    super.dispose();
  }
}
