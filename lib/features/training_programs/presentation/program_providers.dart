import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/local_date.dart';
import '../domain/adherence.dart';
import '../domain/program_progress.dart';
import '../domain/session_plan.dart';

/// Everything the dashboard and the training tab need about the active
/// program, recomputed whenever its schedule changes.
class ActiveProgramState {
  const ActiveProgramState({
    required this.program,
    required this.phases,
    required this.schedule,
    required this.progress,
    required this.today,
  });

  final TrainingProgram program;
  final List<TrainingPhase> phases;
  final List<ScheduledWorkout> schedule;
  final ProgramProgress progress;
  final LocalDate today;

  List<ScheduledWorkout> week(int weekNumber) =>
      schedule.where((s) => s.weekNumber == weekNumber).toList();

  List<ScheduledWorkout> on(LocalDate date) =>
      schedule.where((s) => s.scheduledDate == date).toList();

  /// Adherence of the program week containing [today].
  AdherenceSummary currentWeekAdherence() {
    final w = progress.currentWeek;
    return const AdherenceCalculator().summarize(
      [
        for (final s in schedule)
          if (w != null && s.weekNumber == w)
            AdherenceEntry(
              date: s.scheduledDate,
              status: s.status,
              rescheduled: s.scheduledDate != s.originalDate,
            ),
      ],
      today,
    );
  }

  AdherenceSummary overallAdherence() => const AdherenceCalculator().summarize(
        [
          for (final s in schedule)
            AdherenceEntry(
              date: s.scheduledDate,
              status: s.status,
              rescheduled: s.scheduledDate != s.originalDate,
            ),
        ],
        today,
      );
}

final activeProgramProvider = StreamProvider<ActiveProgramState?>((ref) async* {
  final athlete = await ref.watch(activeAthleteProvider.future);
  if (athlete == null) {
    yield null;
    return;
  }
  final repo = ref.watch(programRepositoryProvider);
  yield* repo.watchActiveProgram(athlete.id).asyncExpand((program) {
    if (program == null || program.startDate == null) {
      return Stream<ActiveProgramState?>.value(null);
    }
    return repo
        .watchSchedule(program.id, program.cycle)
        .asyncMap((schedule) async {
      final phases = await repo.phases(program.id);
      final today = LocalDate.today();
      final progress = const ProgramProgressCalculator().compute(
        start: program.startDate!,
        durationWeeks: program.durationWeeks,
        phases: [
          for (final p in phases)
            PhaseSpan(
              number: p.phaseNumber,
              name: p.name,
              startWeek: p.startWeek,
              endWeek: p.endWeek,
            ),
        ],
        schedule: [
          for (final s in schedule)
            ScheduleItem(
              id: s.id,
              date: s.scheduledDate,
              status: s.status,
              name: s.nameSnapshot,
              weekNumber: s.weekNumber,
            ),
        ],
        today: today,
      );
      return ActiveProgramState(
        program: program,
        phases: phases,
        schedule: schedule,
        progress: progress,
        today: today,
      );
    });
  });
});

/// Resolved prescription for a scheduled session.
final sessionPlanProvider =
    FutureProvider.family<SessionPlan?, String>((ref, scheduledId) async {
  final db = ref.watch(appDatabaseProvider);
  final scheduled = await (db.select(db.scheduledWorkouts)
        ..where((s) => s.id.equals(scheduledId)))
      .getSingleOrNull();
  final templateId = scheduled?.templateId;
  if (scheduled == null || templateId == null) return null;
  return ref
      .watch(programRepositoryProvider)
      .planFor(templateId, scheduled.weekNumber);
});

final programsProvider = StreamProvider<List<TrainingProgram>>((ref) async* {
  final athlete = await ref.watch(activeAthleteProvider.future);
  if (athlete == null) {
    yield const [];
    return;
  }
  yield* ref.watch(programRepositoryProvider).watchPrograms(athlete.id);
});
