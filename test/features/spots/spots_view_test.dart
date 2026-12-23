import 'package:angl/features/spots/bandung_spots.dart';
import 'package:angl/features/spots/photo_spot.dart';
import 'package:angl/features/spots/spots_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester) =>
      tester.pumpWidget(const MaterialApp(home: Scaffold(body: SpotsView())));

  testWidgets('nature filter hides city spots', (tester) async {
    await pump(tester);
    final city = bandungSpots.firstWhere(
      (s) => s.category == SpotCategory.city,
    );
    expect(find.text(city.name), findsOneWidget);

    await tester.tap(find.text('Alam'));
    await tester.pumpAndSettle();

    expect(find.text(city.name), findsNothing);
  });

  testWidgets('opening a spot shows its tips and maps button', (tester) async {
    await pump(tester);
    final spot = bandungSpots.first;

    await tester.tap(find.text(spot.name));
    await tester.pumpAndSettle();

    expect(find.text(spot.tips.first), findsOneWidget);
    expect(find.text('Buka di Google Maps'), findsOneWidget);
  });
}
