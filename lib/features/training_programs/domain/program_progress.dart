import '../../../core/utils/local_date.dart';
import '../../../shared/models/enums.dart';
import 'schedule.dart';

class PhaseSpan {
  const PhaseSpan({
    required this.number,
    required this.name,
    required this.startWeek,
    required this.endWeek,
  });

  final int number;
  final String name;
  final int startWeek;
  final int endWeek;
}

class ScheduleItem {
  const ScheduleItem({
    required this.id,
    required this.date,
    required this.status,
    required this.name,
    required this.weekNumber,
  });

  final String id;
  final LocalDate date;
  final ScheduledStatus status;
  final String name;
  final int weekNumber;
}

enum ProgramTimeline { notStarted, running, finished }

class ProgramProgress {
  const ProgramProgress({
    required this.timeline,
    required this.currentWeek,
    required this.durationWeeks,
    required this.phase,
    required this.daysUntilStart,
    required this.elapsedFraction,
    required this.completedSessions,
    required this.totalSessions,
    required this.nextSession,
  });

  final ProgramTimeline timeline;

  /// 1-based week, or null before the start / after the end.
  final int? currentWeek;
  final int durationWeeks;
  final PhaseSpan? phase;
  final int daysUntilStart;

  /// Calendar time elapsed, 0..1.
  final double elapsedFraction;
  final int completedSessions;
  final int totalSessions;
  final ScheduleItem? nextSession;

  int get weeksRemaining => switch (timeline) {
        ProgramTimeline.notStarted => durationWeeks,
        ProgramTimeline.running => durationWeeks - currentWeek!,
        ProgramTimeline.finished => 0,
      };
}

class ProgramProgressCalculator {
  const ProgramProgressCalculator();

  ProgramProgress compute({
    required LocalDate start,
    required int durationWeeks,
    required List<PhaseSpan> phases,
    required List<ScheduleItem> schedule,
    required LocalDate today,
  }) {
    final totalDays = durationWeeks * 7;
    final elapsedDays = start.daysUntil(today);
    final week = ScheduleGenerator.weekOf(start, durationWeeks, today);
    final timeline = elapsedDays < 0
        ? ProgramTimeline.notStarted
        : week == null
            ? ProgramTimeline.finished
            : ProgramTimeline.running;

    PhaseSpan? phase;
    if (week != null) {
      for (final p in phases) {
        if (week >= p.startWeek && week <= p.endWeek) phase = p;
      }
    }

    ScheduleItem? next;
    for (final s in schedule) {
      final open = s.status == ScheduledStatus.scheduled ||
          s.status == ScheduledStatus.inProgress;
      if (open && !s.date.isBefore(today)) {
        if (next == null || s.date.isBefore(next.date)) next = s;
      }
    }

    return ProgramProgress(
      timeline: timeline,
      currentWeek: week,
      durationWeeks: durationWeeks,
      phase: phase,
      daysUntilStart: elapsedDays < 0 ? -elapsedDays : 0,
      elapsedFraction: (elapsedDays / totalDays).clamp(0.0, 1.0),
      completedSessions:
          schedule.where((s) => s.status == ScheduledStatus.completed).length,
      totalSessions: schedule.length,
      nextSession: next,
    );
  }
}
