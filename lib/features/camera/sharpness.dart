import 'dart:typed_data';

/// Ketajaman gambar: ragam (variance) Laplacian dari kanal terang.
///
/// Gambar tajam punya banyak tepi sehingga nilainya besar; gambar buram
/// atau polos nilainya kecil. Hanya bagian tengah (60%) yang diukur,
/// setiap [step] piksel, supaya cepat. Null bila datanya terlalu pendek.
double? sharpnessOf(
  Uint8List luma, {
  required int width,
  required int height,
  required int rowStride,
  int step = 4,
}) {
  if (luma.length < rowStride * (height - 1) + width) return null;
  final x0 = (width * 0.2).round().clamp(1, width - 2);
  final x1 = (width * 0.8).round().clamp(1, width - 2);
  final y0 = (height * 0.2).round().clamp(1, height - 2);
  final y1 = (height * 0.8).round().clamp(1, height - 2);
  var sum = 0.0;
  var sumSq = 0.0;
  var n = 0;
  for (var y = y0; y <= y1; y += step) {
    final row = y * rowStride;
    for (var x = x0; x <= x1; x += step) {
      final i = row + x;
      final lap =
          luma[i - 1] +
          luma[i + 1] +
          luma[i - rowStride] +
          luma[i + rowStride] -
          4 * luma[i];
      sum += lap;
      sumSq += lap * lap;
      n++;
    }
  }
  if (n == 0) return null;
  final mean = sum / n;
  return sumSq / n - mean * mean;
}

enum BlurWarning { none, shaky, blurry }

/// Kalimat peringatan, null bila tidak ada masalah.
String? blurWarningText(BlurWarning w) => switch (w) {
  BlurWarning.none => null,
  BlurWarning.shaky => 'HP goyang. Tahan diam supaya foto tidak buram',
  BlurWarning.blurry => 'Gambar buram. Tahan HP atau tunggu kamera fokus',
};

/// Memantau guncangan (giroskop) dan ketajaman gambar, lalu memutuskan
/// apakah perlu memperingatkan foto buram.
///
/// Ketajaman dibandingkan dengan puncaknya beberapa detik terakhir, bukan
/// angka tetap, karena pemandangan polos memang sedikit detailnya.
class BlurMonitor {
  /// Putaran HP (rad/s) di atas ini dianggap goyang.
  static const double shakeLimit = 0.5;

  /// Gambar buram bila ketajamannya di bawah bagian ini dari puncak.
  static const double blurRatio = 0.4;

  /// Puncak di bawah ini berarti pemandangannya polos: tidak dinilai.
  static const double minPeak = 15;

  static const Duration _peakWindow = Duration(seconds: 2);
  static const Duration _hold = Duration(milliseconds: 300);
  static const Duration _blurHold = Duration(milliseconds: 600);

  BlurWarning warning = BlurWarning.none;

  final List<(DateTime, double)> _recent = [];
  DateTime? _shakySince;
  DateTime? _blurrySince;
  double _shake = 0;

  /// [sharpness] boleh null bila frame ini tidak diukur.
  void feed({
    required double? sharpness,
    required double shake,
    required DateTime now,
  }) {
    // Rata-rata bergerak supaya satu sentakan tidak langsung memicu.
    _shake = _shake * 0.6 + shake * 0.4;
    _shakySince = _shake > shakeLimit ? (_shakySince ?? now) : null;

    if (sharpness != null) {
      _recent
        ..add((now, sharpness))
        ..removeWhere((e) => now.difference(e.$1) > _peakWindow);
      final peak = _recent.fold(0.0, (m, e) => e.$2 > m ? e.$2 : m);
      final blurry = peak >= minPeak && sharpness < peak * blurRatio;
      _blurrySince = blurry ? (_blurrySince ?? now) : null;
    }

    final shaky = _shakySince != null && now.difference(_shakySince!) >= _hold;
    final blurry =
        _blurrySince != null && now.difference(_blurrySince!) >= _blurHold;
    warning = shaky
        ? BlurWarning.shaky
        : blurry
        ? BlurWarning.blurry
        : BlurWarning.none;
  }
}
