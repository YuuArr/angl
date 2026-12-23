import 'package:angl/features/analysis/analysis_result.dart';
import 'package:angl/features/analysis/analysis_view.dart';
import 'package:angl/features/learn/lessons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

const _analysis = PhotoAnalysis(
  score: 73,
  summary: 'Komposisi cukup baik.',
  strengths: ['Horizon lurus'],
  suggestions: [
    Suggestion(
      rule: PhotoRule.leadingLines,
      message: 'Pakai garis jalan',
      priority: 1,
    ),
  ],
  crop: null,
);

void main() {
  testWidgets('shows score, summary, strengths, and suggestions', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AnalysisDetails(analysis: _analysis)),
      ),
    );

    expect(find.text('73'), findsOneWidget);
    expect(find.text('Komposisi cukup baik.'), findsOneWidget);
    expect(find.text('Horizon lurus'), findsOneWidget);
    expect(find.text('Pakai garis jalan'), findsOneWidget);
    expect(find.text(PhotoRule.leadingLines.label), findsOneWidget);
  });

  testWidgets('tapping a suggestion opens the matching lesson', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AnalysisDetails(analysis: _analysis)),
      ),
    );

    await tester.tap(find.text('Pakai garis jalan'));
    await tester.pumpAndSettle();

    final lesson = lessonFor(PhotoRule.leadingLines)!;
    expect(find.text(lesson.title), findsWidgets);
    expect(find.text(lesson.practice.first), findsOneWidget);
  });

  testWidgets('photo with a crop draws the crop box', (tester) async {
    final png = img.encodePng(img.Image(width: 4, height: 3));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CroppedPhoto(
            image: MemoryImage(png),
            aspectRatio: 4 / 3,
            crop: const NormalizedCrop(0.1, 0.1, 0.5, 0.5),
          ),
        ),
      ),
    );

    expect(
      find.descendant(
        of: find.byType(CroppedPhoto),
        matching: find.byType(CustomPaint),
      ),
      findsWidgets,
    );
    expect(tester.takeException(), isNull);
  });
}
