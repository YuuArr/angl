import 'dart:io';

import 'package:angl/features/analysis/analysis_result.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Sisi terpanjang foto yang diunggah. Server memperkecil lagi ke 1024.
const int _uploadMaxSide = 1280;
const int _uploadQuality = 85;
const int _cropQuality = 92;

/// Foto tegak yang sudah diperkecil untuk diunggah dan ditampilkan.
class PreparedPhoto {
  const PreparedPhoto(this.jpeg, this.width, this.height);

  final Uint8List jpeg;
  final int width;
  final int height;
}

/// Memperkecil foto dan membuang metadata (termasuk lokasi) di isolate.
Future<PreparedPhoto?> prepareForUpload(String path) => compute(_prepare, path);

/// Memotong foto resolusi penuh sesuai [crop]. Null bila gagal dibaca.
Future<Uint8List?> cropFullResolution(String path, NormalizedCrop crop) =>
    compute(_crop, (path, crop.x, crop.y, crop.w, crop.h));

img.Image? _decodeUpright(String path) {
  final decoded = img.decodeImage(File(path).readAsBytesSync());
  return decoded == null ? null : img.bakeOrientation(decoded);
}

PreparedPhoto? _prepare(String path) {
  final upright = _decodeUpright(path);
  if (upright == null) return null;
  final longest = upright.width > upright.height
      ? upright.width
      : upright.height;
  final small = longest <= _uploadMaxSide
      ? upright
      : upright.width >= upright.height
      ? img.copyResize(upright, width: _uploadMaxSide)
      : img.copyResize(upright, height: _uploadMaxSide);
  small.exif.clear();
  return PreparedPhoto(
    img.encodeJpg(small, quality: _uploadQuality),
    small.width,
    small.height,
  );
}

Uint8List? _crop((String, double, double, double, double) args) {
  final (path, x, y, w, h) = args;
  final upright = _decodeUpright(path);
  if (upright == null) return null;
  final r = NormalizedCrop(x, y, w, h).toPixels(upright.width, upright.height);
  final cropped = img.copyCrop(
    upright,
    x: r.left,
    y: r.top,
    width: r.width,
    height: r.height,
  );
  return img.encodeJpg(cropped, quality: _cropQuality);
}
