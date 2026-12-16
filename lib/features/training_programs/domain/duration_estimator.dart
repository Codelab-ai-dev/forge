import 'periodization.dart';

/// Rough session length for planning, shown as "≈ N min".
///
/// Assumptions (not measurements): ~40 s of work per strength set, ~4 s per
/// rep or the prescribed hold for mobility work, 60 s rest when none is
/// prescribed, no rest after the last set, plus planned cardio minutes.
class DurationEstimator {
  const DurationEstimator();

  static const workSecondsPerSet = 40;
  static const defaultRestSeconds = 60;
  static const secondsPerMobilityRep = 4;

  int strengthMinutes(Iterable<ResolvedPrescription> items,
      {int cardioMinutes = 0}) {
    var seconds = 0;
    for (final p in items) {
      final rest = p.restSeconds ?? defaultRestSeconds;
      seconds += p.sets * workSecondsPerSet + (p.sets - 1) * rest;
    }
    return (seconds / 60).ceil() + cardioMinutes;
  }

  int mobilityMinutes(Iterable<PrescriptionTemplate> items) {
    var seconds = 0;
    for (final p in items) {
      final sides = p.perSide ? 2 : 1;
      final perSet = p.durationSeconds ??
          (p.baseRepsMax ?? p.baseRepsMin ?? 10) * secondsPerMobilityRep;
      seconds += p.baseSets * sides * perSet + 15;
    }
    return (seconds / 60).ceil();
  }
}
