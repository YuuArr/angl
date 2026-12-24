import 'package:angl/features/camera/camera_controls.dart';
import 'package:angl/features/composition/grid_type.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('grid label is not cut off on a narrow phone', (tester) async {
    // Lebar 360 dp, seperti Samsung S24.
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    for (final grid in GridType.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TopControls(
                grid: grid,
                showHorizon: false,
                aimOn: false,
                onToggleAim: () {},
                onNextGrid: () {},
                onShowTip: () {},
                onToggleHorizon: () {},
                onOpenSpots: () {},
                onOpenHistory: () {},
                onOpenLearn: () {},
                onOpenAbout: () {},
              ),
            ),
          ),
        ),
      );

      final paragraph = tester.renderObject<RenderParagraph>(
        find.text(grid.label),
      );
      expect(paragraph.didExceedMaxLines, isFalse, reason: grid.label);
    }
  });
}
