import 'package:material_ui/material_ui.dart';

import 'package:angl/features/composition/grid_lines.dart';
import 'package:angl/features/composition/grid_type.dart';

/// Menggambar garis bantu komposisi di atas preview kamera.
class GridOverlay extends StatelessWidget {
  const GridOverlay({super.key, required this.type});

  final GridType type;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) => CustomPaint(
          size: Size.infinite,
          painter: GridPainter(
            gridLinesFor(
              type,
              aspectRatio: box.maxHeight > 0 && box.maxWidth.isFinite
                  ? box.maxWidth / box.maxHeight
                  : 3 / 4,
            ),
          ),
        ),
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  GridPainter(this.lines);

  final List<GridLine> lines;

  static final Paint _shadow = Paint()
    ..color = const Color(0x55000000)
    ..strokeWidth = 2.5;
  static final Paint _line = Paint()
    ..color = const Color(0xCCFFFFFF)
    ..strokeWidth = 1;

  @override
  void paint(Canvas canvas, Size size) {
    for (final l in lines) {
      final a = Offset(l.x1 * size.width, l.y1 * size.height);
      final b = Offset(l.x2 * size.width, l.y2 * size.height);
      canvas
        ..drawLine(a, b, _shadow)
        ..drawLine(a, b, _line);
    }
  }

  @override
  bool shouldRepaint(GridPainter oldDelegate) => oldDelegate.lines != lines;
}
