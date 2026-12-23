import 'package:angl/features/tutorial/tutorial.dart';
import 'package:angl/features/tutorial/tutorial_card.dart';
import 'package:angl/features/tutorial/tutorial_controller.dart';
import 'package:angl/features/tutorial/tutorial_demo.dart';
import 'package:angl/features/tutorial/tutorials.dart';
import 'package:angl/ui/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const tutorial = Tutorial(
    lessonId: 'demo',
    steps: [
      TutorialStep('Langkah manual pertama', check: TutorialCheck.manual),
      TutorialStep(
        'Langkah otomatis kedua',
        check: TutorialCheck.level,
        demo: TutorialDemo.level,
      ),
      TutorialStep('Jepret fotonya sekarang', check: TutorialCheck.photo),
    ],
  );

  Future<TutorialController> pump(WidgetTester tester) async {
    final c = TutorialController(tutorial);
    var closed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: anglTheme(),
        home: Scaffold(
          body: TutorialCard(
            controller: c,
            title: 'Demo',
            onClose: () => closed = true,
          ),
        ),
      ),
    );
    addTearDown(() => expect(closed, isFalse));
    return c;
  }

  testWidgets('manual step shows Sudah and moves on when tapped', (
    tester,
  ) async {
    final c = await pump(tester);

    expect(find.text('1/3'), findsOneWidget);
    expect(find.text('Langkah manual pertama'), findsOneWidget);
    await tester.tap(find.text('Sudah'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(c.index, 1);
    expect(find.text('Dicek otomatis oleh Angl'), findsOneWidget);
  });

  testWidgets('photo step points at the shutter, finished hides the card', (
    tester,
  ) async {
    final c = await pump(tester);
    c
      ..skip()
      ..skip();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Tombol jepret ada di bawah'), findsOneWidget);

    c.photoTaken();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Jepret fotonya sekarang'), findsNothing);
  });

  testWidgets('every demo animation paints without errors', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Wrap(
          children: [
            for (final d in TutorialDemo.values) TutorialDemoView(demo: d),
          ],
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 450));
    }
    expect(tester.takeException(), isNull);
  });

  test('every tutorial step uses a known demo', () {
    for (final t in tutorials) {
      for (final s in t.steps) {
        expect(TutorialDemo.values, contains(s.demo));
      }
    }
  });
}
