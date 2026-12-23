import 'package:angl/features/learn/lessons.dart';
import 'package:angl/features/tutorial/tutorial.dart';
import 'package:angl/features/tutorial/tutorials.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every lesson has a camera tutorial', () {
    for (final lesson in lessons) {
      expect(tutorialFor(lesson.id), isNotNull, reason: lesson.id);
    }
  });

  test('tutorials have 3-5 steps and end with taking a photo', () {
    for (final t in tutorials) {
      expect(t.steps.length, inInclusiveRange(3, 5), reason: t.lessonId);
      expect(t.steps.last.check, TutorialCheck.photo, reason: t.lessonId);
      expect(
        t.steps.where((s) => s.check == TutorialCheck.photo).length,
        1,
        reason: t.lessonId,
      );
      for (final s in t.steps) {
        expect(s.text.length, inInclusiveRange(10, 110), reason: s.text);
      }
    }
  });

  test('most tutorials check at least one step automatically', () {
    final automatic = tutorials.where(
      (t) => t.steps.any((s) => !s.isManual && s.check != TutorialCheck.photo),
    );
    expect(automatic.length, greaterThanOrEqualTo(tutorials.length * 0.6));
  });

  test('tutorials point at existing lessons only once', () {
    final ids = tutorials.map((t) => t.lessonId).toList();
    expect(ids.toSet().length, ids.length);
    final lessonIds = lessons.map((l) => l.id).toSet();
    expect(lessonIds.containsAll(ids), isTrue);
  });
}
