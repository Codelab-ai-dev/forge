import '../../../core/utils/local_date.dart';

/// Minimal template data needed to place sessions on the calendar.
class TemplateSlot {
  const TemplateSlot({
    required this.templateId,
    required this.weekday,
    this.isLegDemanding = false,
    this.fromWeek,
    this.toWeek,
  });

  final String templateId;

  /// ISO weekday 1 (Monday) … 7 (Sunday).
  final int weekday;
  final bool isLegDemanding;
  final int? fromWeek;
  final int? toWeek;
}

class ScheduledSlot {
  const ScheduledSlot({
    required this.templateId,
    required this.weekNumber,
    required this.date,
  });

  final String templateId;
  final int weekNumber;
  final LocalDate date;

  @override
  String toString() => 'W$weekNumber $templateId $date';
}

/// Places template sessions on dates.
///
/// Program week n is the 7-day block starting at `start + 7·(n-1)`. Each
/// template falls on the first day of that block matching its weekday. This
/// makes a mid-week start yield complete weeks, and no session is ever
/// scheduled before the start date.
class ScheduleGenerator {
  const ScheduleGenerator();

  List<ScheduledSlot> generate({
    required LocalDate start,
    required int durationWeeks,
    required List<TemplateSlot> templates,
  }) {
    final result = <ScheduledSlot>[];
    for (var week = 1; week <= durationWeeks; week++) {
      final blockStart = start.addDays(7 * (week - 1));
      for (final t in templates) {
        if (t.fromWeek != null && week < t.fromWeek!) continue;
        if (t.toWeek != null && week > t.toWeek!) continue;
        final offset = (t.weekday - blockStart.weekday + 7) % 7;
        result.add(ScheduledSlot(
          templateId: t.templateId,
          weekNumber: week,
          date: blockStart.addDays(offset),
        ));
      }
    }
    result.sort((a, b) => a.date.compareTo(b.date));
    return result;
  }

  /// Program week containing [date], or null outside the program.
  static int? weekOf(LocalDate start, int durationWeeks, LocalDate date) {
    final days = start.daysUntil(date);
    if (days < 0) return null;
    final week = days ~/ 7 + 1;
    return week > durationWeeks ? null : week;
  }
}

class LegSpacingConflict {
  const LegSpacingConflict(this.first, this.second);
  final String first;
  final String second;
}

/// Demanding lower-body sessions need at least one day between them.
class LegSpacingValidator {
  const LegSpacingValidator();

  /// Conflicts in a weekly layout; weekdays wrap (Sunday→Monday is adjacent).
  List<LegSpacingConflict> validateWeekly(List<TemplateSlot> templates) {
    final legs = templates.where((t) => t.isLegDemanding).toList();
    final conflicts = <LegSpacingConflict>[];
    for (var i = 0; i < legs.length; i++) {
      for (var j = i + 1; j < legs.length; j++) {
        final diff = (legs[i].weekday - legs[j].weekday).abs();
        final circular = diff > 3 ? 7 - diff : diff;
        if (circular <= 1) {
          conflicts.add(
              LegSpacingConflict(legs[i].templateId, legs[j].templateId));
        }
      }
    }
    return conflicts;
  }

  /// Whether placing a demanding leg session on [date] collides with any of
  /// [otherLegDates] (same or adjacent day).
  bool conflictsOnDate(LocalDate date, Iterable<LocalDate> otherLegDates) =>
      otherLegDates.any((d) => date.daysUntil(d).abs() <= 1);
}
