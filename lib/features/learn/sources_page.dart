import 'dart:async';

import 'package:angl/features/learn/evidence.dart';
import 'package:angl/ui/app_theme.dart';
import 'package:angl/ui/glass.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Warna penanda tiap tingkat bukti.
Color evidenceColor(EvidenceLevel level) => switch (level) {
  EvidenceLevel.research => AnglColors.mint,
  EvidenceLevel.mixed => AnglColors.amber,
  EvidenceLevel.tradition => AnglColors.muted,
};

IconData _evidenceIcon(EvidenceLevel level) => switch (level) {
  EvidenceLevel.research => Icons.science,
  EvidenceLevel.mixed => Icons.balance,
  EvidenceLevel.tradition => Icons.photo_camera,
};

/// Label tingkat bukti berbentuk pil kecil.
class EvidenceBadge extends StatelessWidget {
  const EvidenceBadge({super.key, required this.level});

  final EvidenceLevel level;

  @override
  Widget build(BuildContext context) {
    final color = evidenceColor(level);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_evidenceIcon(level), size: 14, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              level.label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kotak "Dasar riset": label tingkat bukti, catatan, dan tautan ke daftar
/// pustaka. Dipakai di halaman materi, penjelasan garis, dan pose.
class EvidenceNote extends StatelessWidget {
  const EvidenceNote({super.key, required this.evidence});

  final Evidence evidence;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final numbers = evidence.sources.map(sourceNumber).join(', ');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AnglColors.raised,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AnglColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EvidenceBadge(level: evidence.level),
          const SizedBox(height: 8),
          Text(evidence.note, style: text.bodyMedium),
          const SizedBox(height: 4),
          TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: () => unawaited(
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SourcesPage()),
              ),
            ),
            child: Text(
              numbers.isEmpty ? 'Tentang label ini' : 'Lihat sumber [$numbers]',
            ),
          ),
        ],
      ),
    );
  }
}

/// Daftar pustaka: arti tiap label lalu semua sumber bernomor.
class SourcesPage extends StatelessWidget {
  const SourcesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        children: [
          SunsetText('Sumber & riset', style: text.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'Setiap aturan, garis bantu, dan pose di Angl diberi label '
            'sesuai kekuatan buktinya. Bila riset tidak mendukung sebuah '
            'klaim populer, Angl mengatakannya.',
            style: text.bodyMedium?.copyWith(color: AnglColors.muted),
          ),
          const SizedBox(height: 20),
          for (final level in EvidenceLevel.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EvidenceBadge(level: level),
                  const SizedBox(height: 6),
                  Text(level.meaning, style: text.bodySmall),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Text(
            'DAFTAR PUSTAKA',
            style: text.labelSmall?.copyWith(color: AnglColors.orange),
          ),
          const SizedBox(height: 10),
          for (final (i, source) in sources.indexed)
            _SourceTile(number: i + 1, source: source),
        ],
      ),
    );
  }
}

class _SourceTile extends StatelessWidget {
  const _SourceTile({required this.number, required this.source});

  final int number;
  final Source source;

  Future<void> _open(BuildContext context, Uri url) async {
    final opened = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tautan tidak bisa dibuka.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final url = source.url;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '[$number]',
              style: text.titleSmall?.copyWith(color: AnglColors.orange),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(source.citation, style: text.bodySmall),
                  const SizedBox(height: 8),
                  Text(source.finding, style: text.bodyMedium),
                  if (url != null)
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 36),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => unawaited(_open(context, url)),
                      icon: const Icon(Icons.open_in_new, size: 16),
                      label: Text(url.host),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
