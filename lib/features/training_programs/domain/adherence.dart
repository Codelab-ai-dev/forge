import '../../../core/utils/local_date.dart';
import '../../../shared/models/enums.dart';

class AdherenceEntry {
  const AdherenceEntry({
    required this.date,
    required this.status,
    this.rescheduled = false,
  });

  final LocalDate date;
  final ScheduledStatus status;
  final bool rescheduled;
}

class AdherenceSummary {
  const AdherenceSummary({
    required this.due,
    required this.completed,
    required this.partial,
    required this.skipped,
    required this.rescheduled,
    required this.pending,
  });

  /// Scheduled sessions whose date is on or before the reference date.
  final int due;
  final int completed;
  final int partial;
  final int skipped;
  final int rescheduled;

  /// Due sessions still without an outcome (scheduled or in progress).
  final int pending;

  /// completed / due × 100; null when nothing is due yet.
  double? get percent => due == 0 ? null : completed / due * 100;
}

/// Adherence = completed scheduled sessions / scheduled sessions × 100,
/// counting only sessions due on or before [asOf]. Sessions dated before the
/// program start never exist, so a mid-week start is handled naturally.
class AdherenceCalculator {
  const AdherenceCalculator();

  AdherenceSummary summarize(Iterable<AdherenceEntry> entries, LocalDate asOf) {
    var due = 0, completed = 0, partial = 0, skipped = 0;
    var rescheduled = 0, pending = 0;
    for (final e in entries) {
      if (e.date.isAfter(asOf)) continue;
      due++;
      if (e.rescheduled) rescheduled++;
      switch (e.status) {
        case ScheduledStatus.completed:
          completed++;
        case ScheduledStatus.partial:
          partial++;
        case ScheduledStatus.skipped:
          skipped++;
        case ScheduledStatus.scheduled:
        case ScheduledStatus.inProgress:
          pending++;
      }
    }
    return AdherenceSummary(
      due: due,
      completed: completed,
      partial: partial,
      skipped: skipped,
      rescheduled: rescheduled,
      pending: pending,
    );
  }
}
