import 'package:angl/features/learn/evidence.dart';
import 'package:angl/features/learn/learn_view.dart';
import 'package:angl/features/learn/lessons.dart';
import 'package:angl/features/learn/sources_page.dart';
import 'package:angl/ui/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget child) => MaterialApp(
  theme: anglTheme(),
  home: Scaffold(body: child),
);

void main() {
  testWidgets('evidence note shows the level, note and source numbers', (
    tester,
  ) async {
    const evidence = Evidence(EvidenceLevel.mixed, 'Catatan riset.', [
      'woods2016',
      'green1995',
    ]);
    await tester.pumpWidget(_app(const EvidenceNote(evidence: evidence)));

    expect(find.text('Bukti campuran'), findsOneWidget);
    expect(find.text('Catatan riset.'), findsOneWidget);
    final a = sourceNumber('woods2016');
    final b = sourceNumber('green1995');
    expect(find.text('Lihat sumber [$a, $b]'), findsOneWidget);
  });

  testWidgets('tradition note without sources still links the page', (
    tester,
  ) async {
    const evidence = Evidence(EvidenceLevel.tradition, 'Belum diuji.');
    await tester.pumpWidget(_app(const EvidenceNote(evidence: evidence)));

    expect(find.text('Tradisi fotografi'), findsOneWidget);
    expect(find.text('Tentang label ini'), findsOneWidget);
  });

  testWidgets('tapping the link opens the sources page', (tester) async {
    await tester.pumpWidget(
      _app(EvidenceNote(evidence: lessonEvidence['rule-of-thirds']!)),
    );
    await tester.tap(find.textContaining('Lihat sumber'));
    await tester.pumpAndSettle();

    expect(find.byType(SourcesPage), findsOneWidget);
    expect(find.text('Sumber & riset'), findsOneWidget);
  });

  testWidgets('sources page explains every level and lists every source', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: anglTheme(), home: const SourcesPage()),
    );

    for (final level in EvidenceLevel.values) {
      expect(find.text(level.label), findsOneWidget);
    }
    for (final s in sources) {
      await tester.scrollUntilVisible(
        find.textContaining(s.citation),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining(s.citation), findsOneWidget);
    }
  });

  testWidgets('lesson body shows its evidence label', (tester) async {
    final lesson = lessons.firstWhere((l) => l.id == 'lens-distortion');
    await tester.pumpWidget(
      _app(SingleChildScrollView(child: LessonBody(lesson: lesson))),
    );

    expect(find.text('Didukung riset'), findsOneWidget);
  });

  testWidgets('learn view links to the sources page', (tester) async {
    await tester.pumpWidget(_app(const LearnView()));
    await tester.tap(find.text('Sumber & riset'));
    await tester.pumpAndSettle();

    expect(find.byType(SourcesPage), findsOneWidget);
  });
}
