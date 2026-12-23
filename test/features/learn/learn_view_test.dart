import 'package:angl/features/learn/learn_view.dart';
import 'package:angl/features/learn/lessons.dart';
import 'package:angl/ui/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpView(WidgetTester tester, {ValueChanged<Lesson>? onStart}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: anglTheme(),
          home: Scaffold(body: LearnView(onStartTutorial: onStart)),
        ),
      );

  testWidgets('lists lessons with their category filter', (tester) async {
    await pumpView(tester);

    expect(find.text(lessons.first.title), findsOneWidget);
    await tester.ensureVisible(find.text(LessonCategory.light.label));
    await tester.pumpAndSettle();
    await tester.tap(find.text(LessonCategory.light.label));
    await tester.pumpAndSettle();

    final light = lessons.firstWhere((l) => l.category == LessonCategory.light);
    expect(find.text(light.title), findsOneWidget);
    expect(find.text(lessons.first.title), findsNothing);
  });

  testWidgets('opening a lesson and starting its tutorial reports the lesson', (
    tester,
  ) async {
    Lesson? started;
    await pumpView(tester, onStart: (l) => started = l);

    await tester.tap(find.text(lessons.first.title));
    await tester.pumpAndSettle();
    expect(find.text(lessons.first.practice.first), findsOneWidget);

    await tester.tap(find.text('Mulai tutorial di kamera'));
    await tester.pumpAndSettle();

    expect(started, lessons.first);
  });

  testWidgets('without a callback the lesson says the tutorial needs the app', (
    tester,
  ) async {
    await pumpView(tester);

    await tester.tap(find.text(lessons.first.title));
    await tester.pumpAndSettle();

    expect(find.text('Mulai tutorial di kamera'), findsNothing);
    expect(find.textContaining('aplikasi Android'), findsOneWidget);
  });

  testWidgets('LearnScreen pops with the lesson to practise', (tester) async {
    Lesson? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: anglTheme(),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await Navigator.push<Lesson>(
                context,
                MaterialPageRoute(builder: (_) => const LearnScreen()),
              );
            },
            child: const Text('buka'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(lessons.first.title));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mulai tutorial di kamera'));
    await tester.pumpAndSettle();

    expect(result, lessons.first);
  });

  testWidgets('lesson sheet shows the lesson body', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: anglTheme(),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showLessonSheet(context, lessons[2]),
            child: const Text('buka'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();

    expect(find.text(lessons[2].why), findsOneWidget);
  });
}
