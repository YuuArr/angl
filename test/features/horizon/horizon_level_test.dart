import 'package:angl/features/horizon/horizon_level.dart';
import 'package:angl/features/horizon/horizon_math.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Stream<HorizonReading?> s) => MaterialApp(
  home: Scaffold(body: HorizonLevel(readings: s)),
);

void main() {
  testWidgets('shows "Lurus" when the phone is level', (tester) async {
    await tester.pumpWidget(
      _host(
        Stream.value(const HorizonReading(rollDegrees: 0.3, tiltDegrees: 0.3)),
      ),
    );
    await tester.pump();

    expect(find.text('Lurus'), findsOneWidget);
  });

  testWidgets('shows the tilt in degrees when the phone is tilted', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        Stream.value(
          const HorizonReading(rollDegrees: -4.25, tiltDegrees: -4.25),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('4,3°'), findsOneWidget);
    expect(find.text('Lurus'), findsNothing);
  });

  testWidgets('shows nothing when the phone lies flat', (tester) async {
    await tester.pumpWidget(_host(Stream.value(null)));
    await tester.pump();

    expect(find.text('Lurus'), findsNothing);
    expect(find.textContaining('°'), findsNothing);
  });
}
