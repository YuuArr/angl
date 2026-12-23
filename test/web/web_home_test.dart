import 'package:angl/main_web.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('web home switches between its four tabs', (tester) async {
    await tester.pumpWidget(const AnglWebApp());

    expect(find.text('Nilai fotomu dengan AI'), findsOneWidget);

    await tester.tap(find.text('Spot Bandung'));
    await tester.pumpAndSettle();
    expect(find.text('Gedung Sate'), findsOneWidget);

    await tester.tap(find.text('Belajar'));
    await tester.pumpAndSettle();
    expect(find.text('Rule of thirds'), findsWidgets);

    await tester.tap(find.text('Tentang'));
    await tester.pumpAndSettle();
    expect(find.text('Unduh APK Android'), findsOneWidget);
  });

  testWidgets('without a configured server the analyze tab says so', (
    tester,
  ) async {
    await tester.pumpWidget(const AnglWebApp());

    await tester.ensureVisible(find.text('Pilih foto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilih foto'));
    await tester.pumpAndSettle();

    expect(find.textContaining('belum diatur'), findsOneWidget);
  });
}
