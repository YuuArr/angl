import 'dart:async';

import 'package:angl/features/about/credits.dart';
import 'package:angl/features/learn/sources_page.dart';
import 'package:angl/ui/app_theme.dart';
import 'package:angl/ui/glass.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Isi lembar "Tentang Angl": pembuat, pernyataan bantuan AI, dan tautan.
class AboutSheet extends StatelessWidget {
  const AboutSheet({super.key});

  Future<void> _openGithub(BuildContext context) async {
    final opened = await launchUrl(
      authorGithub,
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tautan tidak bisa dibuka.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SunsetBadge(icon: Icons.center_focus_strong, size: 60),
          const SizedBox(height: 14),
          SunsetText('Angl', style: text.headlineMedium),
          Text('find your best angle', style: text.bodySmall),
          const SizedBox(height: 20),
          Text(
            'DIBUAT OLEH',
            style: text.labelSmall?.copyWith(color: AnglColors.orange),
          ),
          const SizedBox(height: 4),
          Text(appAuthor, style: text.titleLarge),
          const SizedBox(height: 12),
          Text(aiCredit, textAlign: TextAlign.center, style: text.bodySmall),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => unawaited(_openGithub(context)),
                icon: const Icon(Icons.code),
                label: const Text('Profil GitHub'),
              ),
              OutlinedButton.icon(
                onPressed: () => unawaited(
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SourcesPage(),
                    ),
                  ),
                ),
                icon: const Icon(Icons.science),
                label: const Text('Sumber & riset'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
