import 'dart:math' as math;

import 'package:angl/features/tutorial/tutorial.dart';
import 'package:angl/ui/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Animasi kecil berulang yang mencontohkan satu langkah tutorial.
class TutorialDemoView extends StatefulWidget {
  const TutorialDemoView({super.key, required this.demo, this.size = 64});

  final TutorialDemo demo;
  final double size;

  @override
  State<TutorialDemoView> createState() => _TutorialDemoViewState();
}

class _TutorialDemoViewState extends State<TutorialDemoView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        color: const Color(0x33000000),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x1FFFFFFF)),
      ),
      child: AnimatedBuilder(
        animation: _anim,
        builder: (context, _) =>
            CustomPaint(painter: DemoPainter(widget.demo, _anim.value)),
      ),
    );
  }
}

/// Menggambar animasi [demo] pada waktu [t] (0..1).
class DemoPainter extends CustomPainter {
  DemoPainter(this.demo, this.t);

  final TutorialDemo demo;
  final double t;

  /// Gerak 0..1 yang berhenti sebentar di akhir setiap putaran.
  double get _move => Curves.easeInOutCubic.transform((t / 0.7).clamp(0, 1));
  bool get _done => t > 0.7;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    Offset at(double x, double y) => Offset(x * s, y * s);
    final white = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final faint = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1;
    final accent = Paint()..color = _done ? AnglColors.mint : AnglColors.orange;
    double lerp(double a, double b) => a + (b - a) * _move;

    switch (demo) {
      case TutorialDemo.none:
        final r = s * (0.12 + 0.06 * math.sin(t * 2 * math.pi));
        canvas.drawCircle(at(0.5, 0.5), r, accent);
      case TutorialDemo.thirds:
        for (final p in [1 / 3, 2 / 3]) {
          canvas
            ..drawLine(at(p, 0.1), at(p, 0.9), faint)
            ..drawLine(at(0.1, p), at(0.9, p), faint);
        }
        canvas
          ..drawCircle(at(2 / 3, 1 / 3), s * 0.11, white)
          ..drawCircle(
            at(lerp(0.32, 2 / 3), lerp(0.75, 1 / 3)),
            s * 0.06,
            accent,
          );
      case TutorialDemo.level:
        final a = lerp(0.3, 0);
        final c = at(0.5, 0.5);
        final d = Offset(math.cos(a), math.sin(a)) * (s * 0.36);
        canvas.drawLine(
          c - d,
          c + d,
          Paint()
            ..color = accent.color
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round,
        );
      case TutorialDemo.horizon:
        _dashed(canvas, at(0.1, 2 / 3), at(0.9, 2 / 3), white);
        final y = lerp(0.35, 2 / 3);
        canvas.drawLine(
          at(0.1, y),
          at(0.9, y),
          Paint()
            ..color = accent.color
            ..strokeWidth = 3,
        );
      case TutorialDemo.face:
        canvas.drawCircle(at(1 / 3, 1 / 3), s * 0.12, white);
        final f = at(lerp(0.68, 1 / 3), lerp(0.62, 1 / 3));
        canvas
          ..drawCircle(f, s * 0.16, Paint()..color = Colors.white12)
          ..drawCircle(f + Offset(-s * 0.05, 0), s * 0.025, accent)
          ..drawCircle(f + Offset(s * 0.05, 0), s * 0.025, accent);
      case TutorialDemo.tap:
        final c = at(0.5, 0.5);
        for (final k in [0.0, 0.5]) {
          final p = (t + k) % 1;
          canvas.drawCircle(
            c,
            s * (0.08 + 0.3 * p),
            Paint()
              ..color = AnglColors.orange.withValues(alpha: 1 - p)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2,
          );
        }
        canvas.drawCircle(c, s * 0.07, Paint()..color = AnglColors.orange);
      case TutorialDemo.lines:
        final v = at(0.62, 0.3);
        final grow = _move;
        canvas
          ..drawLine(
            at(0.05, 0.95),
            Offset.lerp(at(0.05, 0.95), v, grow)!,
            white,
          )
          ..drawLine(
            at(0.55, 0.95),
            Offset.lerp(at(0.55, 0.95), v, grow)!,
            white,
          )
          ..drawCircle(v, s * 0.06, accent);
      case TutorialDemo.frame:
        final inset = lerp(0.04, 0.2);
        final len = s * 0.14;
        for (final (x, y, dx, dy) in [
          (inset, inset, 1, 1),
          (1 - inset, inset, -1, 1),
          (inset, 1 - inset, 1, -1),
          (1 - inset, 1 - inset, -1, -1),
        ]) {
          final p = at(x, y);
          canvas
            ..drawLine(p, p + Offset(len * dx, 0), white)
            ..drawLine(p, p + Offset(0, len * dy), white);
        }
        canvas.drawCircle(at(0.5, 0.5), s * 0.08, accent);
      case TutorialDemo.zoom:
        final half = lerp(0.14, 0.4);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: at(0.5, 0.5),
              width: s * half * 2,
              height: s * half * 2,
            ),
            Radius.circular(s * 0.06),
          ),
          Paint()
            ..color = accent.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
      case TutorialDemo.tilt:
        final lean = lerp(0.14, 0);
        canvas
          ..drawLine(at(0.3 + lean, 0.15), at(0.3, 0.85), white)
          ..drawLine(at(0.7 - lean, 0.15), at(0.7, 0.85), white)
          ..drawLine(
            at(0.3 + lean, 0.15),
            at(0.7 - lean, 0.15),
            Paint()
              ..color = accent.color
              ..strokeWidth = 2.5,
          );
      case TutorialDemo.sun:
        final c = at(0.5, 0.5);
        canvas.drawCircle(c, s * 0.13, Paint()..color = AnglColors.amber);
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4 + t * math.pi / 2;
          final dir = Offset(math.cos(a), math.sin(a));
          canvas.drawLine(
            c + dir * (s * 0.2),
            c + dir * (s * 0.32),
            Paint()
              ..color = AnglColors.amber
              ..strokeWidth = 2.5
              ..strokeCap = StrokeCap.round,
          );
        }
    }
  }

  void _dashed(Canvas canvas, Offset a, Offset b, Paint paint) {
    const parts = 7;
    for (var i = 0; i < parts; i += 2) {
      canvas.drawLine(
        Offset.lerp(a, b, i / parts)!,
        Offset.lerp(a, b, (i + 1) / parts)!,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(DemoPainter old) => old.t != t || old.demo != demo;
}
