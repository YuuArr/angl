import 'dart:math';

import 'package:angl/features/aim/aim_overlay.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, ValueNotifier<Point<double>?> eye) =>
      tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 300,
            height: 400,
            child: AimOverlay(
              listenable: eye,
              eye: () => eye.value,
              frontCamera: false,
            ),
          ),
        ),
      );

  testWidgets('asks to show a face when none is detected', (tester) async {
    final eye = ValueNotifier<Point<double>?>(null);
    await pump(tester, eye);

    expect(find.textContaining('wajah'), findsOneWidget);
  });

  testWidgets('shows the direction hint and updates when aligned', (
    tester,
  ) async {
    final eye = ValueNotifier<Point<double>?>(const Point(0.1, 1 / 3));
    await pump(tester, eye);

    expect(find.textContaining('HP ke kiri'), findsOneWidget);

    eye.value = const Point(1 / 3, 1 / 3);
    await tester.pump();

    expect(find.textContaining('Pas'), findsOneWidget);
  });
}
