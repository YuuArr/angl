import 'package:angl/features/aim/aim_controller.dart';
import 'package:angl/features/tutorial/tutorial.dart';
import 'package:angl/features/tutorial/tutorial_controller.dart';
import 'package:flutter_test/flutter_test.dart';

const _tutorial = Tutorial(
  lessonId: 'demo',
  steps: [
    TutorialStep('Luruskan HP', check: TutorialCheck.level),
    TutorialStep('Cari objek', check: TutorialCheck.manual),
    TutorialStep('Letakkan objek', check: TutorialCheck.objectOnThirds),
    TutorialStep('Jepret', check: TutorialCheck.photo),
  ],
);

void main() {
  late DateTime now;
  late TutorialController t;
  late int advanced;

  setUp(() {
    now = DateTime(2026);
    advanced = 0;
    t = TutorialController(
      _tutorial,
      clock: () => now,
      onAdvance: () {
        advanced++;
      },
    );
  });

  void feedFor(Duration d, TutorialSignals s) {
    t.feed(s);
    now = now.add(d);
    t.feed(s);
  }

  test('starts at the first step', () {
    expect(t.index, 0);
    expect(t.step.text, 'Luruskan HP');
    expect(t.finished, isFalse);
  });

  test('an automatic check must hold before the step completes', () {
    feedFor(
      const Duration(milliseconds: 300),
      const TutorialSignals(level: true),
    );
    expect(t.index, 0);
    expect(t.holding, isTrue);

    feedFor(
      const Duration(milliseconds: 600),
      const TutorialSignals(level: true),
    );
    expect(t.index, 1);
    expect(advanced, 1);
  });

  test('losing the condition restarts the hold', () {
    feedFor(
      const Duration(milliseconds: 600),
      const TutorialSignals(level: true),
    );
    t.feed(const TutorialSignals());
    expect(t.holding, isFalse);
    feedFor(
      const Duration(milliseconds: 600),
      const TutorialSignals(level: true),
    );

    expect(t.index, 0);
  });

  test('manual steps ignore signals and wait for confirm', () {
    feedFor(const Duration(seconds: 1), const TutorialSignals(level: true));
    feedFor(const Duration(seconds: 2), const TutorialSignals(level: true));
    expect(t.index, 1);
    expect(t.step.isManual, isTrue);

    t.confirm();
    expect(t.index, 2);
  });

  test('confirm does nothing on an automatic step', () {
    t.confirm();
    expect(t.index, 0);
  });

  test('object check needs the aimed object to be aligned', () {
    t
      ..skip()
      ..skip();
    feedFor(
      const Duration(seconds: 1),
      const TutorialSignals(aim: AimSubject.face, aimAligned: true),
    );
    expect(t.index, 2);

    feedFor(
      const Duration(seconds: 1),
      const TutorialSignals(aim: AimSubject.object, aimAligned: true),
    );
    expect(t.index, 3);
  });

  test('the photo step finishes the tutorial', () {
    t
      ..skip()
      ..skip()
      ..skip();
    expect(t.step.check, TutorialCheck.photo);

    t.photoTaken();
    expect(t.finished, isTrue);
    expect(t.progress, 1);
  });

  test('photos before the last step do not skip ahead', () {
    t.photoTaken();
    expect(t.index, 0);
  });

  test('progress grows with each step', () {
    expect(t.progress, 0);
    t.skip();
    expect(t.progress, closeTo(0.25, 1e-9));
  });

  group('checks', () {
    final cases = <TutorialCheck, TutorialSignals>{
      TutorialCheck.level: const TutorialSignals(level: true),
      TutorialCheck.face: const TutorialSignals(faceVisible: true),
      TutorialCheck.faceOnThirds: const TutorialSignals(
        aim: AimSubject.face,
        aimAligned: true,
      ),
      TutorialCheck.objectTapped: const TutorialSignals(aim: AimSubject.object),
      TutorialCheck.objectOnThirds: const TutorialSignals(
        aim: AimSubject.object,
        aimAligned: true,
      ),
      TutorialCheck.horizonOnThirds: const TutorialSignals(
        aim: AimSubject.horizon,
        aimAligned: true,
      ),
    };

    for (final MapEntry(key: check, value: signals) in cases.entries) {
      test('${check.name} is met by its signal and not by nothing', () {
        expect(check.isMetBy(signals), isTrue);
        expect(check.isMetBy(const TutorialSignals()), isFalse);
      });
    }

    test('manual and photo are never met by signals', () {
      const all = TutorialSignals(
        level: true,
        faceVisible: true,
        aim: AimSubject.object,
        aimAligned: true,
      );
      expect(TutorialCheck.manual.isMetBy(all), isFalse);
      expect(TutorialCheck.photo.isMetBy(all), isFalse);
    });
  });

  test(
    'a detected object counts for the on-thirds step but not for tapping',
    () {
      const detected = TutorialSignals(
        aim: AimSubject.detected,
        aimAligned: true,
      );
      expect(TutorialCheck.objectOnThirds.isMetBy(detected), isTrue);
      expect(TutorialCheck.objectTapped.isMetBy(detected), isFalse);
    },
  );
}
