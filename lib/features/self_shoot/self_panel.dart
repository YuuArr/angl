import 'package:angl/features/self_shoot/self_shoot_controller.dart';
import 'package:material_ui/material_ui.dart';

const List<int> timerChoices = [3, 5, 10];

/// Pengaturan Mode Sendiri: lama hitung mundur, tunggu pose, suara.
class SelfPanel extends StatelessWidget {
  const SelfPanel({
    super.key,
    required this.controller,
    required this.voiceOn,
    required this.onToggleVoice,
  });

  final SelfShootController controller;
  final bool voiceOn;
  final VoidCallback onToggleVoice;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final locked = controller.isBusy;
        return Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            for (final s in timerChoices)
              ChoiceChip(
                label: Text('${s}d'),
                selected: controller.timerSeconds == s,
                onSelected: locked ? null : (_) => controller.timerSeconds = s,
              ),
            FilterChip(
              label: const Text('Tunggu pose'),
              selected: controller.waitForPose,
              onSelected: locked ? null : (v) => controller.waitForPose = v,
            ),
            IconButton(
              tooltip: voiceOn ? 'Matikan suara' : 'Nyalakan suara',
              onPressed: onToggleVoice,
              icon: Icon(
                voiceOn ? Icons.record_voice_over : Icons.voice_over_off,
                color: Colors.white,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Angka hitung mundur besar dan status di tengah layar.
class SelfStatusOverlay extends StatelessWidget {
  const SelfStatusOverlay({super.key, required this.controller});

  final SelfShootController controller;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => switch (controller.phase) {
          SelfShootPhase.idle => const SizedBox.shrink(),
          SelfShootPhase.waitingForPose => const _Status(
            'Menunggu pose cocok…',
          ),
          SelfShootPhase.countdown => Center(
            child: Text(
              '${controller.secondsLeft}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 120,
                fontWeight: FontWeight.w800,
                shadows: [Shadow(blurRadius: 12)],
              ),
            ),
          ),
          SelfShootPhase.shooting => const _Status(
            'Memotret dan memilih foto paling tajam…',
          ),
        },
      ),
    );
  }
}

class _Status extends StatelessWidget {
  const _Status(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: const Alignment(0, 0.75),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(text, style: const TextStyle(color: Colors.white)),
        ),
      ),
    );
  }
}
