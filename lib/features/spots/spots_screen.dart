import 'package:angl/features/spots/bandung_spots.dart';
import 'package:angl/features/spots/photo_spot.dart';
import 'package:angl/ui/glass.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Daftar spot foto Bandung dengan tips komposisi.
class SpotsScreen extends StatelessWidget {
  const SpotsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(), body: const SpotsView());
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
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        SunsetText('Spot foto Bandung', style: text.headlineMedium),
        const SizedBox(height: 6),
        Text(
          '${spotsIn(null).length} tempat pilihan dengan jam terbaik dan '
          'tips sudut foto.',
          style: text.bodySmall,
        ),
        const SizedBox(height: 16),
        Wrap(
          runSpacing: 8,
          spacing: 8,
          children: [
            ChoiceChip(
              showCheckmark: false,
              label: const Text('Semua'),
              selected: _category == null,
              onSelected: (_) => setState(() => _category = null),
            ),
            for (final c in SpotCategory.values)
              ChoiceChip(
                showCheckmark: false,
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
        for (final s in spots)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _SpotCard(spot: s),
          ),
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
      clipBehavior: Clip.antiAlias,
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
