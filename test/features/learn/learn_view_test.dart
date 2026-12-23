import 'package:angl/features/composition/grid_type.dart';
import 'package:angl/features/learn/learn_view.dart';
import 'package:angl/features/learn/lessons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('"Coba di kamera" reports the lesson grid', (tester) async {
    GridType? tried;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: LearnView(onTry: (g) => tried = g)),
      ),
    );
    final lesson = lessons.firstWhere((l) => l.tryGrid != null);

    await tester.tap(find.text(lesson.title));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Coba di kamera'));

    expect(tried, lesson.tryGrid);
  });

  testWidgets('without a callback there is no camera button', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: LearnView())),
    );

    await tester.tap(find.text(lessons.first.title));
    await tester.pumpAndSettle();

    expect(find.text('Coba di kamera'), findsNothing);
    expect(find.text(lessons.first.practice.first), findsOneWidget);
  });
}
