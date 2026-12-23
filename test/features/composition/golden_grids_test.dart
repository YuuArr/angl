import 'package:angl/features/composition/grid_lines.dart';
import 'package:angl/features/composition/grid_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('golden spiral is one continuous curve inside the frame', () {
    final lines = gridLinesFor(GridType.goldenSpiral);

    expect(lines.length, greaterThan(20));
    for (final l in lines) {
      for (final v in [l.x1, l.y1, l.x2, l.y2]) {
        expect(v, inInclusiveRange(-1e-9, 1 + 1e-9));
      }
    }
    for (var i = 1; i < lines.length; i++) {
      expect(lines[i].x1, closeTo(lines[i - 1].x2, 1e-9));
      expect(lines[i].y1, closeTo(lines[i - 1].y2, 1e-9));
    }
    expect((lines.first.x1, lines.first.y1), (0.0, 1.0));
  });

  test('golden spiral winds in toward the golden point', () {
    final end = gridLinesFor(GridType.goldenSpiral).last;

    expect(end.x2, closeTo(0.72, 0.05));
    expect(end.y2, closeTo(0.72, 0.05));
  });

  test(
    'golden triangle lines meet the diagonal at a right angle on screen',
    () {
      const aspect = 3 / 4;
      final lines = gridLinesFor(GridType.goldenTriangle, aspectRatio: aspect);

      expect(lines.first, const GridLine(0, 0, 1, 1));
      for (final l in lines.skip(1)) {
        // Pixel space: width = aspect, height = 1.
        final dx = (l.x2 - l.x1) * aspect;
        final dy = l.y2 - l.y1;
        final dot = dx * aspect + dy * 1;
        expect(dot.abs(), lessThan(1e-9));
        expect(l.x2, closeTo(l.y2, 1e-9), reason: 'ends on the diagonal');
      }
      expect(lines.length, 3);
    },
  );

  test('every grid except none has lines', () {
    for (final t in GridType.values.where((t) => t != GridType.none)) {
      expect(gridLinesFor(t), isNotEmpty, reason: t.name);
    }
  });
}
