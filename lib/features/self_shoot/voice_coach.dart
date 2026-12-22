import 'dart:async';

import 'package:angl/features/self_shoot/speech_throttle.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

const String _language = 'id-ID';

/// Membacakan saran dan hitung mundur dengan suara Bahasa Indonesia.
class VoiceCoach {
  final FlutterTts _tts = FlutterTts();
  final SpeechThrottle _throttle = SpeechThrottle();

  bool enabled = true;

  /// False bila HP tidak punya suara Bahasa Indonesia; suara bawaan dipakai.
  bool hasIndonesian = true;

  Future<void> init() async {
    try {
      final available = await _tts.isLanguageAvailable(_language);
      hasIndonesian = available == true;
      if (hasIndonesian) await _tts.setLanguage(_language);
      await _tts.setSpeechRate(0.5);
    } on PlatformException {
      hasIndonesian = false;
    }
  }

  /// Mengucapkan [text]. Saran biasa dibatasi supaya tidak bertumpuk;
  /// [urgent] memotong ucapan sebelumnya.
  void say(String text, {bool urgent = false}) {
    if (!enabled) return;
    if (!_throttle.shouldSpeak(text, DateTime.now(), urgent: urgent)) return;
    unawaited(_speak(text, interrupt: urgent));
  }

  Future<void> _speak(String text, {required bool interrupt}) async {
    try {
      if (interrupt) await _tts.stop();
      await _tts.speak(text);
    } on PlatformException {
      // Mesin suara tidak tersedia; panduan tetap tampil di layar.
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } on PlatformException {
      // Tidak ada yang perlu dihentikan.
    }
  }
}
