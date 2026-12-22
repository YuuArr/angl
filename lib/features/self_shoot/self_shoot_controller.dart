import 'dart:async';

import 'package:flutter/foundation.dart';

enum SelfShootPhase { idle, waitingForPose, countdown, shooting }

typedef Speak = void Function(String text, {bool urgent});

const Map<int, String> _spokenNumbers = {3: 'Tiga', 2: 'Dua', 1: 'Satu'};

/// Alur memotret diri sendiri: (opsional) tunggu pose cocok,
/// hitung mundur dengan suara, lalu jepret beruntun.
class SelfShootController extends ChangeNotifier {
  SelfShootController({required this.takeBurst, required this.speak});

  /// Mengambil beberapa foto dan menyimpan yang terbaik.
  /// Mengembalikan kalimat hasil untuk diucapkan.
  final Future<String?> Function() takeBurst;
  final Speak speak;

  int _timerSeconds = 3;
  bool _waitForPose = true;

  int get timerSeconds => _timerSeconds;
  set timerSeconds(int value) {
    _timerSeconds = value;
    notifyListeners();
  }

  /// True: hitung mundur baru mulai setelah pose cocok.
  bool get waitForPose => _waitForPose;
  set waitForPose(bool value) {
    _waitForPose = value;
    notifyListeners();
  }

  SelfShootPhase _phase = SelfShootPhase.idle;
  int _secondsLeft = 0;
  Timer? _timer;

  SelfShootPhase get phase => _phase;
  int get secondsLeft => _secondsLeft;
  bool get isBusy => _phase != SelfShootPhase.idle;

  void start() {
    if (isBusy) return;
    if (waitForPose) {
      _setPhase(SelfShootPhase.waitingForPose);
      speak('Bersiap. Ikuti bayangan pose di layar.', urgent: true);
    } else {
      _startCountdown();
    }
  }

  /// Dipanggil saat pose sudah cocok cukup lama.
  void onPoseMatched() {
    if (_phase == SelfShootPhase.waitingForPose) _startCountdown();
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
    _setPhase(SelfShootPhase.idle);
  }

  void _startCountdown() {
    _secondsLeft = timerSeconds;
    _setPhase(SelfShootPhase.countdown);
    _sayNumber();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      _secondsLeft--;
      if (_secondsLeft > 0) {
        _sayNumber();
        notifyListeners();
        return;
      }
      t.cancel();
      _timer = null;
      unawaited(_shoot());
    });
  }

  void _sayNumber() =>
      speak(_spokenNumbers[_secondsLeft] ?? '$_secondsLeft', urgent: true);

  Future<void> _shoot() async {
    _setPhase(SelfShootPhase.shooting);
    final message = await takeBurst();
    if (_phase != SelfShootPhase.shooting) return;
    _setPhase(SelfShootPhase.idle);
    if (message != null) speak(message, urgent: true);
  }

  void _setPhase(SelfShootPhase p) {
    _phase = p;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
