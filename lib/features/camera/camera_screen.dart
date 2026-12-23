import 'dart:async';
import 'dart:math';

import 'package:angl/features/aim/aim_controller.dart';
import 'package:angl/features/aim/aim_overlay.dart';
import 'package:angl/features/analysis/analysis_client.dart';
import 'package:angl/features/analysis/analysis_screen.dart';
import 'package:angl/features/camera/camera_controls.dart';
import 'package:angl/features/history/history_location.dart';
import 'package:angl/features/history/history_screen.dart';
import 'package:angl/features/history/history_store.dart';
import 'package:angl/features/learn/learn_view.dart';
import 'package:angl/features/spots/spots_screen.dart';
import 'package:angl/features/camera/camera_mode.dart';
import 'package:angl/features/camera/error_view.dart';
import 'package:angl/features/camera/photo_capture.dart';
import 'package:angl/features/composition/grid_overlay.dart';
import 'package:angl/features/composition/grid_type.dart';
import 'package:angl/features/horizon/horizon_level.dart';
import 'package:angl/features/horizon/horizon_math.dart';
import 'package:angl/features/horizon/horizon_stream.dart';
import 'package:angl/features/pose/pose_hint_text.dart';
import 'package:angl/features/pose/pose_overlay.dart';
import 'package:angl/features/pose/pose_panel.dart';
import 'package:angl/features/pose/pose_session.dart';
import 'package:angl/features/pose/pose_templates.dart';
import 'package:angl/features/self_shoot/self_panel.dart';
import 'package:angl/features/self_shoot/self_shoot_controller.dart';
import 'package:angl/features/self_shoot/voice_coach.dart';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:gal/gal.dart' show GalException;
import 'package:material_ui/material_ui.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

