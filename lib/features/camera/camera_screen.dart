import 'dart:async';

import 'package:angl/features/camera/camera_controls.dart';
import 'package:angl/features/camera/camera_mode.dart';
import 'package:angl/features/camera/error_view.dart';
import 'package:angl/features/composition/grid_overlay.dart';
import 'package:angl/features/composition/grid_type.dart';
import 'package:angl/features/horizon/horizon_level.dart';
import 'package:angl/features/horizon/horizon_math.dart';
import 'package:angl/features/horizon/horizon_stream.dart';
import 'package:angl/features/pose/pose_overlay.dart';
import 'package:angl/features/pose/pose_panel.dart';
import 'package:angl/features/pose/pose_session.dart';
import 'package:angl/features/pose/pose_templates.dart';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:material_ui/material_ui.dart';

const String _albumName = 'Angl';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  final Stream<HorizonReading?> _horizon = horizonStream().asBroadcastStream();
  late final PoseSession _pose = PoseSession(onAutoCapture: _onAutoCapture);

  List<CameraDescription> _cameras = const [];
  int _cameraIndex = 0;
  CameraController? _controller;
  String? _error;
  bool _busy = false;
  CameraMode _mode = CameraMode.composition;
  GridType _grid = GridType.thirds;
  bool _showHorizon = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_start());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final controller = _controller;
    _controller = null;
    unawaited(_pose.stop().then((_) => controller?.dispose()));
    _pose.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_cameras.isEmpty) return;
    if (state == AppLifecycleState.inactive) {
      unawaited(_closeCamera());
    } else if (state == AppLifecycleState.resumed && _controller == null) {
      unawaited(_openCamera());
    }
  }

  Future<void> _start() async {
    try {
      _cameras = await availableCameras();
    } on CameraException catch (e) {
      _setError('Kamera tidak bisa dibuka (${e.code}).');
      return;
    }
    if (_cameras.isEmpty) {
      _setError('HP ini tidak punya kamera yang bisa dipakai.');
      return;
    }
    await _openCamera();
  }

  Future<void> _closeCamera() async {
    final controller = _controller;
    if (controller == null) return;
    if (mounted) setState(() => _controller = null);
    await _pose.stop();
    await controller.dispose();
  }

  Future<void> _openCamera() async {
    await _closeCamera();
    final controller = CameraController(
      _cameras[_cameraIndex],
      ResolutionPreset.max,
      enableAudio: false,
      // Format satu plane yang bisa langsung dibaca ML Kit.
      imageFormatGroup: defaultTargetPlatform == TargetPlatform.iOS
          ? ImageFormatGroup.bgra8888
          : ImageFormatGroup.nv21,
    );
    if (mounted) setState(() => _error = null);
    try {
      await controller.initialize();
    } on CameraException catch (e) {
      await controller.dispose();
      _setError(
        e.code == 'CameraAccessDenied'
            ? 'Izin kamera ditolak. Izinkan kamera di Pengaturan, lalu coba lagi.'
            : 'Kamera gagal dibuka (${e.code}).',
      );
      return;
    }
    if (!mounted) {
      await controller.dispose();
      return;
    }
    setState(() => _controller = controller);
    if (_mode == CameraMode.pose) await _pose.start(controller);
  }

  void _setError(String message) {
    if (mounted) setState(() => _error = message);
  }

  Future<void> _setMode(CameraMode mode) async {
    if (mode == _mode) return;
    setState(() => _mode = mode);
    final controller = _controller;
    if (controller == null) return;
    if (mode == CameraMode.pose) {
      await _pose.start(controller);
    } else {
      await _pose.stop();
    }
  }

  void _onAutoCapture() {
    unawaited(HapticFeedback.mediumImpact());
    unawaited(_takePicture());
  }

  Future<void> _takePicture() async {
    final controller = _controller;
    if (controller == null || _busy) return;
    setState(() => _busy = true);
    // Stream frame harus berhenti sebelum memotret.
    final resumePose = _pose.isRunning;
    if (resumePose) await _pose.stop();
    try {
      final file = await controller.takePicture();
      await Gal.putImage(file.path, album: _albumName);
      _toast('Tersimpan di galeri (album $_albumName).');
    } on CameraException catch (e) {
      _toast('Gagal memotret (${e.code}).');
    } on GalException catch (e) {
      _toast('Foto gagal disimpan: ${e.type.message}');
    } finally {
      if (mounted) setState(() => _busy = false);
      if (resumePose && _mode == CameraMode.pose && _controller == controller) {
        await _pose.start(controller);
      }
    }
  }

  void _switchCamera() {
    _cameraIndex = (_cameraIndex + 1) % _cameras.length;
    unawaited(_openCamera());
  }

  void _showGridTip() {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (context) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_grid.label, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(_grid.tip),
            ],
          ),
        ),
      ),
    );
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: TopControls(
                grid: _grid,
                showHorizon: _showHorizon,
                onNextGrid: () => setState(() => _grid = _grid.next),
                onShowTip: _showGridTip,
                onToggleHorizon: () =>
                    setState(() => _showHorizon = !_showHorizon),
              ),
            ),
            Expanded(child: Center(child: _buildPreview())),
            if (_mode == CameraMode.pose)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: PosePanel(session: _pose, templates: poseTemplates),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SegmentedButton<CameraMode>(
                segments: [
                  for (final m in CameraMode.values)
                    ButtonSegment(value: m, label: Text(m.label)),
                ],
                selected: {_mode},
                showSelectedIcon: false,
                onSelectionChanged: (s) => unawaited(_setMode(s.first)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: BottomControls(
                busy: _busy || _controller == null,
                canSwitch: _cameras.length > 1,
                onShutter: () => unawaited(_takePicture()),
                onSwitchCamera: _switchCamera,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview() {
    final error = _error;
    if (error != null) return CameraErrorView(message: error, onRetry: _start);

    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const CircularProgressIndicator(color: Colors.white);
    }
    return CameraPreview(
      controller,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GridOverlay(type: _grid),
          if (_showHorizon) HorizonLevel(readings: _horizon),
          if (_mode == CameraMode.pose) PoseOverlay(session: _pose),
        ],
      ),
    );
  }
}
