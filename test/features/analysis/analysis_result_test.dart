import 'package:angl/features/analysis/analysis_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final json = {
    'score': 72,
    'summary': 'Komposisi sudah cukup baik.',
    'strengths': ['Horizon lurus'],
    'suggestions': [
      {'rule': 'rule_of_thirds', 'message': 'Geser objek.', 'priority': 1},
      {'rule': 'aneh', 'message': 'Lainnya.', 'priority': 3},
    ],
    'crop': {'x': 0.1, 'y': 0.0, 'w': 0.8, 'h': 0.9},
  };

  test('reads every field', () {
    final a = PhotoAnalysis.fromJson(json);

    expect(a.score, 72);
    expect(a.summary, 'Komposisi sudah cukup baik.');
    expect(a.strengths, ['Horizon lurus']);
    expect(a.suggestions.first.rule, PhotoRule.ruleOfThirds);
    expect(a.suggestions.first.priority, 1);
    expect(a.crop, const NormalizedCrop(0.1, 0.0, 0.8, 0.9));
  });

  test('new photography rules are read from their wire names', () {
    expect(PhotoRule.fromWire('negative_space'), PhotoRule.negativeSpace);
    expect(PhotoRule.fromWire('vertical_lines'), PhotoRule.verticalLines);
    expect(PhotoRule.fromWire('silhouette'), PhotoRule.silhouette);
    expect(
      PhotoRule.values.map((r) => r.wire).toSet().length,
      PhotoRule.values.length,
    );
  });

  test('unknown rules become "other"', () {
    expect(PhotoAnalysis.fromJson(json).suggestions[1].rule, PhotoRule.other);
  });

  test('crop may be missing', () {
    expect(PhotoAnalysis.fromJson({...json, 'crop': null}).crop, isNull);
  });

  test('score is clamped to 0..100', () {
    expect(PhotoAnalysis.fromJson({...json, 'score': 140}).score, 100);
  });

  test('broken data throws FormatException', () {
    expect(
      () => PhotoAnalysis.fromJson({'score': 'tinggi'}),
      throwsFormatException,
    );
  });

  test('every rule has an Indonesian label', () {
    for (final r in PhotoRule.values) {
      expect(r.label, isNotEmpty);
    }
  });

  group('NormalizedCrop.toPixels', () {
    test('converts fractions into a pixel rectangle', () {
      final r = const NormalizedCrop(0.1, 0.2, 0.5, 0.5).toPixels(1000, 800);

      expect((r.left, r.top, r.width, r.height), (100, 160, 500, 400));
    });

    test('never goes outside the image', () {
      final r = const NormalizedCrop(0.9, 0.9, 0.5, 0.5).toPixels(1000, 800);

      expect(r.left + r.width, lessThanOrEqualTo(1000));
      expect(r.top + r.height, lessThanOrEqualTo(800));
      expect(r.width, greaterThan(0));
    });
  });
}
