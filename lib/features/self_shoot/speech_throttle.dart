/// Mengatur kapan saran boleh dibacakan supaya suara tidak bertumpuk
/// dan saran yang sama tidak diulang terus-menerus.
class SpeechThrottle {
  SpeechThrottle({
    this.minGap = const Duration(milliseconds: 2500),
    this.repeatAfter = const Duration(seconds: 5),
  });

  /// Jarak minimal antara dua ucapan.
  final Duration minGap;

  /// Saran yang sama baru diulang setelah jeda ini.
  final Duration repeatAfter;

  String? _lastText;
  DateTime? _lastTime;

  /// True bila [text] boleh diucapkan sekarang. [urgent] (hitung mundur)
  /// selalu lolos.
  bool shouldSpeak(String text, DateTime now, {bool urgent = false}) {
    final last = _lastTime;
    if (!urgent && last != null) {
      final since = now.difference(last);
      if (since < minGap) return false;
      if (text == _lastText && since < repeatAfter) return false;
    }
    _lastText = text;
    _lastTime = now;
    return true;
  }
}
