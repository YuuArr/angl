import 'package:angl/features/self_shoot/self_shoot_controller.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<String> spoken;
  late int bursts;

  SelfShootController make({String? result = 'Foto tersimpan'}) {
    spoken = [];
    bursts = 0;
    return SelfShootController(
      takeBurst: () async {
        bursts++;
        return result;
      },
      speak: (text, {urgent = false}) => spoken.add(text),
    );
  }

  test('without waiting for a pose, counts down then shoots', () {
    fakeAsync((async) {
      final c = make()
        ..waitForPose = false
        ..timerSeconds = 3;

      c.start();
      expect(c.phase, SelfShootPhase.countdown);
      expect(c.secondsLeft, 3);

      async.elapse(const Duration(seconds: 1));
      expect(c.secondsLeft, 2);
      async.elapse(const Duration(seconds: 2));
      async.flushMicrotasks();

      expect(bursts, 1);
      expect(c.phase, SelfShootPhase.idle);
      expect(spoken, ['Tiga', 'Dua', 'Satu', 'Foto tersimpan']);
    });
  });

  test('waiting for a pose does nothing until the pose matches', () {
    fakeAsync((async) {
      final c = make()
        ..waitForPose = true
        ..timerSeconds = 3;

      c.start();
      async.elapse(const Duration(seconds: 10));
      expect(c.phase, SelfShootPhase.waitingForPose);
      expect(bursts, 0);

      c.onPoseMatched();
      expect(c.phase, SelfShootPhase.countdown);
      async.elapse(const Duration(seconds: 3));
      async.flushMicrotasks();

      expect(bursts, 1);
    });
  });

  test('a pose match while idle is ignored', () {
    fakeAsync((async) {
      final c = make()..onPoseMatched();
      async.elapse(const Duration(seconds: 10));

      expect(c.phase, SelfShootPhase.idle);
      expect(bursts, 0);
    });
  });

  test('cancel during the countdown stops the shot', () {
    fakeAsync((async) {
      final c = make()
        ..waitForPose = false
        ..timerSeconds = 5;

      c.start();
      async.elapse(const Duration(seconds: 2));
      c.cancel();
      async.elapse(const Duration(seconds: 10));

      expect(c.phase, SelfShootPhase.idle);
      expect(bursts, 0);
    });
  });

  test('starting again while busy is ignored', () {
    fakeAsync((async) {
      final c = make()
        ..waitForPose = false
        ..timerSeconds = 3;

      c.start();
      async.elapse(const Duration(seconds: 1));
      c.start();
      async.elapse(const Duration(seconds: 5));
      async.flushMicrotasks();

      expect(bursts, 1);
    });
  });

  test('numbers above three are spoken as digits', () {
    fakeAsync((async) {
      final c = make()
        ..waitForPose = false
        ..timerSeconds = 5;

      c.start();
      async.elapse(const Duration(seconds: 5));
      async.flushMicrotasks();

      expect(spoken.take(5), ['5', '4', 'Tiga', 'Dua', 'Satu']);
    });
  });
}
