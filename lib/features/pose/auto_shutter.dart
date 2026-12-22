/// Memutuskan kapan foto diambil otomatis: skor harus bertahan di atas
/// [threshold] selama [hold], lalu menunggu [cooldown] sebelum jepret lagi.
class AutoShutter {
  AutoShutter({
    this.threshold = 90,
    this.hold = const Duration(milliseconds: 800),
    this.cooldown = const Duration(seconds: 3),
  });

  final double threshold;
  final Duration hold;
  final Duration cooldown;

  DateTime? _goodSince;
  DateTime? _lastFired;
  double _progress = 0;

  /// 0..1, seberapa dekat ke jepret otomatis.
  double get progress => _progress;

  /// Memasukkan skor terbaru. Mengembalikan true bila foto harus diambil.
  bool update(double? score, DateTime now) {
    final lastFired = _lastFired;
    if (lastFired != null && now.difference(lastFired) < cooldown) {
      _reset();
      return false;
    }
    if (score == null || score < threshold) {
      _reset();
      return false;
    }

    final since = _goodSince ??= now;
    final held = now.difference(since);
    _progress = (held.inMicroseconds / hold.inMicroseconds).clamp(0, 1);
    if (held < hold) return false;

    _lastFired = now;
    _reset();
    return true;
  }

  void _reset() {
    _goodSince = null;
    _progress = 0;
  }
}