/// Jumlah foto per jepretan di Mode Sendiri.
const int _burstCount = 3;

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  final Stream<HorizonReading?> _horizon = horizonStream().asBroadcastStream();
  late final PoseSession _pose = PoseSession(onAutoCapture: _onAutoCapture);
  final AimController _aim = AimController(
    onAligned: () => unawaited(HapticFeedback.selectionClick()),
  );
  StreamSubscription<GyroscopeEvent>? _gyroSub;
  StreamSubscription<AccelerometerEvent>? _accelSub;
  DateTime? _lastGyro;
  Accel? _gravity;
  final VoiceCoach _voice = VoiceCoach();
  final AnalysisClient _analysisClient = AnalysisClient();
  late final Future<HistoryStore> _history = openDeviceHistory();
  late final SelfShootController _self = SelfShootController(
    takeBurst: () => _capture(count: _burstCount),
    speak: _voice.say,
  );

  List<CameraDescription> _cameras = const [];
  int _cameraIndex = 0;
  CameraController? _controller;
  String? _error;
  bool _busy = false;
  CameraMode _mode = CameraMode.composition;
  GridType _grid = GridType.thirds;
  bool _showHorizon = true;

  /// Titik arah: deteksi wajah ikut berjalan di semua mode.
  bool _aimOn = true;

  bool get _detecting => _mode.usesPose || _aimOn;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pose
      ..addListener(_coachPose)
      ..addListener(_feedAim);
    unawaited(_voice.init());
    unawaited(_start());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final controller = _controller;
    _controller = null;
    unawaited(_pose.stop().then((_) => controller?.dispose()));
    _pose
      ..removeListener(_coachPose)
      ..removeListener(_feedAim);
    _pose.dispose();
    unawaited(_gyroSub?.cancel());
    unawaited(_accelSub?.cancel());
    _aim.dispose();
    _self.dispose();
    unawaited(_voice.stop());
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
    _self.cancel();
    await _pose.stop();
    await controller.dispose();
  }

  Future<void> _openCamera() async {
    await _closeCamera();
    if (mounted) setState(() => _error = null);
    CameraException? failure;
    // Sebagian HP menolak resolusi maksimum untuk gabungan preview, foto,
    // dan analisis frame (IllegalArgumentException dari CameraX), jadi
    // dicoba resolusi yang lebih rendah.
    for (final preset in _presets) {
      final controller = CameraController(
        _cameras[_cameraIndex],
        preset,
        enableAudio: false,
        // Format satu plane yang bisa langsung dibaca ML Kit.
        imageFormatGroup: defaultTargetPlatform == TargetPlatform.iOS
            ? ImageFormatGroup.bgra8888
            : ImageFormatGroup.nv21,
      );
      try {
        await controller.initialize();
      } on CameraException catch (e) {
        await controller.dispose();
        failure = e;
        if (e.code == 'CameraAccessDenied') break;
        continue;
      }
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _controller = controller);
      _syncAim();
      if (_detecting) await _pose.start(controller);
      return;
    }
    _setError(
      failure?.code == 'CameraAccessDenied'
          ? 'Izin kamera ditolak. Izinkan kamera di Pengaturan, lalu coba lagi.'
          : 'Kamera gagal dibuka (${failure?.code}: '
                '${failure?.description ?? '-'}).',
    );
  }

  static const List<ResolutionPreset> _presets = [
    ResolutionPreset.max,
    ResolutionPreset.veryHigh,
    ResolutionPreset.high,
  ];

  void _setError(String message) {
    if (mounted) setState(() => _error = message);
  }

  Future<void> _setMode(CameraMode mode) async {
    if (mode == _mode) return;
    _self.cancel();
    setState(() => _mode = mode);
    _syncAim();
    // Di Mode Sendiri, pose yang cocok memicu hitung mundur.
    if (mode == CameraMode.self && !_pose.autoCapture) {
      _pose.toggleAutoCapture();
    }
    if (mode == CameraMode.self && _voice.enabled && !_voice.hasIndonesian) {
      _toast(
        'Suara Bahasa Indonesia belum terpasang. Pasang lewat Pengaturan > '
        'Text-to-speech, atau panduan memakai suara bawaan.',
      );
    }
    await _syncDetection();
  }

  /// Menyalakan atau mematikan deteksi pose sesuai mode dan titik arah.
  Future<void> _syncDetection() async {
    final controller = _controller;
    if (controller == null) return;
    if (_detecting) {
      await _pose.start(controller);
    } else {
      await _pose.stop();
    }
  }

  void _toggleAim() {
    setState(() => _aimOn = !_aimOn);
    _syncAim();
    unawaited(_syncDetection());
  }

  void _feedAim() => _aim.updateFace(_pose.eyesNormalized);

  bool get _frontCamera =>
      _cameras.isNotEmpty &&
      _cameras[_cameraIndex].lensDirection == CameraLensDirection.front;

  /// Menyesuaikan titik arah dengan mode dan kamera, dan menyalakan sensor
  /// gerak hanya saat titik arah pemandangan dipakai.
  void _syncAim() {
    final scene = _aimOn && _mode == CameraMode.composition && !_frontCamera;
    _aim.setContext(
      scene: _mode == CameraMode.composition,
      frontCamera: _frontCamera,
    );
    if (scene && _gyroSub == null) {
      _lastGyro = null;
      _gyroSub = gyroscopeEventStream(
        samplingPeriod: SensorInterval.gameInterval,
      ).listen(_onGyro, onError: (Object _) {});
      _accelSub = accelerometerEventStream(
        samplingPeriod: SensorInterval.gameInterval,
      ).listen(_onAccel, onError: (Object _) {});
    } else if (!scene && _gyroSub != null) {
      unawaited(_gyroSub?.cancel());
      unawaited(_accelSub?.cancel());
      _gyroSub = null;
      _accelSub = null;
    }
  }

  void _onGyro(GyroscopeEvent e) {
    final last = _lastGyro;
    _lastGyro = e.timestamp;
    if (last == null) return;
    final seconds = e.timestamp.difference(last).inMicroseconds / 1e6;
    // Jeda panjang (misalnya aplikasi di latar belakang) tidak dihitung.
    if (seconds <= 0 || seconds > 0.2) return;
    _aim.rotate(wx: e.x, wy: e.y, seconds: seconds);
  }

  void _onAccel(AccelerometerEvent e) {
    final g = smoothAccel(_gravity, (x: e.x, y: e.y, z: e.z));
    _gravity = g;
    _aim.updateGravity(g);
  }

  void _onPreviewTap(TapUpDetails d, Size size) {
    if (!_aimOn || _mode != CameraMode.composition) return;
    _aim.tap(
      Point(d.localPosition.dx / size.width, d.localPosition.dy / size.height),
    );
  }

  void _onAutoCapture() {
    switch (_mode) {
      case CameraMode.pose:
        unawaited(HapticFeedback.mediumImpact());
        unawaited(_takePicture());
      case CameraMode.self:
        _self.onPoseMatched();
      case CameraMode.composition:
        break;
    }
  }

  /// Membacakan saran pose selama Mode Sendiri menunggu pose cocok.
  void _coachPose() {
    final match = _pose.match;
    if (_mode != CameraMode.self || match == null) return;
    if (_self.phase != SelfShootPhase.waitingForPose) return;
    _voice.say(poseHintText(match));
  }

  void _onShutter() {
    if (_mode != CameraMode.self) {
      unawaited(_takePicture());
    } else if (_self.isBusy) {
      _self.cancel();
    } else {
      _self.start();
    }
  }

  Future<void> _takePicture() async {
    final message = await _capture(count: 1);
    if (message != null) _toast(message);
  }

  Future<void> _push(Widget screen) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));

  /// Membuka materi belajar; "Coba di kamera" memasang garis bantunya.
  Future<void> _openLearn() async {
    final grid = await Navigator.push<GridType>(
      context,
      MaterialPageRoute(builder: (_) => const LearnScreen()),
    );
    if (grid == null || !mounted) return;
    setState(() {
      _grid = grid;
      _showHorizon = true;
    });
    if (_mode != CameraMode.composition) {
      unawaited(_setMode(CameraMode.composition));
    }
  }

  Future<void> _openHistory() async {
    final store = await _history;
    if (mounted) await _push(HistoryScreen(store: store));
  }

  /// Memotret satu foto sementara lalu membuka layar analisis AI.
  Future<void> _openAnalysis() async {
    if (!_analysisClient.isConfigured) {
      await _showAiNotConfigured();
      return;
    }
    final controller = _controller;
    if (controller == null || _busy || _self.isBusy) return;
    setState(() => _busy = true);
    final resumePose = _pose.isRunning;
    if (resumePose) await _pose.stop();
    try {
      final file = await controller.takePicture();
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => AnalysisScreen(
            photoPath: file.path,
            client: _analysisClient,
            history: _history,
            initialMode: _mode == CameraMode.composition
                ? AnalysisMode.landscape
                : AnalysisMode.portrait,
          ),
        ),
      );
    } on CameraException catch (e) {
      _toast('Gagal memotret (${e.code}).');
    } finally {
      if (mounted) setState(() => _busy = false);
      if (resumePose && _detecting && _controller == controller) {
        await _pose.start(controller);
      }
    }
  }

  Future<void> _showAiNotConfigured() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Layanan AI belum diatur'),
      content: const Text(
        'Build ini belum terhubung ke server analisis. Ikuti panduan '
        'docs/DEPLOY.md di repository untuk memasang server gratis, '
        'lalu build ulang aplikasinya.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Mengerti'),
        ),
      ],
    ),
  );

  /// Memotret [count] kali dan menyimpan yang paling tajam.
  /// Mengembalikan kalimat hasil, atau null bila sedang sibuk.
  Future<String?> _capture({required int count}) async {
    final controller = _controller;
    if (controller == null || _busy) return null;
    setState(() => _busy = true);
    // Stream frame harus berhenti sebelum memotret.
    final resumePose = _pose.isRunning;
    if (resumePose) await _pose.stop();
    try {
      return await captureBest(controller, count: count);
    } on CameraException catch (e) {
      return 'Gagal memotret (${e.code}).';
    } on GalException catch (e) {
      return 'Foto gagal disimpan: ${e.type.message}';
    } finally {
      if (mounted) setState(() => _busy = false);
      if (resumePose && _mode.usesPose && _controller == controller) {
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
                aimOn: _aimOn,
                onToggleAim: _toggleAim,
                onNextGrid: () => setState(() => _grid = _grid.next),
                onShowTip: _showGridTip,
                onToggleHorizon: () =>
                    setState(() => _showHorizon = !_showHorizon),
                onOpenSpots: () => unawaited(_push(const SpotsScreen())),
                onOpenHistory: () => unawaited(_openHistory()),
                onOpenLearn: () => unawaited(_openLearn()),
              ),
            ),
            Expanded(child: Center(child: _buildPreview())),
            if (_mode == CameraMode.self)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SelfPanel(
                  controller: _self,
                  voiceOn: _voice.enabled,
                  onToggleVoice: () =>
                      setState(() => _voice.enabled = !_voice.enabled),
                ),
              ),
            if (_mode.usesPose)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: PosePanel(
                  session: _pose,
                  templates: poseTemplates,
                  showAutoCapture: _mode == CameraMode.pose,
                ),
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
              child: ListenableBuilder(
                listenable: _self,
                builder: (context, _) => BottomControls(
                  busy: _busy || _controller == null,
                  armed: _mode == CameraMode.self && _self.isBusy,
                  canSwitch: _cameras.length > 1,
                  onShutter: _onShutter,
                  onSwitchCamera: _switchCamera,
                  leading: IconButton(
                    tooltip: 'Analisis dengan AI',
                    onPressed: _busy || _self.isBusy
                        ? null
                        : () => unawaited(_openAnalysis()),
                    icon: const Icon(
                      Icons.auto_awesome,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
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
      child: LayoutBuilder(
        builder: (context, box) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) => _onPreviewTap(d, box.biggest),
          onLongPress: _aim.clearSubject,
          child: _previewLayers(),
        ),
      ),
    );
  }

  Widget _previewLayers() {
    return Stack(
      fit: StackFit.expand,
      children: [
        GridOverlay(type: _grid),
        if (_showHorizon) HorizonLevel(readings: _horizon),
        if (_mode.usesPose) PoseOverlay(session: _pose),
        if (_aimOn)
          AimOverlay(
            controller: _aim,
            frontCamera: _frontCamera,
            error: _mode.usesPose ? null : () => _pose.error,
          ),
        if (_mode == CameraMode.self) SelfStatusOverlay(controller: _self),
      ],
    );
  }
}
