/// Splits a weekly cardio target across sessions.
///
/// The fixed session (Saturday) keeps its own planned minutes; the remainder
/// is shared as evenly as possible among the flexible sessions (Tuesday,
/// Friday), the extra minute going to the earliest one.
class CardioDistribution {
  const CardioDistribution();

  List<int> splitRemainder({
    required int weeklyTargetMinutes,
    required int fixedSessionMinutes,
    required int flexibleSessions,
  }) {
    if (flexibleSessions <= 0) return const [];
    final remainder = weeklyTargetMinutes - fixedSessionMinutes;
    if (remainder <= 0) return List.filled(flexibleSessions, 0);
    final base = remainder ~/ flexibleSessions;
    final extra = remainder % flexibleSessions;
    return [
      for (var i = 0; i < flexibleSessions; i++) base + (i < extra ? 1 : 0),
    ];
  }

  /// Total minutes of an interval block including warm-up and cool-down.
  int intervalBlockMinutes({
    required int repeats,
    required int workSeconds,
    required int recoverySeconds,
    int warmupMinutes = 0,
    int cooldownMinutes = 0,
  }) {
    final blockSeconds = repeats * (workSeconds + recoverySeconds);
    return warmupMinutes + cooldownMinutes + (blockSeconds / 60).ceil();
  }
}
