import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _consentKey = 'analysis_consent_v1';

/// Meminta izin sekali sebelum foto pertama dikirim ke server.
Future<bool> ensureAnalysisConsent(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(_consentKey) ?? false) return true;
  if (!context.mounted) return false;

  final agreed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Kirim foto untuk dianalisis?'),
      content: const Text(
        'Foto akan diperkecil, dibuang lokasinya, lalu dikirim ke server Angl '
        'dan dinilai oleh AI (Google Gemini). Foto tidak disimpan oleh Angl. '
        'Foto hanya dikirim saat kamu menekan tombol Analisis.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Setuju'),
        ),
      ],
    ),
  );
  if (agreed ?? false) await prefs.setBool(_consentKey, true);
  return agreed ?? false;
}
