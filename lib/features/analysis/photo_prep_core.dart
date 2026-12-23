import 'dart:typed_data';

import 'package:angl/features/analysis/analysis_result.dart';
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

img.Image? _decodeUpright(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  return decoded == null ? null : img.bakeOrientation(decoded);
}

/// Memutar foto tegak, memperkecil, dan membuang metadata (termasuk lokasi).
/// Null bila [bytes] bukan gambar. Berjalan sinkron; panggil lewat isolate
/// untuk foto besar di HP.
PreparedPhoto? prepareBytes(Uint8List bytes) {
  final upright = _decodeUpright(bytes);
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

/// Memotong foto sesuai [crop] dalam resolusi aslinya. Null bila gagal.
Uint8List? cropBytes(Uint8List bytes, NormalizedCrop crop) {
  final upright = _decodeUpright(bytes);
  if (upright == null) return null;
  final r = crop.toPixels(upright.width, upright.height);
  final cropped = img.copyCrop(
    upright,
    x: r.left,
    y: r.top,
    width: r.width,
    height: r.height,
  );
  return img.encodeJpg(cropped, quality: _cropQuality);
}
