import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:angl/features/horizon/horizon_math.dart';

const Color levelColor = Color(0xFF4ADE80);
const Color tiltedColor = Color(0xFFFBBF24);

/// Garis penanda horizon di tengah layar.
///
/// Garis tetap sejajar dengan horizon sungguhan saat HP dimiringkan,
/// dan berubah hijau ketika HP sudah lurus.
class HorizonLevel extends StatelessWidget {
  const HorizonLevel({super.key, required this.readings});

  final Stream<HorizonReading?> readings;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: StreamBuilder<HorizonReading?>(
        stream: readings,
        builder: (context, snapshot) {
          final reading = snapshot.data;
          if (reading == null) return const SizedBox.shrink();
          return Center(child: _Level(reading: reading));
        },
      ),
    );
  }
}

class _Level extends StatelessWidget {
  const _Level({required this.reading});

  final HorizonReading reading;

  @override
  Widget build(BuildContext context) {
    final color = reading.isLevel ? levelColor : tiltedColor;
    final label = reading.isLevel
        ? 'Lurus'
        : '${reading.tiltDegrees.abs().toStringAsFixed(1).replaceAll('.', ',')}°';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.rotate(
          angle: -reading.rollDegrees * math.pi / 180,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _segment(color, 70),
              const SizedBox(width: 24),
              _segment(color, 70),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w600,
            shadows: const [Shadow(blurRadius: 4)],
          ),
        ),
      ],
    );
  }

  Widget _segment(Color color, double width) => Container(
    width: width,
    height: 2,
    decoration: BoxDecoration(
      color: color,
      boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 2)],
    ),
  );
}
