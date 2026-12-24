import 'dart:async';
import 'dart:math';

import 'package:angl/features/about/about_sheet.dart';
import 'package:angl/features/aim/aim_controller.dart';
import 'package:angl/features/aim/object_picker.dart';
import 'package:angl/features/aim/object_session.dart';
import 'package:angl/features/aim/aim_overlay.dart';
import 'package:angl/features/analysis/analysis_client.dart';
import 'package:angl/features/analysis/analysis_screen.dart';
import 'package:angl/features/camera/blur_warning_pill.dart';
import 'package:angl/features/camera/camera_controls.dart';
import 'package:angl/features/history/history_location.dart';
import 'package:angl/features/history/history_screen.dart';
import 'package:angl/features/history/history_store.dart';
import 'package:angl/features/learn/learn_view.dart';
import 'package:angl/features/learn/evidence.dart';
import 'package:angl/features/learn/lessons.dart';
import 'package:angl/features/learn/sources_page.dart';
import 'package:angl/features/tutorial/tutorial.dart';
import 'package:angl/features/tutorial/tutorial_card.dart';
import 'package:angl/features/tutorial/tutorial_controller.dart';
import 'package:angl/features/tutorial/tutorial_done_sheet.dart';
import 'package:angl/features/tutorial/tutorials.dart';
import 'package:angl/features/spots/spots_screen.dart';
import 'package:angl/features/camera/camera_mode.dart';
import 'package:angl/features/camera/error_view.dart';
import 'package:angl/features/camera/photo_capture.dart';
import 'package:angl/features/camera/sharpness.dart';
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
import 'package:angl/ui/app_theme.dart';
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
  TutorialController? _tutorial;
  Lesson? _tutorialLesson;
  StreamSubscription<HorizonReading?>? _levelSub;
  bool _level = false;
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

  /// Stream kamera selalu berjalan selama kamera terbuka, untuk peringatan
  /// blur. Deteksi pose hanya bila mode atau titik arah memerlukannya.
  bool get _poseWanted => _mode.usesPose || _aimOn;

  late final ObjectSession _objects = ObjectSession(onResult: _onObjects);
  final ObjectPicker _picker = ObjectPicker();
  final BlurMonitor _blur = BlurMonitor();
  BlurWarning _blurWarning = BlurWarning.none;
  StreamSubscription<GyroscopeEvent>? _shakeSub;

  /// Putaran HP terbesar (rad/s) sejak frame terakhir diukur.
  double _shake = 0;
  int _frame = 0;

  /// Ketajaman diukur setiap sekian frame supaya ringan.
  static const int _sharpnessEvery = 3;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pose
      ..addListener(_coachPose)
      ..addListener(_feedAim);
    _aim.addListener(_feedTutorial);
    _pose.onFrame = _onFrame;
    _shakeSub = gyroscopeEventStream(samplingPeriod: SensorInterval.uiInterval)
        .listen(_onShake, onError: (Object _) {});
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
    _pose
      ..onFrame = null
      ..dispose();
    _objects.close();
    unawaited(_shakeSub?.cancel());
    unawaited(_gyroSub?.cancel());
    unawaited(_accelSub?.cancel());
    _aim
      ..removeListener(_feedTutorial)
      ..dispose();
    unawaited(_levelSub?.cancel());
    _tutorial?.dispose();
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
      _pose.poseEnabled = _poseWanted;
      await _pose.start(controller);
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
  /// Stream kamera tetap berjalan untuk peringatan blur.
  Future<void> _syncDetection() async {
    _pose.poseEnabled = _poseWanted;
    final controller = _controller;
    if (controller == null) return;
    await _pose.start(controller);
  }

  void _onShake(GyroscopeEvent e) {
    final speed = sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
    if (speed > _shake) _shake = speed;
  }

  void _onFrame(CameraImage image, CameraDescription camera) {
    unawaited(_objects.process(image, camera));
    if (_frame++ % _sharpnessEvery != 0) return;
    _blur.feed(
      sharpness: _frameSharpness(image),
      shake: _shake,
      now: DateTime.now(),
    );
    _shake = 0;
    final warning = _blur.warning;
    if (warning != _blurWarning && mounted) {
      setState(() => _blurWarning = warning);
    }
  }

  /// Ketajaman dari kanal terang frame NV21 (plane pertama, baris Y).
  static double? _frameSharpness(CameraImage image) {
    if (image.planes.isEmpty || image.format.group != ImageFormatGroup.nv21) {
      return null;
    }
    final plane = image.planes.first;
    return sharpnessOf(
      plane.bytes,
      width: image.width,
      height: image.height,
      rowStride: plane.bytesPerRow,
      step: 6,
    );
  }

  void _onObjects(List<ObjectBox> boxes) {
    _picker.feed(boxes);
    _aim.updateDetected(_picker.center, label: _picker.label);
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
    _objects.enabled = scene;
    if (!scene) {
      _picker.feed(const []);
      _aim.updateDetected(null);
    }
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

  /// Membuka materi belajar; "Mulai tutorial" menjalankan tutorialnya di
  /// kamera.
  Future<void> _openLearn() async {
    final lesson = await Navigator.push<Lesson>(
      context,
      MaterialPageRoute(builder: (_) => const LearnScreen()),
    );
    if (lesson == null || !mounted) return;
    await _startTutorial(lesson);
  }

  Future<void> _startTutorial(Lesson lesson) async {
    final tutorial = tutorialFor(lesson.id);
    if (tutorial == null) return;
    _endTutorial();
    final controller = TutorialController(
      tutorial,
      onAdvance: () => unawaited(HapticFeedback.mediumImpact()),
    )..addListener(_onTutorialChanged);
    setState(() {
      _tutorial = controller;
      _tutorialLesson = lesson;
      _grid = tutorial.grid ?? lesson.tryGrid ?? _grid;
      _showHorizon = true;
      _aimOn = true;
    });
    _aim.clearSubject();
    _levelSub = _horizon.listen((r) {
      _level = r?.isLevel ?? false;
      _feedTutorial();
    });
    if (_mode != CameraMode.composition) {
      await _setMode(CameraMode.composition);
    } else {
      _syncAim();
      await _syncDetection();
    }
  }

  void _feedTutorial() {
    final view = _aim.view;
    _tutorial?.feed(
      TutorialSignals(
        level: _level,
        faceVisible: _pose.eyes != null,
        aim: view?.subject,
        aimAligned: view?.guide.aligned ?? false,
      ),
    );
  }

  void _onTutorialChanged() {
    final tutorial = _tutorial;
    if (tutorial == null || !tutorial.finished) return;
    final lesson = _tutorialLesson;
    _endTutorial();
    if (lesson != null) unawaited(_showTutorialDone(lesson));
  }

  void _endTutorial() {
    unawaited(_levelSub?.cancel());
    _levelSub = null;
    final tutorial = _tutorial;
    if (tutorial == null) return;
    tutorial.removeListener(_onTutorialChanged);
    // Dibuang setelah frame ini, karena kartu mungkin masih mendengarkan.
    WidgetsBinding.instance.addPostFrameCallback((_) => tutorial.dispose());
    if (mounted) {
      setState(() {
        _tutorial = null;
        _tutorialLesson = null;
      });
    }
  }

  Future<void> _showTutorialDone(Lesson lesson) async {
    final next = await showModalBottomSheet<TutorialDoneAction>(
      context: context,
      builder: (context) => TutorialDoneSheet(lesson: lesson),
    );
    if (!mounted) return;
    switch (next) {
      case TutorialDoneAction.analyze:
        await _openAnalysis();
      case TutorialDoneAction.learn:
        await _openLearn();
      case null:
        break;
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
      if (resumePose && _controller == controller) {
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
      final message = await captureBest(controller, count: count);
      _tutorial?.photoTaken();
      return message;
    } on CameraException catch (e) {
      return 'Gagal memotret (${e.code}).';
    } on GalException catch (e) {
      return 'Foto gagal disimpan: ${e.type.message}';
    } finally {
      if (mounted) setState(() => _busy = false);
      if (resumePose && _controller == controller) {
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
              if (gridEvidence[_grid] case final evidence?) ...[
                const SizedBox(height: 12),
                EvidenceNote(evidence: evidence),
              ],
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
    final tutorial = _tutorial;
    return Scaffold(
      backgroundColor: AnglColors.ink,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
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
                onOpenAbout: () => unawaited(
                  showModalBottomSheet<void>(
                    context: context,
                    showDragHandle: true,
                    isScrollControlled: true,
                    builder: (_) =>
                        const SingleChildScrollView(child: AboutSheet()),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: _buildPreview(),
                  ),
                ),
              ),
            ),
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
              padding: const EdgeInsets.only(top: 10),
              child: ModeSelector(
                mode: _mode,
                onChanged: (m) => unawaited(_setMode(m)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 10, 0, 18),
              child: ListenableBuilder(
                listenable: Listenable.merge([_self, ?tutorial]),
                builder: (context, _) => BottomControls(
                  busy: _busy || _controller == null,
                  armed: _mode == CameraMode.self && _self.isBusy,
                  highlight:
                      tutorial != null &&
                      !tutorial.finished &&
                      tutorial.step.check == TutorialCheck.photo,
                  canSwitch: _cameras.length > 1,
                  onShutter: _onShutter,
                  onSwitchCamera: _switchCamera,
                  onAnalyze: _self.isBusy
                      ? null
                      : () => unawaited(_openAnalysis()),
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
        Positioned(
          left: 12,
          right: 12,
          bottom: 64,
          child: IgnorePointer(
            child: Center(child: BlurWarningPill(warning: _blurWarning)),
          ),
        ),
        if (_tutorial case final tutorial?)
          Positioned(
            top: 10,
            left: 10,
            right: 10,
            // Menyerap ketukan di kartu supaya tidak menandai objek.
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child: TutorialCard(
                controller: tutorial,
                title: _tutorialLesson?.title ?? '',
                onClose: _endTutorial,
              ),
            ),
          ),
      ],
    );
  }
}
