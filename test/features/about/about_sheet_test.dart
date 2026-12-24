import 'package:angl/features/about/about_sheet.dart';
import 'package:angl/features/about/credits.dart';
import 'package:angl/ui/app_theme.dart';
import 'package:angl/web/web_about_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('the author is Yudis Jalu Wicaksono', () {
    expect(appAuthor, 'Yudis Jalu Wicaksono');
  });

  testWidgets('about sheet credits the author and the AI assistance', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: anglTheme(),
        home: const Scaffold(body: SingleChildScrollView(child: AboutSheet())),
      ),
    );

    expect(find.text(appAuthor), findsOneWidget);
    expect(find.textContaining('Claude'), findsOneWidget);
    expect(find.text('Profil GitHub'), findsOneWidget);
  });

  testWidgets('web about page credits the author', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: anglTheme(),
        home: const Scaffold(body: WebAboutPage()),
      ),
    );
    await tester.scrollUntilVisible(
      find.text(appAuthor),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text(appAuthor), findsOneWidget);
  });
}
