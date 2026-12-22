import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Lebar gambar kecil yang dipakai untuk menilai ketajaman.
const int _analysisWidth = 320;

/// Variansi Laplacian dari gambar abu-abu [gray] (lebar [w], tinggi [h]).
/// Makin besar, makin banyak tepi tajam, berarti foto tidak blur.
double laplacianVariance(Uint8List gray, int w, int h) {
  if (w < 3 || h < 3) return 0;
  var sum = 0.0;
  var sumSq = 0.0;
  var n = 0;
  for (var y = 1; y < h - 1; y++) {
    for (var x = 1; x < w - 1; x++) {
      final i = y * w + x;
      final v =
          4 * gray[i] - gray[i - 1] - gray[i + 1] - gray[i - w] - gray[i + w];
      sum += v;
      sumSq += v * v;
      n++;
    }
  }
  final mean = sum / n;
  return sumSq / n - mean * mean;
}

/// Indeks skor terbesar, mengabaikan null (foto gagal dibaca).
int? indexOfSharpest(List<double?> scores) {
  int? best;
  for (var i = 0; i < scores.length; i++) {
    final s = scores[i];
    if (s == null) continue;
    if (best == null || s > scores[best]!) best = i;
  }
  return best;
}

/// Memilih foto paling tajam dari [paths]. Berjalan di isolate terpisah
/// supaya kamera tidak tersendat. Null bila tidak ada yang bisa dibaca.
Future<int?> pickSharpest(List<String> paths) async {
  final scores = await compute(_scoreFiles, paths);
  return indexOfSharpest(scores);
}

List<double?> _scoreFiles(List<String> paths) => [
  for (final p in paths) _scoreFile(p),
];

double? _scoreFile(String path) {
  final decoded = img.decodeImage(File(path).readAsBytesSync());
  if (decoded == null) return null;
  final small = img.copyResize(decoded, width: _analysisWidth);
  final gray = Uint8List(small.width * small.height);
  var i = 0;
  for (final px in small) {
    gray[i++] = img.getLuminance(px).toInt();
  }
  return laplacianVariance(gray, small.width, small.height);
}
