import 'package:angl/features/tutorial/tutorial.dart';
import 'package:flutter/foundation.dart';

/// Menjalankan satu tutorial: langkah sekarang, cek otomatis dari keadaan
/// kamera, dan konfirmasi manual.
class TutorialController extends ChangeNotifier {
  TutorialController(
    this.tutorial, {
    DateTime Function()? clock,
    this.onAdvance,
  }) : _clock = clock ?? DateTime.now;

  final Tutorial tutorial;
  final DateTime Function() _clock;

  /// Dipanggil setiap kali satu langkah selesai, misalnya untuk getar.
  final VoidCallback? onAdvance;

  int _index = 0;
  DateTime? _since;

  int get index => _index;
  bool get finished => _index >= tutorial.steps.length;
  TutorialStep get step => tutorial.steps[_index.clamp(0, _lastIndex)];
  int get _lastIndex => tutorial.steps.length - 1;

  /// Kondisi langkah sudah terpenuhi dan sedang ditahan.
  bool get holding => _since != null;

  double get progress => finished ? 1 : _index / tutorial.steps.length;

  /// Memeriksa keadaan kamera terbaru terhadap langkah sekarang.
  void feed(TutorialSignals signals) {
    if (finished) return;
    final check = step.check;
    if (!check.isMetBy(signals)) {
      if (_since != null) {
        _since = null;
        notifyListeners();
      }
      return;
    }
    final now = _clock();
    final since = _since ??= now;
    if (now.difference(since) >= check.hold) {
      _advance();
    } else {
      notifyListeners();
    }
  }

  /// Tombol "Sudah" untuk langkah yang tidak bisa dicek otomatis.
  void confirm() {
    if (!finished && step.isManual) _advance();
  }

  /// Dipanggil setelah foto diambil.
  void photoTaken() {
    if (!finished && step.check == TutorialCheck.photo) _advance();
  }

  /// Lewati langkah sekarang.
  void skip() {
    if (!finished) _advance();
  }

  void _advance() {
    _since = null;
    _index++;
    onAdvance?.call();
    notifyListeners();
  }
}
