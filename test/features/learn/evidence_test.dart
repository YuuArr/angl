import 'package:angl/features/composition/grid_type.dart';
import 'package:angl/features/learn/evidence.dart';
import 'package:angl/features/learn/lessons.dart';
import 'package:angl/features/pose/pose_templates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final allEvidence = [
    for (final l in lessons) lessonEvidence[l.id],
    for (final g in GridType.values)
      if (g != GridType.none) gridEvidence[g],
    for (final p in poseTemplates) poseEvidence[p.id],
  ];

  test('every lesson, grid and pose has an evidence label', () {
    for (final l in lessons) {
      expect(lessonEvidence[l.id], isNotNull, reason: l.id);
    }
    for (final g in GridType.values.where((g) => g != GridType.none)) {
      expect(gridEvidence[g], isNotNull, reason: g.name);
    }
    for (final p in poseTemplates) {
      expect(poseEvidence[p.id], isNotNull, reason: p.id);
    }
  });

  test('research and mixed labels always cite at least one source', () {
    for (final e in allEvidence.nonNulls) {
      if (e.level != EvidenceLevel.tradition) {
        expect(e.sources, isNotEmpty, reason: e.note);
      }
    }
  });

  test('every cited source exists and every source is cited', () {
    final ids = {for (final s in sources) s.id};
    expect(ids.length, sources.length, reason: 'source ids are unique');
    final cited = {for (final e in allEvidence.nonNulls) ...e.sources};
    expect(ids.containsAll(cited), isTrue);
    expect(cited.containsAll(ids), isTrue);
  });

  test('source links use https', () {
    for (final s in sources) {
      final url = s.url;
      if (url != null) expect(url.scheme, 'https', reason: s.id);
    }
  });

  test('sources are numbered in list order starting at 1', () {
    expect(sourceNumber(sources.first.id), 1);
    expect(sourceNumber(sources.last.id), sources.length);
  });

  test('claims that research does not support are no longer stated', () {
    String why(String id) => lessons.firstWhere((l) => l.id == id).why;

    expect(why('rule-of-thirds'), isNot(contains('bosan')));
    expect(why('rule-of-odds'), contains('belum'));
    expect(GridType.goldenRatio.tip, isNot(contains('lebih seimbang')));
  });
}
