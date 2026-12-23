import 'package:angl/features/analysis/analysis_client.dart';
import 'package:angl/features/learn/learn_view.dart';
import 'package:angl/features/spots/spots_screen.dart';
import 'package:angl/web/web_about_page.dart';
import 'package:angl/web/web_analyze_page.dart';
import 'package:material_ui/material_ui.dart';

/// Versi web Angl: analisis foto dan spot Bandung. Kamera dan panduan pose
/// hanya ada di aplikasi Android.
void main() => runApp(const AnglWebApp());

class AnglWebApp extends StatelessWidget {
  const AnglWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Angl — find your best angle',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF97316),
          brightness: Brightness.dark,
        ),
      ),
      home: const WebHome(),
    );
  }
}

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
    final pages = [
      WebAnalyzePage(client: _client),
      const SpotsView(),
      const LearnView(),
      const WebAboutPage(),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Angl')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: IndexedStack(index: _tab, children: pages),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.auto_awesome),
            label: 'Analisis',
          ),
          NavigationDestination(icon: Icon(Icons.place), label: 'Spot Bandung'),
          NavigationDestination(icon: Icon(Icons.school), label: 'Belajar'),
          NavigationDestination(
            icon: Icon(Icons.info_outline),
            label: 'Tentang',
          ),
        ],
      ),
    );
  }
}
