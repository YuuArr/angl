import 'dart:async';
import 'dart:math';

import 'package:angl/features/aim/aim_guide.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

const Color _aligned = Color(0xFF4ADE80);
const Color _eyeColor = Color(0xFFF97316);

/// Titik target rule of thirds untuk mata, posisi mata sekarang, dan
/// arahan untuk menggeser HP. HP bergetar sekali saat mata sudah pas.
class AimOverlay extends StatefulWidget {
  const AimOverlay({
    super.key,
    required this.listenable,
    required this.eye,
    required this.frontCamera,
    this.error,
  });

  /// Diberi tahu setiap kali posisi mata berubah.
  final Listenable listenable;

  /// Posisi mata ternormalisasi (0..1), null bila wajah tidak terlihat.
  final Point<double>? Function() eye;
  final bool frontCamera;

  /// Pesan error deteksi, ditampilkan bila tidak ada banner lain.
  final String? Function()? error;

  @override
  State<AimOverlay> createState() => _AimOverlayState();
}

class _AimOverlayState extends State<AimOverlay> {
  Point<double>? _target;
  bool _wasAligned = false;

  AimGuide? _guide() {
    final eye = widget.eye();
    if (eye == null) return null;
    final target = aimTargetFor(eye, previous: _target);
    _target = target;
    final guide = aimGuide(eye, target);
    if (guide.aligned && !_wasAligned) {
      unawaited(HapticFeedback.selectionClick());
    }
    _wasAligned = guide.aligned;
    return guide;
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ListenableBuilder(
        listenable: widget.listenable,
        builder: (context, _) {
          final guide = _guide();
          return Stack(
            fit: StackFit.expand,
            children: [
              if (guide != null) CustomPaint(painter: _AimPainter(guide)),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Center(
                  child: _HintPill(
                    text: guide == null
                        ? widget.error?.call() ??
                              'Arahkan kamera ke wajah untuk titik arah'
                        : aimHintText(
                            guide.hint,
                            frontCamera: widget.frontCamera,
                          ),
                    aligned: guide?.aligned ?? false,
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
    return DecoratedBox(
      decoration: BoxDecoration(
        color: aligned ? const Color(0xCC166534) : Colors.black54,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              aligned ? Icons.check_circle : Icons.my_location,
              color: aligned ? _aligned : Colors.white,
              size: 18,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                text,
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AimPainter extends CustomPainter {
  _AimPainter(this.guide);

  final AimGuide guide;

  @override
  void paint(Canvas canvas, Size size) {
    Offset map(Point<double> p) => Offset(p.x * size.width, p.y * size.height);
    final target = map(guide.target);
    final eye = map(guide.eye);
    final color = guide.aligned ? _aligned : Colors.white;

    if (!guide.aligned) {
      canvas.drawLine(
        eye,
        target,
        Paint()
          ..color = Colors.white70
          ..strokeWidth = 2,
      );
    }
    canvas
      ..drawCircle(
        target,
        22,
        Paint()
          ..color = const Color(0x55000000)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5,
      )
      ..drawCircle(
        target,
        22,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      )
      ..drawCircle(target, 4, Paint()..color = color)
      ..drawCircle(eye, 8, Paint()..color = _eyeColor)
      ..drawCircle(
        eye,
        8,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(_AimPainter old) =>
      old.guide.eye != guide.eye ||
      old.guide.target != guide.target ||
      old.guide.hint != guide.hint;
}
