import 'dart:math';

import 'package:angl/features/aim/aim_controller.dart';
import 'package:angl/features/aim/aim_overlay.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, AimController aim) =>
      tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 300,
            height: 400,
            child: AimOverlay(controller: aim, frontCamera: false),
          ),
        ),
      );

  testWidgets('asks to show a face when nothing is detected', (tester) async {
    await pump(tester, AimController());

    expect(find.textContaining('wajah'), findsOneWidget);
  });

  testWidgets('shows the direction hint and updates when aligned', (
    tester,
  ) async {
    final aim = AimController()..updateFace(const Point(0.1, 1 / 3));
    await pump(tester, aim);

    expect(find.textContaining('HP ke kiri'), findsOneWidget);

    aim.updateFace(const Point(1 / 3, 1 / 3));
    await tester.pump();

    expect(find.textContaining('Pas'), findsOneWidget);
  });

  testWidgets('draws the horizon guide in scene mode', (tester) async {
    final aim = AimController()
      ..setContext(scene: true, frontCamera: false)
      ..updateGravity((x: 0, y: 9.8, z: 0));
    await pump(tester, aim);

    expect(find.textContaining('HP sedikit ke'), findsOneWidget);
  });

  testWidgets('shows the detection error when given and idle', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AimOverlay(
          controller: AimController(),
          frontCamera: false,
          error: () => 'Deteksi gagal',
        ),
      ),
    );

    expect(find.text('Deteksi gagal'), findsOneWidget);
  });
}
