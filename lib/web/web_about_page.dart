import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

final Uri _repo = Uri.https('github.com', '/YuuArr/angl');
final Uri _apk = Uri.https('github.com', '/YuuArr/angl/releases/tag/latest');

class WebAboutPage extends StatelessWidget {
  const WebAboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Angl — find your best angle', style: text.headlineSmall),
        const SizedBox(height: 8),
        const Text(
          'Angl adalah kamera dengan pelatih foto. Aplikasi Android-nya '
          'memberi garis komposisi, horizon, panduan pose dengan deteksi '
          'tubuh di HP, panduan suara untuk foto sendiri, dan analisis AI.',
        ),
        const SizedBox(height: 8),
        const Text(
          'Versi web ini berisi analisis foto dan spot foto Bandung. '
          'Kamera dan panduan pose hanya ada di aplikasi Android.',
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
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
        const SizedBox(height: 16),
        Text(
          'Foto yang dianalisis diperkecil dan dibuang metadatanya, lalu '
          'dinilai oleh Google Gemini. Angl tidak menyimpan foto.',
          style: text.bodySmall,
        ),
      ],
    );
  }
}
