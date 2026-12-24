import 'dart:math';
import 'dart:ui';

/// Kotak objek hasil deteksi, dalam koordinat ternormalisasi (0..1) gambar
/// tegak.
class ObjectBox {
  const ObjectBox({required this.rect, this.trackingId, this.label});

  final Rect rect;

  /// Id pelacakan dari ML Kit, sama untuk objek yang sama antar-frame.
  final int? trackingId;

  /// Label kasar dari ML Kit dalam bahasa Inggris, misalnya "Food".
  final String? label;

  double get area => rect.width * rect.height;
}

/// Objek lebih kecil dari ini dianggap gangguan.
const double _minArea = 0.01;

/// Kotak sebesar ini biasanya latar, bukan objek utama.
const double _maxArea = 0.7;

/// Memilih objek utama: yang sedang dilacak bila masih ada, kalau tidak,
/// yang paling besar dan paling dekat ke tengah.
ObjectBox? pickObject(List<ObjectBox> boxes, {int? trackingId}) {
  final candidates = [
    for (final b in boxes)
      if (b.area >= _minArea && b.area <= _maxArea) b,
  ];
  if (candidates.isEmpty) return null;
  if (trackingId != null) {
    for (final b in candidates) {
      if (b.trackingId == trackingId) return b;
    }
  }
  double score(ObjectBox b) {
    final c = b.rect.center;
    final offCentre = sqrt(pow(c.dx - 0.5, 2) + pow(c.dy - 0.5, 2));
    return b.area * (1 - offCentre);
  }

  return candidates.reduce((a, b) => score(b) > score(a) ? b : a);
}

/// Nama kategori ML Kit dalam bahasa Indonesia.
String objectLabelText(String? label) => switch (label) {
  'Food' => 'Makanan',
  'Plant' => 'Tanaman',
  'Home good' => 'Barang',
  'Fashion good' => 'Pakaian',
  'Place' => 'Tempat',
  _ => 'Objek',
};

/// Mengikuti satu objek utama antar-frame: menghaluskan gerakannya dan
/// tetap bertahan beberapa frame saat deteksi sesaat hilang.
class ObjectPicker {
  /// Jumlah frame tanpa deteksi yang masih ditoleransi.
  static const int missTolerance = 3;

  /// Bobot posisi baru saat menghaluskan (0..1).
  static const double _smoothing = 0.5;

  Point<double>? center;
  String? label;
  int? _trackingId;
  int _misses = 0;

  void feed(List<ObjectBox> boxes) {
    final box = pickObject(boxes, trackingId: _trackingId);
    if (box == null) {
      _misses++;
      if (_misses > missTolerance) {
        center = null;
        label = null;
        _trackingId = null;
      }
      return;
    }
    _misses = 0;
    final c = box.rect.center;
    final next = Point(c.dx, c.dy);
    final previous = center;
    final same = box.trackingId != null && box.trackingId == _trackingId;
    center = previous != null && same
        ? Point(
            previous.x + (next.x - previous.x) * _smoothing,
            previous.y + (next.y - previous.y) * _smoothing,
          )
        : next;
    _trackingId = box.trackingId;
    label = objectLabelText(box.label);
  }
}
