import 'dart:typed_data';

import 'package:angl/features/analysis/analysis_client.dart';
import 'package:angl/features/analysis/analysis_result.dart';
import 'package:angl/features/history/history_screen.dart';
import 'package:angl/features/history/history_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _MemoryStore implements HistoryStore {
  final List<HistoryEntry> entries = [];

  @override
  Future<HistoryEntry> add(
    PhotoAnalysis analysis,
    AnalysisMode mode,
    Uint8List jpeg, {
    double aspectRatio = 1,
  }) async {
    final e = HistoryEntry(
      id: '${entries.length}',
      createdAt: DateTime(2026, 12, 1, 9, 5),
      mode: mode,
      analysis: analysis,
      photoPath: '/tidak/ada.jpg',
    );
    entries.insert(0, e);
    return e;
  }

  @override
  Future<void> clear() async => entries.clear();

  @override
  Future<List<HistoryEntry>> list() async => List.of(entries);

  @override
  Future<void> remove(String id) async =>
      entries.removeWhere((e) => e.id == id);
}

PhotoAnalysis _a(int score, String summary) => PhotoAnalysis(
  score: score,
  summary: summary,
  strengths: const [],
  suggestions: const [],
  crop: null,
);

void main() {
  testWidgets('empty history explains how to fill it', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: HistoryScreen(store: _MemoryStore())),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Belum ada riwayat'), findsOneWidget);
  });

  testWidgets('lists entries with score and mode, swipe deletes', (
    tester,
  ) async {
    final store = _MemoryStore();
    await store.add(
      _a(55, 'Foto pertama'),
      AnalysisMode.landscape,
      Uint8List(0),
    );
    await store.add(_a(81, 'Foto kedua'), AnalysisMode.portrait, Uint8List(0));

    await tester.pumpWidget(MaterialApp(home: HistoryScreen(store: store)));
    await tester.pumpAndSettle();

    expect(find.text('Foto kedua'), findsOneWidget);
    expect(find.text('81'), findsOneWidget);
    expect(find.textContaining('Potret · 01/12/2026'), findsOneWidget);

    await tester.drag(find.text('Foto kedua'), const Offset(-600, 0));
    await tester.pumpAndSettle();

    expect(find.text('Foto kedua'), findsNothing);
    expect(store.entries.map((e) => e.analysis.summary), ['Foto pertama']);
  });

  testWidgets('clear all asks first', (tester) async {
    final store = _MemoryStore();
    await store.add(_a(60, 'Satu'), AnalysisMode.landscape, Uint8List(0));
    await tester.pumpWidget(MaterialApp(home: HistoryScreen(store: store)));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Hapus semua'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(store.entries, isEmpty);
    expect(find.textContaining('Belum ada riwayat'), findsOneWidget);
  });
}
