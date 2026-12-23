import 'package:flutter/services.dart';
import 'package:angl/ui/app_theme.dart';
import 'package:material_ui/material_ui.dart';

import 'package:angl/features/camera/camera_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Tampilan dikunci tegak. Foto tetap mengikuti posisi HP saat memotret.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const AnglApp());
}

class AnglApp extends StatelessWidget {
  const AnglApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Angl',
      debugShowCheckedModeBanner: false,
      theme: anglTheme(),
      home: const CameraScreen(),
    );
  }
}
