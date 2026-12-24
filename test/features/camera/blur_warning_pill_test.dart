import 'package:angl/features/camera/blur_warning_pill.dart';
import 'package:angl/features/camera/sharpness.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, BlurWarning w) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(body: BlurWarningPill(warning: w)),
  ),
);

void main() {
  testWidgets('shows nothing when the image is fine', (tester) async {
    await _pump(tester, BlurWarning.none);
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('shows the instruction for each warning', (tester) async {
    for (final w in [BlurWarning.shaky, BlurWarning.blurry]) {
      await _pump(tester, w);
      await tester.pumpAndSettle();
      expect(find.text(blurWarningText(w)!), findsOneWidget);
    }
  });
}
