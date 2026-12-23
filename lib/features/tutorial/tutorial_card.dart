import 'package:angl/features/tutorial/tutorial.dart';
import 'package:angl/features/tutorial/tutorial_controller.dart';
import 'package:angl/features/tutorial/tutorial_demo.dart';
import 'package:angl/ui/app_theme.dart';
import 'package:angl/ui/glass.dart';
import 'package:material_ui/material_ui.dart';

/// Kartu langkah tutorial yang melayang di atas preview kamera.
class TutorialCard extends StatelessWidget {
  const TutorialCard({
    super.key,
    required this.controller,
    required this.title,
    required this.onClose,
  });

  final TutorialController controller;
  final String title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.finished) return const SizedBox.shrink();
        final step = controller.step;
        final total = controller.tutorial.steps.length;
        final text = Theme.of(context).textTheme;
        return Glass(
          radius: 24,
          tint: const Color(0x99000000),
          padding: const EdgeInsets.fromLTRB(14, 10, 6, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'TUTORIAL · ${title.toUpperCase()}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelSmall?.copyWith(
                        color: AnglColors.orange,
                      ),
                    ),
                  ),
                  Text(
                    '${controller.index + 1}/$total',
                    style: text.labelMedium?.copyWith(color: Colors.white70),
                  ),
                  IconButton(
                    tooltip: 'Tutup tutorial',
                    visualDensity: VisualDensity.compact,
                    onPressed: onClose,
                    icon: const Icon(Icons.close, color: Colors.white70),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _StepBar(
                  total: total,
                  index: controller.index,
                  holding: controller.holding,
                ),
              ),
              const SizedBox(height: 12),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0.08, 0),
                      end: Offset.zero,
                    ).animate(a),
                    child: child,
                  ),
                ),
                child: Row(
                  key: ValueKey(controller.index),
                  children: [
                    TutorialDemoView(demo: step.demo),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        step.text,
                        style: text.titleMedium?.copyWith(height: 1.3),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              _Footer(controller: controller, step: step),
            ],
          ),
        );
      },
    );
  }
}

class _StepBar extends StatelessWidget {
  const _StepBar({
    required this.total,
    required this.index,
    required this.holding,
  });

  final int total;
  final int index;
  final bool holding;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < total; i++)
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 4,
              margin: EdgeInsets.only(right: i == total - 1 ? 0 : 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                color: i < index
                    ? AnglColors.orange
                    : i == index
                    ? (holding ? AnglColors.mint : const Color(0x80F97316))
                    : Colors.white12,
              ),
            ),
          ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.controller, required this.step});

  final TutorialController controller;
  final TutorialStep step;

  @override
  Widget build(BuildContext context) {
    final small = Theme.of(context).textTheme.bodySmall;
    final skip = TextButton(
      onPressed: controller.skip,
      style: TextButton.styleFrom(foregroundColor: Colors.white60),
      child: const Text('Lewati'),
    );
    if (step.isManual) {
      return Row(
        children: [
          FilledButton.icon(
            onPressed: controller.confirm,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              visualDensity: VisualDensity.compact,
            ),
            icon: const Icon(Icons.check, size: 18),
            label: const Text('Sudah'),
          ),
          const Spacer(),
          skip,
        ],
      );
    }
    if (step.check == TutorialCheck.photo) {
      return Row(
        children: [
          const Icon(Icons.south, color: AnglColors.orange, size: 18),
          const SizedBox(width: 6),
          Text(
            'Tombol jepret ada di bawah',
            style: small?.copyWith(color: Colors.white70),
          ),
        ],
      );
    }
    final holding = controller.holding;
    return Row(
      children: [
        _Pulse(color: holding ? AnglColors.mint : AnglColors.orange),
        const SizedBox(width: 8),
        Text(
          holding ? 'Tahan sebentar…' : 'Dicek otomatis oleh Angl',
          style: small?.copyWith(
            color: holding ? AnglColors.mint : Colors.white70,
          ),
        ),
        const Spacer(),
        skip,
      ],
    );
  }
}

class _Pulse extends StatefulWidget {
  const _Pulse({required this.color});

  final Color color;

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.35, end: 1.0).animate(_anim),
      child: Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
      ),
    );
  }
}
