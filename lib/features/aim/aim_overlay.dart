import 'package:angl/features/aim/aim_controller.dart';
import 'package:angl/ui/app_theme.dart';
import 'package:angl/ui/glass.dart';
import 'package:material_ui/material_ui.dart';

const Color _aligned = Color(0xFF4ADE80);
const Color _pointColor = Color(0xFFF97316);

/// Menggambar titik arah dari [controller]: target, posisi wajah, objek,
/// atau horizon sekarang, dan kalimat arahannya.
class AimOverlay extends StatelessWidget {
  const AimOverlay({
    super.key,
    required this.controller,
    required this.frontCamera,
    this.error,
  });

  final AimController controller;
  final bool frontCamera;

  /// Pesan error deteksi, ditampilkan bila belum ada acuan.
  final String? Function()? error;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final view = controller.view;
          return Stack(
            fit: StackFit.expand,
            children: [
              if (view != null) CustomPaint(painter: _AimPainter(view)),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Center(
                  child: _HintPill(
                    text: view == null
                        ? error?.call() ?? controller.idleText
                        : aimViewText(view, frontCamera: frontCamera),
                    aligned: view?.guide.aligned ?? false,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HintPill extends StatelessWidget {
  const _HintPill({required this.text, required this.aligned});

  final String text;
  final bool aligned;

  @override
  Widget build(BuildContext context) {
    return Glass(
      radius: 18,
      tint: aligned ? const Color(0xB3166534) : const Color(0x80000000),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            aligned ? Icons.check_circle : Icons.my_location,
            color: aligned ? _aligned : AnglColors.orange,
            size: 18,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AimPainter extends CustomPainter {
  _AimPainter(this.view);

  final AimView view;

  static final Paint _shadow = Paint()
    ..color = const Color(0x55000000)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 5;

  @override
  void paint(Canvas canvas, Size size) {
    final guide = view.guide;
    Offset map(double x, double y) => Offset(x * size.width, y * size.height);
    final target = map(guide.target.x, guide.target.y);
    final point = map(guide.eye.x, guide.eye.y);
    final color = guide.aligned ? _aligned : Colors.white;

    if (view.subject == AimSubject.horizon) {
      _paintHorizon(canvas, size, point.dy, target.dy, color);
      return;
    }
    if (!guide.aligned) {
      canvas.drawLine(
        point,
        target,
        Paint()
          ..color = Colors.white70
          ..strokeWidth = 2,
      );
    }
    canvas
      ..drawCircle(target, 22, _shadow)
      ..drawCircle(
        target,
        22,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      )
      ..drawCircle(target, 4, Paint()..color = color)
      ..drawCircle(point, 8, Paint()..color = _pointColor)
      ..drawCircle(
        point,
        8,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
  }

  /// Garis target putus-putus di sepertiga layar dan garis oranye di
  /// perkiraan horizon.
  void _paintHorizon(
    Canvas canvas,
    Size size,
    double horizonY,
    double targetY,
    Color color,
  ) {
    final dash = Paint()
      ..color = color
      ..strokeWidth = 3;
    for (var x = 0.0; x < size.width; x += 24) {
      canvas.drawLine(
        Offset(x, targetY),
        Offset((x + 14).clamp(0, size.width), targetY),
        dash,
      );
    }
    if (view.guide.aligned) return;
    final line = Paint()
      ..color = _pointColor
      ..strokeWidth = 3;
    canvas.drawLine(Offset(0, horizonY), Offset(size.width, horizonY), line);
    final arrowX = size.width / 2;
    final up = targetY < horizonY;
    canvas.drawLine(
      Offset(arrowX, horizonY),
      Offset(arrowX, targetY + (up ? 10 : -10)),
      Paint()
        ..color = Colors.white70
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_AimPainter old) =>
      old.view.subject != view.subject ||
      old.view.guide.eye != view.guide.eye ||
      old.view.guide.target != view.guide.target ||
      old.view.guide.hint != view.guide.hint;
}
