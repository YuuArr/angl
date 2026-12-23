import 'package:angl/features/analysis/analysis_result.dart';
import 'package:angl/features/learn/lessons.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every photo rule the AI can mention has a lesson', () {
    final covered = lessons.map((l) => l.rule).toSet();

    for (final rule in PhotoRule.values.where((r) => r != PhotoRule.other)) {
      expect(covered, contains(rule), reason: rule.name);
    }
  });

  test('lessons have ids, text, and at least one practice step', () {
    expect(lessons.map((l) => l.id).toSet().length, lessons.length);
    for (final l in lessons) {
      expect(l.title.trim(), isNotEmpty, reason: l.id);
      expect(l.why.trim(), isNotEmpty, reason: l.id);
      expect(l.practice, isNotEmpty, reason: l.id);
    }
  });

  test('lesson for a rule can be looked up', () {
    expect(lessonFor(PhotoRule.horizon)?.rule, PhotoRule.horizon);
    expect(lessonFor(PhotoRule.other), isNull);
  });
}
