import 'package:angl/features/self_shoot/speech_throttle.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t0 = DateTime(2026, 1, 1, 12);
  DateTime at(int ms) => t0.add(Duration(milliseconds: ms));

  SpeechThrottle make() => SpeechThrottle(
    minGap: const Duration(milliseconds: 2500),
    repeatAfter: const Duration(seconds: 5),
  );

  test('speaks the first hint right away', () {
    expect(make().shouldSpeak('Angkat lengan kiri', t0), isTrue);
  });

  test('waits for the minimum gap before a new hint', () {
    final s = make()..shouldSpeak('Angkat lengan kiri', t0);

    expect(s.shouldSpeak('Tekuk lutut kanan', at(1000)), isFalse);
    expect(s.shouldSpeak('Tekuk lutut kanan', at(2600)), isTrue);
  });

  test('repeats the same hint only after a longer pause', () {
    final s = make()..shouldSpeak('Angkat lengan kiri', t0);

    expect(s.shouldSpeak('Angkat lengan kiri', at(3000)), isFalse);
    expect(s.shouldSpeak('Angkat lengan kiri', at(5100)), isTrue);
  });

  test('urgent speech always goes through and resets the timer', () {
    final s = make()..shouldSpeak('Angkat lengan kiri', t0);

    expect(s.shouldSpeak('Tiga', at(100), urgent: true), isTrue);
    expect(s.shouldSpeak('Tekuk lutut kanan', at(1000)), isFalse);
  });
}
