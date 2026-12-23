import 'package:angl/features/analysis/consent.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<bool?> ask(WidgetTester tester, String answer) async {
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                result = await ensureAnalysisConsent(context),
            child: const Text('mulai'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('mulai'));
    await tester.pumpAndSettle();
    if (answer.isNotEmpty) {
      await tester.tap(find.text(answer));
      await tester.pumpAndSettle();
    }
    return result;
  }

  testWidgets('agreeing is remembered, so the dialog shows only once', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    expect(await ask(tester, 'Setuju'), isTrue);
    expect(await ask(tester, ''), isTrue);
    expect(find.text('Kirim foto untuk dianalisis?'), findsNothing);
  });

  testWidgets('cancel sends nothing and asks again next time', (tester) async {
    SharedPreferences.setMockInitialValues({});

    expect(await ask(tester, 'Batal'), isFalse);
    await ask(tester, '');
    expect(find.text('Kirim foto untuk dianalisis?'), findsOneWidget);
  });
}
