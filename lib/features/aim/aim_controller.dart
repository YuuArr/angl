import 'dart:math';

import 'package:angl/features/aim/aim_guide.dart';
import 'package:angl/features/aim/scene_geometry.dart';
import 'package:angl/features/horizon/horizon_math.dart';
import 'package:flutter/foundation.dart';

/// Apa yang sedang diarahkan ke titik target.
enum AimSubject { face, object, horizon }

class AimView {
  const AimView({required this.subject, required this.guide});

  final AimSubject subject;
  final AimGuide guide;
}

const double _objectTolerance = 0.04;
const double _horizonTolerance = 0.03;

/// Objek dilepas bila sudah sejauh ini di luar layar.
const double _offScreenMargin = 0.25;

/// Menggabungkan semua acuan titik arah: wajah dari deteksi pose, objek
/// yang diketuk (dilacak dengan giroskop), dan horizon (dari gravitasi).
///
/// Di mode pemandangan urutannya objek, wajah, lalu horizon. Di luar mode
/// itu hanya wajah.
class AimController extends ChangeNotifier {
  AimController({this.fov = defaultBackFov, this.onAligned});

  final CameraFov fov;

  /// Dipanggil sekali setiap kali acuan baru pas di target.
  final VoidCallback? onAligned;

  bool _scene = false;
  bool _front = false;

  Point<double>? _face;
  Point<double>? _faceTarget;

  ViewAngles? _object;
  Point<double>? _objectTarget;

  Accel? _gravity;
  double? _horizonTarget;

  bool _wasAligned = false;
  AimView? _view;

  AimView? get view => _view;

  bool get _sceneActive => _scene && !_front;

  String get idleText => _sceneActive
      ? 'Ketuk objek utama, atau arahkan ke wajah, untuk titik arah'
      : 'Arahkan kamera ke wajah untuk titik arah';

  /// [scene] true di mode Komposisi; kamera depan tidak memakai objek dan
  /// horizon karena sensornya menghadap ke arah lain.
  void setContext({required bool scene, required bool frontCamera}) {
    _scene = scene;
    _front = frontCamera;
    if (!_sceneActive) _object = null;
    _recompute();
  }

  void updateFace(Point<double>? eye) {
    _face = eye;
    _recompute();
  }

  void updateGravity(Accel g) {
    _gravity = g;
    if (_sceneActive) _recompute();
  }

  void tap(Point<double> p) {
    if (!_sceneActive) return;
    _object = screenToAngles(p, fov);
    _objectTarget = nearestThirdsPoint(p);
    _recompute();
  }

  void clearSubject() {
    _object = null;
    _recompute();
  }

  /// Kecepatan putar giroskop (rad/s) pada sumbu x dan y HP selama
  /// [seconds]. Putaran +y membelokkan kamera belakang ke kiri sehingga
  /// objek bergeser ke kanan layar; putaran +x mendongakkan kamera sehingga
  /// objek turun.
  void rotate({
    required double wx,
    required double wy,
    required double seconds,
  }) {
    final o = _object;
    if (o == null) return;
    _object = (yaw: o.yaw + wy * seconds, pitch: o.pitch + wx * seconds);
    _recompute();
  }

  void _recompute() {
    final view = _compute();
    final aligned = view?.guide.aligned ?? false;
    if (aligned && !_wasAligned) onAligned?.call();
    _wasAligned = aligned;
    _view = view;
    notifyListeners();
  }

  AimView? _compute() {
    if (_sceneActive) {
      final object = _objectView();
      if (object != null) return object;
    }
    final face = _face;
    if (face != null) {
      final target = aimTargetFor(face, previous: _faceTarget);
      _faceTarget = target;
      return AimView(subject: AimSubject.face, guide: aimGuide(face, target));
    }
    return _sceneActive ? _horizonView() : null;
  }

  AimView? _objectView() {
    final o = _object;
    final target = _objectTarget;
    if (o == null || target == null) return null;
    final p = anglesToScreen(o, fov);
    const lo = -_offScreenMargin;
    const hi = 1 + _offScreenMargin;
    if (p == null || p.x < lo || p.x > hi || p.y < lo || p.y > hi) {
      _object = null;
      return null;
    }
    return AimView(
      subject: AimSubject.object,
      guide: aimGuide(p, target, tolerance: _objectTolerance),
    );
  }

  AimView? _horizonView() {
    final g = _gravity;
    if (g == null) return null;
    final y = horizonScreenY(g, fov);
    if (y == null) return null;
    final target = horizonTargetFor(y, previous: _horizonTarget);
    _horizonTarget = target;
    return AimView(
      subject: AimSubject.horizon,
      guide: aimGuide(
        Point(0.5, y),
        Point(0.5, target),
        tolerance: _horizonTolerance,
      ),
    );
  }
}

/// Kalimat arahan sesuai acuan yang sedang dipakai.
String aimViewText(AimView view, {required bool frontCamera}) =>
    switch (view.subject) {
      AimSubject.face => aimHintText(view.guide.hint, frontCamera: frontCamera),
      AimSubject.object => switch (view.guide.hint) {
        AimHint.aligned => 'Pas! Objek di titik. Jepret sekarang',
        AimHint.moveRight => 'Geser HP ke kanan',
        AimHint.moveLeft => 'Geser HP ke kiri',
        AimHint.raise => 'Arahkan HP sedikit ke atas',
        AimHint.lower => 'Arahkan HP sedikit ke bawah',
      },
      AimSubject.horizon => switch (view.guide.hint) {
        AimHint.aligned => 'Pas! Horizon di garis sepertiga',
        AimHint.raise => 'Arahkan HP sedikit ke atas',
        AimHint.lower => 'Arahkan HP sedikit ke bawah',
        // Horizon hanya punya arah naik-turun.
        AimHint.moveRight || AimHint.moveLeft => 'Luruskan HP',
      },
    };
