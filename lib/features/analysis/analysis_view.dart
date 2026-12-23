import 'package:angl/features/analysis/analysis_result.dart';
import 'package:angl/features/learn/learn_view.dart';
import 'package:angl/features/learn/lessons.dart';
import 'package:angl/features/pose/pose_overlay.dart';
import 'package:material_ui/material_ui.dart';

/// Foto dengan kotak potong yang disarankan; bagian luar kotak digelapkan.
class CroppedPhoto extends StatelessWidget {
  const CroppedPhoto({
    super.key,
    required this.image,
    required this.aspectRatio,
    required this.crop,
  });

  final ImageProvider image;
  final double aspectRatio;
  final NormalizedCrop? crop;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image(image: image, fit: BoxFit.fill),
          if (crop != null) CustomPaint(painter: _CropPainter(crop!)),
        ],
      ),
    );
  }
}

class _CropPainter extends CustomPainter {
  _CropPainter(this.crop);

  final NormalizedCrop crop;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Rect.fromLTWH(
      crop.x * size.width,
      crop.y * size.height,
      crop.w * size.width,
      crop.h * size.height,
    );
    final outside = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRect(box);
    canvas
      ..drawPath(outside, Paint()..color = const Color(0x99000000))
      ..drawRect(
        box,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(_CropPainter old) => old.crop != crop;
}

/// Skor, ringkasan, kelebihan, dan saran.
class AnalysisDetails extends StatelessWidget {
  const AnalysisDetails({super.key, required this.analysis});

  final PhotoAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _ScoreRing(score: analysis.score),
            const SizedBox(width: 16),
            Expanded(child: Text(analysis.summary, style: text.titleMedium)),
          ],
        ),
        if (analysis.strengths.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Sudah bagus', style: text.labelLarge),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final s in analysis.strengths)
                Chip(avatar: const Icon(Icons.check, size: 16), label: Text(s)),
            ],
          ),
        ],
        if (analysis.suggestions.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Saran', style: text.labelLarge),
          for (final s in analysis.suggestions)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(radius: 14, child: Text('${s.priority}')),
              title: Text(s.message),
              subtitle: Text(s.rule.label),
              trailing: lessonFor(s.rule) == null
                  ? null
                  : const Icon(Icons.school_outlined),
              onTap: switch (lessonFor(s.rule)) {
                final lesson? => () => showLessonSheet(context, lesson),
                null => null,
              },
            ),
        ],
        if (analysis.crop != null) ...[
          const SizedBox(height: 8),
          Text(
            'Kotak putih di foto adalah potongan yang disarankan.',
            style: text.bodySmall,
          ),
        ],
      ],
    );
  }
}

class _ScoreRing extends StatelessWidget {
  const _ScoreRing({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    final color = scoreColor(score.toDouble());
    return SizedBox(
      width: 72,
      height: 72,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: score / 100,
            strokeWidth: 7,
            color: color,
            backgroundColor: Colors.white12,
          ),
          Center(
            child: Text(
              '$score',
              style: TextStyle(
                color: color,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
