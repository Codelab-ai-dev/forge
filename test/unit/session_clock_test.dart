import 'package:flutter_test/flutter_test.dart';
import 'package:forge/features/workout_session/domain/session_clock.dart';
import 'package:forge/shared/models/enums.dart';

void main() {
  final t0 = DateTime.utc(2026, 10, 22, 18);

  group('elapsedSeconds', () {
    test('excludes paused time and freezes while paused', () {
      final now = t0.add(const Duration(minutes: 10));
      expect(elapsedSeconds(startedAt: t0, now: now), 600);
      expect(
          elapsedSeconds(startedAt: t0, now: now, pausedTotalSeconds: 120),
          480);
      expect(
          elapsedSeconds(
              startedAt: t0,
              now: now,
              pausedAt: t0.add(const Duration(minutes: 4))),
          240);
    });

    test('never goes negative', () {
      expect(elapsedSeconds(startedAt: t0, now: t0, pausedTotalSeconds: 5), 0);
    });
  });

  group('restRemainingSeconds', () {
    test('rounds up and stops at zero', () {
      final ends = t0.add(const Duration(seconds: 90));
      expect(restRemainingSeconds(now: t0, endsAt: ends), 90);
      expect(
          restRemainingSeconds(
              now: t0.add(const Duration(milliseconds: 89500)), endsAt: ends),
          1);
      expect(
          restRemainingSeconds(
              now: t0.add(const Duration(minutes: 5)), endsAt: ends),
          0);
    });

    test('paused rest reports the frozen value; none when idle', () {
      expect(restRemainingSeconds(now: t0, pausedRemaining: 42), 42);
      expect(restRemainingSeconds(now: t0), isNull);
    });
  });

  test('formatClock', () {
    expect(formatClock(5), '0:05');
    expect(formatClock(150), '2:30');
    expect(formatClock(3723), '1:02:03');
  });

  group('IntervalPlan', () {
    // Week 5: 5 min warm-up, 6 × (1 min jog + 2 min walk), 5 min cool-down.
    final plan = IntervalPlan.tryBuild(
      warmupMinutes: 5,
      repeats: 6,
      workSeconds: 60,
      recoverySeconds: 120,
      cooldownMinutes: 5,
    )!;

    test('matches the prescribed total of 28 minutes', () {
      expect(plan.totalSeconds, 28 * 60);
      expect(plan.steps, hasLength(14));
      expect(plan.rounds, 6);
    });

    test('locates the running step and its remaining time', () {
      expect(plan.at(0)!.step.kind, IntervalKind.warmup);
      final firstWork = plan.at(300)!;
      expect(firstWork.step.kind, IntervalKind.work);
      expect(firstWork.step.round, 1);
      expect(firstWork.remainingSeconds, 60);
      final recovery = plan.at(300 + 60 + 30)!;
      expect(recovery.step.kind, IntervalKind.recovery);
      expect(recovery.remainingSeconds, 90);
      expect(plan.at(28 * 60 - 1)!.step.kind, IntervalKind.cooldown);
      expect(plan.at(28 * 60), isNull);
    });

    test('needs repeats and a work duration', () {
      expect(IntervalPlan.tryBuild(warmupMinutes: 5), isNull);
      expect(IntervalPlan.tryBuild(repeats: 4), isNull);
    });
  });
}
