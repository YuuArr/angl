import 'package:angl/features/learn/learn_view.dart';
import 'package:angl/features/learn/lessons.dart';
import 'package:angl/ui/app_theme.dart';
import 'package:angl/ui/glass.dart';
import 'package:material_ui/material_ui.dart';

/// Pilihan setelah tutorial selesai.
enum TutorialDoneAction { analyze, learn }

/// Lembar perayaan setelah semua langkah tutorial selesai.
class TutorialDoneSheet extends StatelessWidget {
  const TutorialDoneSheet({super.key, required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SunsetBadge(icon: lessonIcon(lesson), size: 72),
            const SizedBox(height: 18),
            SunsetText('Tutorial selesai!', style: text.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Kamu sudah mempraktikkan "${lesson.title}". Fotonya tersimpan '
              'di galeri. Mau tahu nilainya?',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: AnglColors.muted),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () =>
                    Navigator.pop(context, TutorialDoneAction.analyze),
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Nilai dengan AI'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () =>
                    Navigator.pop(context, TutorialDoneAction.learn),
                icon: const Icon(Icons.school),
                label: const Text('Belajar materi lain'),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(foregroundColor: AnglColors.muted),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
    );
  }
}
