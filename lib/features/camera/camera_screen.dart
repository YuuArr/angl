import 'dart:async';

import 'package:camera/camera.dart';
import 'package:gal/gal.dart';
import 'package:material_ui/material_ui.dart';

import 'package:angl/features/composition/grid_overlay.dart';
import 'package:angl/features/composition/grid_type.dart';
import 'package:angl/features/horizon/horizon_level.dart';
import 'package:angl/features/horizon/horizon_math.dart';
import 'package:angl/features/horizon/horizon_stream.dart';
import 'package:angl/features/camera/camera_controls.dart';

const String _albumName = 'Angl';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  final Stream<HorizonReading?> _horizon = horizonStream().asBroadcastStream();

  List<CameraDescription> _cameras = const [];
  int _cameraIndex = 0;
  CameraController? _controller;
  String? _error;
  bool _busy = false;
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
    unawaited(_controller?.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_cameras.isEmpty) return;
    if (state == AppLifecycleState.inactive) {
      final controller = _controller;
      if (controller == null) return;
      setState(() => _controller = null);
      unawaited(controller.dispose());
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

  Future<void> _openCamera() async {
    final old = _controller;
    final controller = CameraController(
      _cameras[_cameraIndex],
      ResolutionPreset.max,
      enableAudio: false,
    );
    setState(() {
      _controller = null;
      _error = null;
    });
    await old?.dispose();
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
  }

  void _setError(String message) {
    if (mounted) setState(() => _error = message);
  }

  Future<void> _takePicture() async {
    final controller = _controller;
    if (controller == null || _busy) return;
    setState(() => _busy = true);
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
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: BottomControls(
                busy: _busy || _controller == null,
                canSwitch: _cameras.length > 1,
                onShutter: _takePicture,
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
    if (error != null) return _ErrorView(message: error, onRetry: _start);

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
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.no_photography, color: Colors.white70, size: 48),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
        ],
      ),
    );
  }
}
