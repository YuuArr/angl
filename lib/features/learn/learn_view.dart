import 'dart:async';

import 'package:angl/features/learn/evidence.dart';
import 'package:angl/features/learn/lessons.dart';
import 'package:angl/features/learn/sources_page.dart';
import 'package:angl/features/tutorial/tutorials.dart';
import 'package:angl/ui/app_theme.dart';
import 'package:angl/ui/glass.dart';
import 'package:material_ui/material_ui.dart';

/// Ikon untuk setiap materi.
IconData lessonIcon(Lesson lesson) => switch (lesson.id) {
  'rule-of-thirds' => Icons.grid_on,
  'subject-placement' => Icons.east,
  'horizon' => Icons.horizontal_rule,
  'sky-ground' => Icons.landscape,
  'leading-lines' => Icons.timeline,
  'framing' => Icons.crop_free,
  'depth' => Icons.layers,
  'symmetry' => Icons.vertical_split,
  'clean-background' => Icons.wallpaper,
  'lighting' => Icons.wb_sunny,
  'headroom' => Icons.vertical_align_top,
  'crop-joints' => Icons.content_cut,
  'focus' => Icons.center_focus_strong,
  'negative-space' => Icons.crop_square,
  'visual-balance' => Icons.balance,
  'rule-of-odds' => Icons.filter_3,
  'patterns' => Icons.apps,
  'fill-frame' => Icons.fullscreen,
  'camera-height' => Icons.height,
  'lens-distortion' => Icons.lens_blur,
  'vertical-lines' => Icons.apartment,
  'color-harmony' => Icons.palette,
  'tonal-contrast' => Icons.contrast,
  'subject-separation' => Icons.person_pin,
  'silhouette' => Icons.nights_stay,
  _ => Icons.camera,
};

/// Isi satu materi: alasan, latihan, dan bantuan dari Angl.
class LessonBody extends StatelessWidget {
  const LessonBody({super.key, required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final help = lesson.anglHelp;
    final evidence = lessonEvidence[lesson.id];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'KENAPA',
          style: text.labelSmall?.copyWith(color: AnglColors.orange),
        ),
        const SizedBox(height: 6),
        Text(lesson.why, style: text.bodyLarge?.copyWith(height: 1.5)),
        if (evidence != null) ...[
          const SizedBox(height: 14),
          EvidenceNote(evidence: evidence),
        ],
        const SizedBox(height: 24),
        Text(
          'LATIHAN',
          style: text.labelSmall?.copyWith(color: AnglColors.orange),
        ),
        const SizedBox(height: 10),
        for (final (i, step) in lesson.practice.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    gradient: AnglColors.sunset,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(step, style: text.bodyMedium),
                  ),
                ),
              ],
            ),
          ),
        if (help != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AnglColors.orange.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AnglColors.orange.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.auto_awesome,
                  size: 18,
                  color: AnglColors.orange,
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(help, style: text.bodyMedium)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Daftar materi belajar dengan filter kategori, dipakai di HP dan web.
class LearnView extends StatefulWidget {
  const LearnView({super.key, this.onStartTutorial});

  /// Dipanggil saat "Mulai tutorial di kamera" ditekan. Null di web.
  final ValueChanged<Lesson>? onStartTutorial;

  @override
  State<LearnView> createState() => _LearnViewState();
}

class _LearnViewState extends State<LearnView> {
  LessonCategory? _category;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final shown = [
      for (final l in lessons)
        if (_category == null || l.category == _category) l,
    ];
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SunsetText(
                        'Belajar foto',
                        style: text.headlineMedium,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => unawaited(
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const SourcesPage(),
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.science, size: 18),
                      label: const Text('Sumber & riset'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${lessons.length} aturan fotografi, masing-masing dengan '
                  'tutorial langsung di kamera.',
                  style: text.bodySmall,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _CategoryChip(
                  label: 'Semua',
                  selected: _category == null,
                  onTap: () => setState(() => _category = null),
                ),
                for (final c in LessonCategory.values)
                  _CategoryChip(
                    label: c.label,
                    selected: _category == c,
                    onTap: () => setState(() => _category = c),
                  ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          sliver: SliverList.separated(
            itemCount: shown.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) =>
                _LessonCard(lesson: shown[i], onTap: () => _open(shown[i])),
          ),
        ),
      ],
    );
  }

  Future<void> _open(Lesson lesson) async {
    final start = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => LessonPage(
          lesson: lesson,
          canStartTutorial: widget.onStartTutorial != null,
        ),
      ),
    );
    if (start ?? false) widget.onStartTutorial?.call(lesson);
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => onTap(),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          color: selected ? AnglColors.orange : Colors.white70,
        ),
        side: BorderSide(color: selected ? AnglColors.orange : AnglColors.line),
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({required this.lesson, required this.onTap});

  final Lesson lesson;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final steps = tutorialFor(lesson.id)?.steps.length;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              SunsetBadge(icon: lessonIcon(lesson), size: 48),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lesson.title, style: text.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      lesson.why,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall,
                    ),
                    if (steps != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.play_circle_fill,
                            size: 14,
                            color: AnglColors.orange,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Tutorial $steps langkah',
                            style: text.labelSmall?.copyWith(
                              color: AnglColors.orange,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AnglColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Halaman satu materi. Menutup dengan `true` bila pengguna memilih
/// mulai tutorial di kamera.
class LessonPage extends StatelessWidget {
  const LessonPage({
    super.key,
    required this.lesson,
    required this.canStartTutorial,
  });

  final Lesson lesson;
  final bool canStartTutorial;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final steps = tutorialFor(lesson.id)?.steps.length ?? 0;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 220,
            backgroundColor: AnglColors.ink,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsetsDirectional.only(
                start: 56,
                bottom: 14,
                end: 16,
              ),
              title: Text(lesson.title, style: text.titleLarge),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0.7, -0.6),
                        radius: 1.2,
                        colors: [
                          AnglColors.orange.withValues(alpha: 0.45),
                          AnglColors.rose.withValues(alpha: 0.12),
                          AnglColors.ink,
                        ],
                      ),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0.75, -0.1),
                    child: SunsetBadge(icon: lessonIcon(lesson), size: 84),
                  ),
                  Positioned(
                    left: 20,
                    bottom: 56,
                    child: Text(
                      lesson.category.label.toUpperCase(),
                      style: text.labelSmall?.copyWith(color: Colors.white70),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
            sliver: SliverToBoxAdapter(child: LessonBody(lesson: lesson)),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: canStartTutorial
              ? FilledButton.icon(
                  onPressed: () => Navigator.pop(context, true),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Mulai tutorial di kamera'),
                )
              : Glass(
                  radius: 18,
                  tint: AnglColors.surface,
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.android,
                        color: AnglColors.mint,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Tutorial $steps langkah langsung di kamera ada di '
                          'aplikasi Android Angl.',
                          style: text.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

/// Layar Belajar di aplikasi HP. Menutup dengan materi yang dipilih untuk
/// dijadikan tutorial di kamera.
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: LearnView(
        onStartTutorial: (lesson) => Navigator.pop(context, lesson),
      ),
    );
  }
}

/// Lembar bawah berisi satu materi, dibuka dari saran AI.
Future<void> showLessonSheet(BuildContext context, Lesson lesson) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SunsetBadge(icon: lessonIcon(lesson), size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      lesson.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              LessonBody(lesson: lesson),
            ],
          ),
        ),
      ),
    );
