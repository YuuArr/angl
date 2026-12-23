import 'dart:io';
import 'dart:typed_data';

import 'package:angl/features/analysis/analysis_client.dart';
import 'package:angl/features/analysis/analysis_result.dart';
import 'package:angl/features/history/history_store.dart';
import 'package:flutter_test/flutter_test.dart';

PhotoAnalysis _analysis(int score) => PhotoAnalysis(
  score: score,
  summary: 'Ringkas $score',
  strengths: const ['Horizon lurus'],
  suggestions: const [
    Suggestion(rule: PhotoRule.ruleOfThirds, message: 'Geser', priority: 1),
  ],
  crop: const NormalizedCrop(0.1, 0.1, 0.8, 0.8),
);

final _jpeg = Uint8List.fromList([0xFF, 0xD8, 1, 2, 3]);

void main() {
  late Directory dir;
  late int clock;

  FileHistoryStore store({int maxEntries = 30}) => FileHistoryStore(
    dir,
    maxEntries: maxEntries,
    now: () => DateTime.utc(2026, 12, 1).add(Duration(minutes: clock++)),
  );

  setUp(() {
    dir = Directory.systemTemp.createTempSync('angl_history');
    clock = 0;
  });

  tearDown(() => dir.deleteSync(recursive: true));

  test('saved entries come back newest first, also after reopening', () async {
    await store().add(_analysis(50), AnalysisMode.landscape, _jpeg);
    await store().add(_analysis(80), AnalysisMode.portrait, _jpeg);

    final entries = await store().list();

    expect(entries.map((e) => e.analysis.score), [80, 50]);
    expect(entries.first.mode, AnalysisMode.portrait);
    expect(
      entries.first.analysis.crop,
      const NormalizedCrop(0.1, 0.1, 0.8, 0.8),
    );
    expect(File(entries.first.photoPath).readAsBytesSync(), _jpeg);
  });

  test('keeps only the newest entries and deletes old photos', () async {
    final s = store(maxEntries: 2);
    final first = await s.add(_analysis(1), AnalysisMode.landscape, _jpeg);
    await s.add(_analysis(2), AnalysisMode.landscape, _jpeg);
    await s.add(_analysis(3), AnalysisMode.landscape, _jpeg);

    final entries = await s.list();

    expect(entries.map((e) => e.analysis.score), [3, 2]);
    expect(File(first.photoPath).existsSync(), isFalse);
  });

  test('remove and clear delete entries and their photos', () async {
    final s = store();
    final a = await s.add(_analysis(1), AnalysisMode.landscape, _jpeg);
    final b = await s.add(_analysis(2), AnalysisMode.landscape, _jpeg);

    await s.remove(a.id);
    expect((await s.list()).map((e) => e.id), [b.id]);
    expect(File(a.photoPath).existsSync(), isFalse);

    await s.clear();
    expect(await s.list(), isEmpty);
    expect(File(b.photoPath).existsSync(), isFalse);
  });

  test('a broken index file reads as empty instead of crashing', () async {
    File('${dir.path}/history.json').writeAsStringSync('{not json');

    expect(await store().list(), isEmpty);
  });

  test('analysis survives a json round trip', () {
    final original = _analysis(64);

    final copy = PhotoAnalysis.fromJson(original.toJson());

    expect(copy.score, 64);
    expect(copy.summary, original.summary);
    expect(copy.strengths, original.strengths);
    expect(copy.suggestions.single.rule, PhotoRule.ruleOfThirds);
    expect(copy.crop, original.crop);
  });
}
