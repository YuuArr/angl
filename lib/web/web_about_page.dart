import 'package:angl/features/about/credits.dart';
import 'package:angl/ui/app_theme.dart';
import 'package:angl/ui/glass.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

final Uri _repo = Uri.https('github.com', '/YuuArr/angl');
final Uri _apk = Uri.https('github.com', '/YuuArr/angl/releases/latest');

const List<(IconData, String, String)> _features = [
  (Icons.grid_on, 'Garis bantu', 'Rule of thirds, golden ratio, spiral emas'),
  (Icons.my_location, 'Titik arah', 'Wajah, objek, atau horizon ke titik emas'),
  (
    Icons.accessibility_new,
    'Panduan pose',
    'Deteksi tubuh di HP, tanpa internet',
  ),
  (Icons.record_voice_over, 'Mode Sendiri', 'Panduan suara untuk foto sendiri'),
  (Icons.school, 'Tutorial di kamera', '25 aturan dengan cek otomatis'),
  (Icons.auto_awesome, 'Analisis AI', 'Skor, saran, dan potongan terbaik'),
];

class WebAboutPage extends StatelessWidget {
  const WebAboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      children: [
        SunsetText('Kamera dengan pelatih foto', style: text.displaySmall),
        const SizedBox(height: 12),
        Text(
          'Angl membantu pemula memotret lebih bagus langsung saat membidik. '
          'Versi web ini berisi analisis foto, spot Bandung, dan materi '
          'belajar. Kamera dan tutorial langsung ada di aplikasi Android.',
          style: text.bodyLarge?.copyWith(color: AnglColors.muted),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FilledButton.icon(
              onPressed: () => launchUrl(_apk),
              icon: const Icon(Icons.android),
              label: const Text('Unduh APK Android'),
            ),
            OutlinedButton.icon(
              onPressed: () => launchUrl(_repo),
              icon: const Icon(Icons.code),
              label: const Text('Kode sumber'),
            ),
          ],
        ),
        const SizedBox(height: 28),
        LayoutBuilder(
          builder: (context, box) {
            final columns = box.maxWidth >= 560 ? 2 : 1;
            final width = (box.maxWidth - 12 * (columns - 1)) / columns;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final (icon, title, body) in _features)
                  SizedBox(
                    width: width,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            SunsetBadge(icon: icon, size: 42),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(title, style: text.titleMedium),
                                  const SizedBox(height: 2),
                                  Text(body, style: text.bodySmall),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 28),
        Text(
          'DIBUAT OLEH',
          style: text.labelSmall?.copyWith(color: AnglColors.orange),
        ),
        const SizedBox(height: 4),
        Text(appAuthor, style: text.titleLarge),
        const SizedBox(height: 6),
        Text(aiCredit, style: text.bodySmall),
        const SizedBox(height: 24),
        Text(
          'Foto yang dianalisis diperkecil dan dibuang metadatanya, lalu '
          'dinilai oleh Google Gemini. Angl tidak menyimpan foto.',
          style: text.bodySmall,
        ),
      ],
    );
  }
}
