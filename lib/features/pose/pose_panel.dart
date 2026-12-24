import 'package:angl/features/learn/evidence.dart';
import 'package:angl/features/learn/sources_page.dart';
import 'package:angl/features/pose/pose_session.dart';
import 'package:angl/features/pose/pose_templates.dart';
import 'package:material_ui/material_ui.dart';

/// Pilihan contoh pose, jepret otomatis, dan penjelasan pose.
class PosePanel extends StatelessWidget {
  const PosePanel({
    super.key,
    required this.session,
    required this.templates,
    this.showAutoCapture = true,
  });

  final PoseSession session;
  final List<PoseTemplate> templates;

  /// False di Mode Sendiri, karena pose cocok memicu hitung mundur.
  final bool showAutoCapture;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: templates.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final t = templates[i];
                return ChoiceChip(
                  label: Text(t.name),
                  selected: identical(t, session.template),
                  onSelected: (_) => session.selectTemplate(t),
                );
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Tentang pose ini',
                onPressed: () => _showTip(context),
                icon: const Icon(Icons.info_outline, color: Colors.white),
              ),
              IconButton(
                tooltip: 'Balik kiri-kanan',
                onPressed: session.toggleMirror,
                icon: Icon(
                  Icons.flip,
                  color: session.mirrored ? Colors.amber : Colors.white,
                ),
              ),
              if (showAutoCapture) ...[
                const SizedBox(width: 8),
                Text(
                  'Jepret otomatis',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
                ),
                Switch(
                  value: session.autoCapture,
                  onChanged: (_) => session.toggleAutoCapture(),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _showTip(BuildContext context) {
    final t = session.template;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(t.tip),
            if (poseEvidence[t.id] case final evidence?) ...[
              const SizedBox(height: 12),
              EvidenceNote(evidence: evidence),
            ],
            const SizedBox(height: 12),
            Text(
              'Ikuti bayangan putih. Kiri dan kanan pada saran mengikuti '
              'tubuh orang yang difoto.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
