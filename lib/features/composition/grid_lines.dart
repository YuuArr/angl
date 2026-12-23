import 'dart:math' as math;

import 'package:angl/features/composition/grid_type.dart';

/// Rasio emas dikurangi satu (1 / phi), sekitar 0,618.
const double _phiMinor = 0.6180339887;

/// Garis lurus dalam koordinat ternormalisasi: (0,0) kiri atas, (1,1) kanan bawah.
class GridLine {
  const GridLine(this.x1, this.y1, this.x2, this.y2);

  final double x1;
  final double y1;
  final double x2;
  final double y2;

  bool get isVertical => x1 == x2;

  @override
  bool operator ==(Object other) =>
      other is GridLine &&
      other.x1 == x1 &&
      other.y1 == y1 &&
      other.x2 == x2 &&
      other.y2 == y2;

  @override
  int get hashCode => Object.hash(x1, y1, x2, y2);

  @override
  String toString() => 'GridLine($x1, $y1 -> $x2, $y2)';
}

/// Garis-garis untuk [type], siap diskalakan ke ukuran layar mana pun.
///
/// [aspectRatio] (lebar / tinggi layar) dipakai segitiga emas supaya
/// garisnya tegak lurus diagonal di layar sungguhan.
List<GridLine> gridLinesFor(GridType type, {double aspectRatio = 3 / 4}) =>
    switch (type) {
      GridType.none => const [],
      GridType.thirds => _crossAt(const [1 / 3, 2 / 3]),
      GridType.goldenRatio => _crossAt(const [1 - _phiMinor, _phiMinor]),
      GridType.diagonal => const [GridLine(0, 0, 1, 1), GridLine(1, 0, 0, 1)],
      GridType.symmetry => _crossAt(const [0.5]),
      GridType.goldenSpiral => _goldenSpiral(),
      GridType.goldenTriangle => _goldenTriangle(aspectRatio),
    };

/// Spiral emas yang direntangkan ke bingkai: seperempat elips di setiap
/// "persegi" golden rectangle, dipotong berurutan dari kiri, atas, kanan,
/// bawah. Dimulai dari kiri bawah dan melilit ke titik emas di kanan bawah.
List<GridLine> _goldenSpiral({int turns = 10, int segments = 8}) {
  var x0 = 0.0, y0 = 0.0, x1 = 1.0, y1 = 1.0;
  final lines = <GridLine>[];

  void arc(double cx, double cy, double ux, double uy, double vx, double vy) {
    for (var i = 0; i < segments; i++) {
      final a = math.pi / 2 * i / segments;
      final b = math.pi / 2 * (i + 1) / segments;
      lines.add(
        GridLine(
          cx + ux * math.cos(a) + vx * math.sin(a),
          cy + uy * math.cos(a) + vy * math.sin(a),
          cx + ux * math.cos(b) + vx * math.sin(b),
          cy + uy * math.cos(b) + vy * math.sin(b),
        ),
      );
    }
  }

  for (var i = 0; i < turns; i++) {
    switch (i % 4) {
      case 0: // Persegi di kiri: dari kiri bawah ke kanan atas persegi.
        final s = (x1 - x0) * _phiMinor;
        arc(x0 + s, y1, -s, 0, 0, -(y1 - y0));
        x0 += s;
      case 1: // Di atas: dari kiri atas ke kanan bawah persegi.
        final s = (y1 - y0) * _phiMinor;
        arc(x0, y0 + s, 0, -s, x1 - x0, 0);
        y0 += s;
      case 2: // Di kanan: dari kanan atas ke kiri bawah persegi.
        final s = (x1 - x0) * _phiMinor;
        arc(x1 - s, y0, s, 0, 0, y1 - y0);
        x1 -= s;
      case 3: // Di bawah: dari kanan bawah ke kiri atas persegi.
        final s = (y1 - y0) * _phiMinor;
        arc(x1, y1 - s, 0, s, -(x1 - x0), 0);
        y1 -= s;
    }
  }
  return lines;
}

/// Diagonal utama ditambah garis dari dua sudut lain yang tegak lurus
/// terhadapnya, dihitung di ruang piksel (lebar = [aspect], tinggi = 1).
List<GridLine> _goldenTriangle(double aspect) {
  final a2 = aspect * aspect;
  final fromTopRight = a2 / (a2 + 1);
  final fromBottomLeft = 1 / (a2 + 1);
  return [
    const GridLine(0, 0, 1, 1),
    GridLine(1, 0, fromTopRight, fromTopRight),
    GridLine(0, 1, fromBottomLeft, fromBottomLeft),
  ];
}

/// Garis vertikal dan horizontal pada setiap posisi di [positions].
List<GridLine> _crossAt(List<double> positions) => [
  for (final p in positions) GridLine(p, 0, p, 1),
  for (final p in positions) GridLine(0, p, 1, p),
];
