import 'package:angl/features/composition/grid_lines.dart';
import 'package:angl/features/composition/grid_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('gridLinesFor', () {
    test('returns no lines when the grid is off', () {
      expect(gridLinesFor(GridType.none), isEmpty);
    });

    test(
      'rule of thirds has two vertical and two horizontal lines at 1/3 and 2/3',
      () {
        final lines = gridLinesFor(GridType.thirds);

        expect(lines, hasLength(4));
        expect(lines, contains(const GridLine(1 / 3, 0, 1 / 3, 1)));
        expect(lines, contains(const GridLine(2 / 3, 0, 2 / 3, 1)));
        expect(lines, contains(const GridLine(0, 1 / 3, 1, 1 / 3)));
        expect(lines, contains(const GridLine(0, 2 / 3, 1, 2 / 3)));
      },
    );

    test('golden ratio (phi grid) places lines at about 0.382 and 0.618', () {
      final lines = gridLinesFor(GridType.goldenRatio);
      final verticalXs =
          lines.where((l) => l.isVertical).map((l) => l.x1).toList()..sort();

      expect(lines, hasLength(4));
      expect(verticalXs[0], closeTo(0.382, 0.001));
      expect(verticalXs[1], closeTo(0.618, 0.001));
    });

    test('diagonal grid joins opposite corners', () {
      final lines = gridLinesFor(GridType.diagonal);

      expect(lines, hasLength(2));
      expect(lines, contains(const GridLine(0, 0, 1, 1)));
      expect(lines, contains(const GridLine(1, 0, 0, 1)));
    });

    test('symmetry grid has one centre line in each direction', () {
      final lines = gridLinesFor(GridType.symmetry);

      expect(lines, hasLength(2));
      expect(lines, contains(const GridLine(0.5, 0, 0.5, 1)));
      expect(lines, contains(const GridLine(0, 0.5, 1, 0.5)));
    });

    test('every line stays inside the normalised 0..1 frame', () {
      for (final type in GridType.values) {
        for (final line in gridLinesFor(type)) {
          for (final v in [line.x1, line.y1, line.x2, line.y2]) {
            expect(v, inInclusiveRange(0, 1), reason: '$type produced $line');
          }
        }
      }
    });
  });

  group('GridType.next', () {
    test('cycles through every grid and wraps back to none', () {
      var type = GridType.none;
      final seen = <GridType>[];
      for (var i = 0; i < GridType.values.length; i++) {
        type = type.next;
        seen.add(type);
      }

      expect(seen.toSet(), GridType.values.toSet());
      expect(type, GridType.none);
    });
  });
}
