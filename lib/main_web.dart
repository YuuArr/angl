import 'package:angl/features/analysis/analysis_client.dart';
import 'package:angl/features/learn/learn_view.dart';
import 'package:angl/features/spots/spots_screen.dart';
import 'package:angl/ui/app_theme.dart';
import 'package:angl/ui/glass.dart';
import 'package:angl/web/web_about_page.dart';
import 'package:angl/web/web_analyze_page.dart';
import 'package:material_ui/material_ui.dart';

/// Versi web Angl: analisis foto, spot Bandung, dan materi belajar. Kamera
/// dan tutorial langsung hanya ada di aplikasi Android.
void main() => runApp(const AnglWebApp());

class AnglWebApp extends StatelessWidget {
  const AnglWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Angl — find your best angle',
      debugShowCheckedModeBanner: false,
      theme: anglTheme(),
      home: const WebHome(),
    );
  }
}

/// Layar di atas lebar ini memakai tab di bar atas, bukan bar bawah.
const double _wideLayout = 900;

const List<(IconData, String)> _tabs = [
  (Icons.auto_awesome, 'Analisis'),
  (Icons.place, 'Spot Bandung'),
  (Icons.school, 'Belajar'),
  (Icons.info_outline, 'Tentang'),
];

class WebHome extends StatefulWidget {
  const WebHome({super.key});

  @override
  State<WebHome> createState() => _WebHomeState();
}

class _WebHomeState extends State<WebHome> {
  final AnalysisClient _client = AnalysisClient();
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= _wideLayout;
    final pages = [
      WebAnalyzePage(client: _client),
      const SpotsView(),
      const LearnView(),
      const WebAboutPage(),
    ];
    return Scaffold(
      body: Stack(
        children: [
          // Cahaya senja samar di belakang konten.
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0.8, -1.1),
                  radius: 1.3,
                  colors: [Color(0x33F97316), Color(0x00000000)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _TopBar(
                  wide: wide,
                  tab: _tab,
                  onTab: (i) => setState(() => _tab = i),
                ),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: IndexedStack(index: _tab, children: pages),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: (i) => setState(() => _tab = i),
              destinations: [
                for (final (icon, label) in _tabs)
                  NavigationDestination(icon: Icon(icon), label: label),
              ],
            ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.wide, required this.tab, required this.onTab});

  final bool wide;
  final int tab;
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Row(
        children: [
          const SunsetBadge(icon: Icons.center_focus_strong, size: 36),
          const SizedBox(width: 10),
          Text('Angl', style: text.titleLarge),
          const Spacer(),
          if (wide)
            Glass(
              radius: 24,
              tint: AnglColors.surface,
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  for (final (i, (icon, label)) in _tabs.indexed)
                    _TopTab(
                      icon: icon,
                      label: label,
                      selected: i == tab,
                      onTap: () => onTab(i),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TopTab extends StatelessWidget {
  const _TopTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? AnglColors.orange.withValues(alpha: 0.18)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? AnglColors.orange : AnglColors.muted,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AnglColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
