import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/features/ads/domain/interstitial_policy.dart';

void main() {
  late InterstitialPolicy policy;
  final now = DateTime.utc(2026, 12, 6);

  setUp(() => policy = InterstitialPolicy());

  bool start({bool rest = false}) => policy.onTimerChanged(
    wasRunning: false,
    running: true,
    wasResting: rest,
    resting: rest,
    naturallyCompleted: false,
    foreground: false,
  );

  bool end({
    bool rest = false,
    bool natural = true,
    bool foreground = true,
    bool pomodoro = false,
  }) => policy.onTimerChanged(
    wasRunning: true,
    running: false,
    wasResting: rest,
    resting: pomodoro,
    naturallyCompleted: natural,
    foreground: foreground,
  );

  test(
    'restored sessions, manual stops, break and background do not count',
    () {
      expect(end(), isFalse);
      start();
      expect(end(natural: false), isFalse);
      start(rest: true);
      expect(end(rest: true), isFalse);
      start();
      expect(end(foreground: false), isFalse);
      expect(policy.canShow(now, null), isFalse);
    },
  );

  test(
    'three natural completions, including the start of a Pomodoro break',
    () {
      for (var i = 0; i < 3; i++) {
        expect(start(), isFalse);
        expect(end(pomodoro: true), isTrue);
      }
      expect(policy.canShow(now, null), isTrue);
      policy.markAttempt();
      expect(policy.canShow(now, null), isFalse);
    },
  );

  test(
    'cooldown uses the last persisted attempt and includes the boundary',
    () {
      for (var i = 0; i < 3; i++) {
        start();
        end();
      }
      expect(policy.canShow(now, now), isFalse);
      expect(policy.canShow(now, now.add(const Duration(minutes: 1))), isFalse);
      expect(
        policy.canShow(now, now.subtract(const Duration(minutes: 29))),
        isFalse,
      );
      expect(
        policy.canShow(now, now.subtract(const Duration(minutes: 30))),
        isTrue,
      );
    },
  );
}
