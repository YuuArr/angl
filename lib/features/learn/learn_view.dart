import 'package:angl/features/composition/grid_type.dart';
import 'package:angl/features/learn/lessons.dart';
import 'package:material_ui/material_ui.dart';

/// Isi satu materi: alasan, latihan, dan bantuan dari Angl.
class LessonBody extends StatelessWidget {
  const LessonBody({super.key, required this.lesson, this.onTry});

  final Lesson lesson;

  /// Dipanggil dengan garis bantu yang dipakai saat "Coba di kamera".
  final ValueChanged<GridType>? onTry;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final grid = lesson.tryGrid;
    final help = lesson.anglHelp;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(lesson.why),
        const SizedBox(height: 12),
        Text('Latihan', style: text.labelLarge),
        const SizedBox(height: 4),
        for (final (i, step) in lesson.practice.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${i + 1}.  '),
                Expanded(child: Text(step)),
              ],
            ),
          ),
        if (help != null) ...[
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.auto_awesome, size: 18),
              const SizedBox(width: 6),
              Expanded(child: Text(help, style: text.bodySmall)),
            ],
          ),
        ],
        if (grid != null && onTry != null) ...[
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: () => onTry!(grid),
            icon: const Icon(Icons.photo_camera),
            label: const Text('Coba di kamera'),
          ),
        ],
      ],
    );
  }
}

/// Daftar materi belajar, dipakai di aplikasi HP dan versi web.
class LearnView extends StatelessWidget {
  const LearnView({super.key, this.onTry});

  final ValueChanged<GridType>? onTry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(
          'Aturan ini juga dipakai AI saat memberi saran. '
          'Pelajari satu per satu, lalu langsung coba.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        for (final lesson in lessons)
          Card(
            margin: const EdgeInsets.only(top: 12),
            child: ExpansionTile(
              shape: const Border(),
              title: Text(lesson.title),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [LessonBody(lesson: lesson, onTry: onTry)],
            ),
          ),
      ],
    );
  }
}

/// Layar Belajar di aplikasi HP. Menutup layar dengan garis bantu
/// bila pengguna menekan "Coba di kamera".
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Belajar foto')),
      body: LearnView(onTry: (grid) => Navigator.pop(context, grid)),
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
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(lesson.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              LessonBody(lesson: lesson),
            ],
          ),
        ),
      ),
    );
