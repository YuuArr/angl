import 'dart:math';

import 'package:angl/features/pose/place_template.dart';
import 'package:angl/features/pose/pose_hint_text.dart';
import 'package:angl/features/pose/pose_session.dart';
import 'package:angl/features/pose/skeleton.dart';
import 'package:material_ui/material_ui.dart';

const Color _good = Color(0xFF4ADE80);
const Color _okay = Color(0xFFFBBF24);
const Color _bad = Color(0xFFF87171);

Color scoreColor(double? score) {
  if (score == null) return Colors.white70;
  if (score >= 90) return _good;
  if (score >= 70) return _okay;
  return _bad;
}

/// Bayangan contoh pose, kerangka orang di kamera, skor, dan saran.
class PoseOverlay extends StatelessWidget {
  const PoseOverlay({super.key, required this.session});

  final PoseSession session;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ListenableBuilder(
        listenable: session,
        builder: (context, _) {
          final size = session.imageSize;
          final match = session.match;
          return Stack(
            fit: StackFit.expand,
            children: [
              if (size != null)
                CustomPaint(
                  painter: _PosePainter(
                    ghost: placeTemplate(
                      session.template.skeleton,
                      session.live,
                      size,
                    ),
                    live: session.live,
                    imageSize: size,
                    color: scoreColor(match?.score),
                  ),
                ),
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: _HintBanner(
                  text:
                      session.error ??
                      (match == null ? 'Mencari orang…' : poseHintText(match)),
                  score: match?.score,
                  progress: session.progress,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HintBanner extends StatelessWidget {
  const _HintBanner({
    required this.text,
    required this.score,
    required this.progress,
  });

  final String text;
  final double? score;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final color = scoreColor(score);
    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (score != null) ...[
                    Text(
                      '${score!.round()}%',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Flexible(
                    child: Text(
                      text,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ],
              ),
              if (progress > 0) ...[
                const SizedBox(height: 6),
                SizedBox(
                  width: 120,
                  child: LinearProgressIndicator(
                    value: progress,
                    color: _good,
                    backgroundColor: Colors.white24,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PosePainter extends CustomPainter {
  _PosePainter({
    required this.ghost,
    required this.live,
    required this.imageSize,
    required this.color,
  });

  final Skeleton ghost;
  final Skeleton? live;
  final Size imageSize;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / imageSize.width;
    final sy = size.height / imageSize.height;
    Offset map(Point<double> p) => Offset(p.x * sx, p.y * sy);

    _drawSkeleton(
      canvas,
      ghost,
      map,
      Paint()
        ..color = const Color(0x88FFFFFF)
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );
    final l = live;
    if (l != null) {
      _drawSkeleton(
        canvas,
        l,
        map,
        Paint()
          ..color = color
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _drawSkeleton(
    Canvas canvas,
    Skeleton s,
    Offset Function(Point<double>) map,
    Paint paint,
  ) {
    for (final (a, b) in skeletonBones) {
      final pa = s[a];
      final pb = s[b];
      if (pa == null || pb == null) continue;
      canvas.drawLine(map(pa), map(pb), paint);
    }
    final nose = s[Joint.nose];
    final shoulder = s.shoulderCenter;
    if (nose != null && shoulder != null) {
      final radius = map(nose).dy - map(shoulder).dy;
      canvas.drawCircle(
        map(nose),
        radius.abs() * 0.45,
        Paint()
          ..color = paint.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = paint.strokeWidth / 2,
      );
    }
  }

  @override
  bool shouldRepaint(_PosePainter old) => true;
}
