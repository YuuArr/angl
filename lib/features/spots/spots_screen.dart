import 'package:angl/features/spots/bandung_spots.dart';
import 'package:angl/features/spots/photo_spot.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Daftar spot foto Bandung dengan tips komposisi.
class SpotsScreen extends StatelessWidget {
  const SpotsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Spot foto Bandung')),
      body: const SpotsView(),
    );
  }
}

/// Isi daftar spot, dipakai di aplikasi HP dan versi web.
class SpotsView extends StatefulWidget {
  const SpotsView({super.key});

  @override
  State<SpotsView> createState() => _SpotsViewState();
}

class _SpotsViewState extends State<SpotsView> {
  SpotCategory? _category;

  @override
  Widget build(BuildContext context) {
    final spots = spotsIn(_category);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Semua'),
              selected: _category == null,
              onSelected: (_) => setState(() => _category = null),
            ),
            for (final c in SpotCategory.values)
              ChoiceChip(
                label: Text(c.label),
                selected: _category == c,
                onSelected: (_) => setState(() => _category = c),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Jam buka, tiket, dan akses bisa berubah. Cek info terbaru di Maps.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        for (final s in spots) _SpotCard(spot: s),
      ],
    );
  }
}

class _SpotCard extends StatelessWidget {
  const _SpotCard({required this.spot});

  final PhotoSpot spot;

  Future<void> _openMaps(BuildContext context) async {
    final ok = await launchUrl(
      spot.mapsUri,
      mode: LaunchMode.externalApplication,
    );
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Google Maps tidak bisa dibuka.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: ExpansionTile(
        shape: const Border(),
        title: Text(spot.name, style: text.titleMedium),
        subtitle: Text('${spot.area} · ${spot.category.label}'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.schedule, size: 18),
              const SizedBox(width: 6),
              Expanded(child: Text(spot.bestTime)),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final g in spot.goodFor)
                Chip(
                  label: Text(g.label),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 8),
          for (final tip in spot.tips)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  '),
                  Expanded(child: Text(tip)),
                ],
              ),
            ),
          const SizedBox(height: 4),
          FilledButton.tonalIcon(
            onPressed: () => _openMaps(context),
            icon: const Icon(Icons.map),
            label: const Text('Buka di Google Maps'),
          ),
        ],
      ),
    );
  }
}
