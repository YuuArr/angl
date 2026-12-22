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
List<GridLine> gridLinesFor(GridType type) => switch (type) {
  GridType.none => const [],
  GridType.thirds => _crossAt(const [1 / 3, 2 / 3]),
  GridType.goldenRatio => _crossAt(const [1 - _phiMinor, _phiMinor]),
  GridType.diagonal => const [GridLine(0, 0, 1, 1), GridLine(1, 0, 0, 1)],
  GridType.symmetry => _crossAt(const [0.5]),
};

/// Garis vertikal dan horizontal pada setiap posisi di [positions].
List<GridLine> _crossAt(List<double> positions) => [
  for (final p in positions) GridLine(p, 0, p, 1),
  for (final p in positions) GridLine(0, p, 1, p),
];
