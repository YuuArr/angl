import 'package:angl/features/pose/auto_shutter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t0 = DateTime(2026, 1, 1, 12);
  Duration ms(int v) => Duration(milliseconds: v);

  AutoShutter make() =>
      AutoShutter(threshold: 90, hold: ms(800), cooldown: ms(3000));

  test('does not fire on a single good frame', () {
    expect(make().update(95, t0), isFalse);
  });

  test('fires once the score stays above the threshold for the hold time', () {
    final s = make();
    s.update(95, t0);
    expect(s.update(96, t0.add(ms(500))), isFalse);
    expect(s.update(97, t0.add(ms(800))), isTrue);
  });

  test('a drop below the threshold restarts the hold', () {
    final s = make();
    s.update(95, t0);
    s.update(70, t0.add(ms(400)));
    s.update(95, t0.add(ms(500)));

    expect(s.update(95, t0.add(ms(900))), isFalse);
    expect(s.update(95, t0.add(ms(1300))), isTrue);
  });

  test('a missing score counts as a drop', () {
    final s = make();
    s.update(95, t0);
    s.update(null, t0.add(ms(400)));

    expect(s.update(95, t0.add(ms(800))), isFalse);
  });

  test('waits for the cooldown before firing again', () {
    final s = make();
    s.update(95, t0);
    expect(s.update(95, t0.add(ms(800))), isTrue);

    expect(s.update(95, t0.add(ms(2000))), isFalse);
    expect(s.update(95, t0.add(ms(3800))), isFalse);
    expect(s.update(95, t0.add(ms(4600))), isTrue);
  });

  test('progress grows from 0 to 1 during the hold', () {
    final s = make();
    expect(s.progress, 0);
    s.update(95, t0);
    s.update(95, t0.add(ms(400)));

    expect(s.progress, closeTo(0.5, 0.001));
  });
}
