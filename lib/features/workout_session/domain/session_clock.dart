import '../../../shared/models/enums.dart';

/// Time arithmetic for live sessions. Persisted instants are the source of
/// truth; everything on screen is recomputed from them and `now`, so timers
/// survive the app being killed.

/// Seconds of activity since [startedAt], excluding paused intervals.
int elapsedSeconds({
  required DateTime startedAt,
  required DateTime now,
  DateTime? pausedAt,
  int pausedTotalSeconds = 0,
}) {
  final end = pausedAt ?? now;
  final seconds = end.difference(startedAt).inSeconds - pausedTotalSeconds;
  return seconds < 0 ? 0 : seconds;
}

/// Remaining rest in whole seconds (rounded up), or null when no rest runs.
/// A paused rest reports its frozen remainder.
int? restRemainingSeconds({
  required DateTime now,
  DateTime? endsAt,
  int? pausedRemaining,
}) {
  if (pausedRemaining != null) return pausedRemaining;
  if (endsAt == null) return null;
  final ms = endsAt.difference(now).inMilliseconds;
  return ms <= 0 ? 0 : (ms / 1000).ceil();
}

/// "1:05", "12:00", "1:02:03".
String formatClock(int seconds) {
  final h = seconds ~/ 3600, m = (seconds % 3600) ~/ 60, s = seconds % 60;
  final ss = s.toString().padLeft(2, '0');
  if (h > 0) return '$h:${m.toString().padLeft(2, '0')}:$ss';
  return '$m:$ss';
}

class IntervalStep {
  const IntervalStep(this.kind, this.seconds, {this.round});

  final IntervalKind kind;
  final int seconds;

  /// 1-based round for work and recovery steps.
  final int? round;
}

class IntervalPosition {
  const IntervalPosition({
    required this.index,
    required this.step,
    required this.remainingSeconds,
  });

  final int index;
  final IntervalStep step;
  final int remainingSeconds;
}

/// Warm-up, `repeats × (work + recovery)` and cool-down laid out in order,
/// e.g. "6 × (1 min trote + 2 min caminata)" with 5 min on each side.
class IntervalPlan {
  const IntervalPlan(this.steps, this.rounds);

  /// Null unless the block prescribes repeats with a work duration.
  static IntervalPlan? tryBuild({
    int? warmupMinutes,
    int? repeats,
    int? workSeconds,
    int? recoverySeconds,
    int? cooldownMinutes,
  }) {
    if (repeats == null || repeats < 1 || workSeconds == null) return null;
    return IntervalPlan([
      if ((warmupMinutes ?? 0) > 0)
        IntervalStep(IntervalKind.warmup, warmupMinutes! * 60),
      for (var r = 1; r <= repeats; r++) ...[
        IntervalStep(IntervalKind.work, workSeconds, round: r),
        if ((recoverySeconds ?? 0) > 0)
          IntervalStep(IntervalKind.recovery, recoverySeconds!, round: r),
      ],
      if ((cooldownMinutes ?? 0) > 0)
        IntervalStep(IntervalKind.cooldown, cooldownMinutes! * 60),
    ], repeats);
  }

  final List<IntervalStep> steps;
  final int rounds;

  int get totalSeconds => steps.fold(0, (sum, s) => sum + s.seconds);

  /// Step running after [elapsed] seconds; null once the plan is over.
  IntervalPosition? at(int elapsed) {
    var start = 0;
    for (final (i, step) in steps.indexed) {
      final end = start + step.seconds;
      if (elapsed < end) {
        return IntervalPosition(
            index: i, step: step, remainingSeconds: end - elapsed);
      }
      start = end;
    }
    return null;
  }
}
