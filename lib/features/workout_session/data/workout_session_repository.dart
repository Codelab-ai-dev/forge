import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/errors/forge_exception.dart';
import '../../../core/utils/local_date.dart';
import '../../../shared/models/enums.dart';
import '../../training_programs/data/program_repository.dart';
import '../domain/session_clock.dart';

/// Rest started after a set when the prescription gives none.
const defaultRestSeconds = 90;

class LiveExercise {
  const LiveExercise({
    required this.row,
    required this.sets,
    this.lastWeight,
    this.lastUnit,
  });

  final WorkoutSessionExercise row;

  /// Planned, completed and skipped sets ordered by set number.
  final List<WorkoutSet> sets;

  /// Load of the most recent completed set of this exercise in an earlier
  /// session, used to prefill the input.
  final double? lastWeight;
  final WeightUnit? lastUnit;

  List<WorkoutSet> get completed =>
      [for (final s in sets) if (s.status == SetStatus.completed) s];

  WorkoutSet? get nextPlanned =>
      sets.where((s) => s.status == SetStatus.planned).firstOrNull;

  bool get isDone => completed.isNotEmpty && nextPlanned == null;

  int get restSeconds => row.targetRestSeconds ?? defaultRestSeconds;
}

class LiveSession {
  const LiveSession({required this.session, required this.exercises});

  final WorkoutSession session;
  final List<LiveExercise> exercises;

  int get completedSets =>
      exercises.fold(0, (sum, e) => sum + e.completed.length);

  int get targetSets =>
      exercises.fold(0, (sum, e) => sum + (e.row.targetSets ?? 0));
}

/// Live training sessions: strength sets with a persisted rest timer, and a
/// pausable clock for cardio blocks. Every action is written immediately.
class WorkoutSessionRepository {
  WorkoutSessionRepository(this._db, this._programs);

  final AppDatabase _db;
  final ProgramRepository _programs;

  static const _openStatuses = [
    WorkoutSessionStatus.inProgress,
    WorkoutSessionStatus.paused,
  ];

  /// Unfinished session of [type] for a scheduled workout, if any.
  Stream<WorkoutSession?> watchOpen(String scheduledId, SessionType type) =>
      _openQuery(scheduledId, type).watchSingleOrNull();

  Future<WorkoutSession?> _open(String scheduledId, SessionType type) =>
      _openQuery(scheduledId, type).getSingleOrNull();

  SimpleSelectStatement<$WorkoutSessionsTable, WorkoutSession> _openQuery(
          String scheduledId, SessionType type) =>
      _db.select(_db.workoutSessions)
        ..where((s) =>
            s.scheduledWorkoutId.equals(scheduledId) &
            s.sessionType.equalsValue(type) &
            s.status.isInValues(_openStatuses))
        ..orderBy([(s) => OrderingTerm.desc(s.startedAt)])
        ..limit(1);

  /// Cardio already recorded for a scheduled workout.
  Stream<List<CardioSession>> watchCardioLogged(String scheduledId) =>
      (_db.select(_db.cardioSessions)
            ..where((c) => c.scheduledWorkoutId.equals(scheduledId))
            ..orderBy([(c) => OrderingTerm.asc(c.createdAt)]))
          .watch();

  /// Resumes the open strength session of [scheduledId] or starts one,
  /// snapshotting this week's prescription as planned sets.
  Future<String> startStrength(String scheduledId) => _db.transaction(() async {
        final existing = await _open(scheduledId, SessionType.strength);
        if (existing != null) return existing.id;

        final scheduled = await _scheduled(scheduledId);
        final templateId = scheduled.templateId;
        final plan = templateId == null
            ? null
            : await _programs.planFor(templateId, scheduled.weekNumber);
        if (plan == null) {
          throw const ForgeException('Session template not available');
        }
        final athlete = await _athleteForProgram(scheduled.programId);
        final now = DateTime.now().toUtc();

        final session =
            await _db.into(_db.workoutSessions).insertReturning(
                  WorkoutSessionsCompanion.insert(
                    athleteId: athlete.id,
                    scheduledWorkoutId: Value(scheduledId),
                    programId: Value(scheduled.programId),
                    nameSnapshot: scheduled.nameSnapshot,
                    sessionType: SessionType.strength,
                    weekNumber: Value(scheduled.weekNumber),
                    performedOn: LocalDate.today(),
                    status: WorkoutSessionStatus.inProgress,
                    startedAt: now,
                  ),
                );

        // Mobility items live in their own tables and are not logged here.
        final planned = [for (final e in plan.exercises) if (!e.isMobility) e];
        final unilateral = {
          for (final e in await (_db.select(_db.exercises)
                ..where(
                    (x) => x.id.isIn(planned.map((p) => p.exerciseId))))
              .get())
            e.id: e.isUnilateral,
        };

        for (final (i, e) in planned.indexed) {
          final p = e.prescription;
          final row =
              await _db.into(_db.workoutSessionExercises).insertReturning(
                    WorkoutSessionExercisesCompanion.insert(
                      sessionId: session.id,
                      exerciseId: e.exerciseId,
                      nameSnapshot: e.name,
                      loadType: e.loadType ?? LoadType.bodyweight,
                      isUnilateral: Value(unilateral[e.exerciseId] ?? false),
                      role: Value(e.role),
                      sortOrder: i,
                      targetSets: Value(p.sets),
                      targetRepsMin: Value(p.repsMin),
                      targetRepsMax: Value(p.repsMax),
                      targetRirMin: Value(p.rirMin),
                      targetRirMax: Value(p.rirMax),
                      targetRestSeconds: Value(p.restSeconds),
                      notes: Value(e.notes),
                    ),
                  );
          await _db.batch((b) => b.insertAll(_db.workoutSets, [
                for (var n = 1; n <= p.sets; n++)
                  WorkoutSetsCompanion.insert(
                    sessionExerciseId: row.id,
                    setNumber: n,
                    setType: SetType.working,
                    status: SetStatus.planned,
                    unit: athlete.preferredUnit,
                    targetReps: Value(p.repsMax ?? p.repsMin),
                    durationSeconds: Value(p.durationSeconds),
                    distanceMeters: Value(p.distanceMeters),
                    perSide: Value(p.perSide),
                    restTargetSeconds: Value(p.restSeconds),
                  ),
              ]));
        }

        await _markScheduled(
            scheduled, SessionType.strength, ScheduledStatus.inProgress);
        return session.id;
      });

  /// Resumes the open cardio clock of [scheduledId] or starts one now.
  Future<String> startCardio(String scheduledId, {required String name}) =>
      _db.transaction(() async {
        final existing = await _open(scheduledId, SessionType.conditioning);
        if (existing != null) return existing.id;

        final scheduled = await _scheduled(scheduledId);
        final athlete = await _athleteForProgram(scheduled.programId);
        final session =
            await _db.into(_db.workoutSessions).insertReturning(
                  WorkoutSessionsCompanion.insert(
                    athleteId: athlete.id,
                    scheduledWorkoutId: Value(scheduledId),
                    programId: Value(scheduled.programId),
                    nameSnapshot: name,
                    sessionType: SessionType.conditioning,
                    weekNumber: Value(scheduled.weekNumber),
                    performedOn: LocalDate.today(),
                    status: WorkoutSessionStatus.inProgress,
                    startedAt: DateTime.now().toUtc(),
                  ),
                );
        await _markScheduled(
            scheduled, SessionType.conditioning, ScheduledStatus.inProgress);
        return session.id;
      });

  Stream<WorkoutSession?> watchSession(String id) =>
      (_db.select(_db.workoutSessions)..where((s) => s.id.equals(id)))
          .watchSingleOrNull();

  Stream<LiveSession?> watchLive(String sessionId) async* {
    yield await _load(sessionId);
    yield* _db
        .tableUpdates(TableUpdateQuery.onAllTables([
          _db.workoutSessions,
          _db.workoutSessionExercises,
          _db.workoutSets,
        ]))
        .asyncMap((_) => _load(sessionId));
  }

  Future<LiveSession?> _load(String sessionId) async {
    final session = await (_db.select(_db.workoutSessions)
          ..where((s) => s.id.equals(sessionId)))
        .getSingleOrNull();
    if (session == null) return null;
    final exercises = await (_db.select(_db.workoutSessionExercises)
          ..where((e) => e.sessionId.equals(sessionId))
          ..orderBy([(e) => OrderingTerm.asc(e.sortOrder)]))
        .get();
    final sets = await (_db.select(_db.workoutSets)
          ..where((s) => s.sessionExerciseId.isIn(exercises.map((e) => e.id)))
          ..orderBy([(s) => OrderingTerm.asc(s.setNumber)]))
        .get();
    final last = await _lastWeights(
        session, exercises.map((e) => e.exerciseId).toSet());
    return LiveSession(
      session: session,
      exercises: [
        for (final e in exercises)
          LiveExercise(
            row: e,
            sets: [for (final s in sets) if (s.sessionExerciseId == e.id) s],
            lastWeight: last[e.exerciseId]?.$1,
            lastUnit: last[e.exerciseId]?.$2,
          ),
      ],
    );
  }

  Future<Map<String, (double, WeightUnit)>> _lastWeights(
      WorkoutSession current, Set<String> exerciseIds) async {
    final query = _db.select(_db.workoutSets).join([
      innerJoin(
          _db.workoutSessionExercises,
          _db.workoutSessionExercises.id
              .equalsExp(_db.workoutSets.sessionExerciseId)),
      innerJoin(_db.workoutSessions,
          _db.workoutSessions.id.equalsExp(_db.workoutSessionExercises.sessionId)),
    ])
      ..where(_db.workoutSessions.athleteId.equals(current.athleteId) &
          _db.workoutSessions.id.equals(current.id).not() &
          _db.workoutSessionExercises.exerciseId.isIn(exerciseIds) &
          _db.workoutSets.status.equalsValue(SetStatus.completed) &
          _db.workoutSets.weight.isNotNull())
      ..orderBy([OrderingTerm.desc(_db.workoutSets.completedAt)]);
    final result = <String, (double, WeightUnit)>{};
    for (final row in await query.get()) {
      final set = row.readTable(_db.workoutSets);
      result.putIfAbsent(row.readTable(_db.workoutSessionExercises).exerciseId,
          () => (set.weight!, set.unit));
    }
    return result;
  }

  /// Records the next planned set of [sessionExerciseId], or an extra set
  /// once all are done, and starts the rest. Returns when the rest ends.
  /// [unit] is the unit [weight] was entered in; the planned one if null.
  Future<DateTime> completeSet(
    String sessionExerciseId, {
    double? weight,
    WeightUnit? unit,
    int? reps,
    int? durationSeconds,
    int? distanceMeters,
  }) =>
      _db.transaction(() async {
        final exercise = await (_db.select(_db.workoutSessionExercises)
              ..where((e) => e.id.equals(sessionExerciseId)))
            .getSingle();
        final sets = await (_db.select(_db.workoutSets)
              ..where((s) => s.sessionExerciseId.equals(sessionExerciseId))
              ..orderBy([(s) => OrderingTerm.asc(s.setNumber)]))
            .get();
        final planned =
            sets.where((s) => s.status == SetStatus.planned).firstOrNull;
        final now = DateTime.now().toUtc();
        final values = WorkoutSetsCompanion(
          status: const Value(SetStatus.completed),
          weight: Value(weight),
          reps: Value(reps),
          durationSeconds: Value(durationSeconds),
          distanceMeters: Value(distanceMeters),
          completedAt: Value(now),
          updatedAt: Value(now),
        ).copyWith(unit: unit == null ? const Value.absent() : Value(unit));
        if (planned != null) {
          await (_db.update(_db.workoutSets)
                ..where((s) => s.id.equals(planned.id)))
              .write(values);
        } else {
          final extraUnit = unit ??
              sets.lastOrNull?.unit ??
              (await _athlete(
                      (await _session(exercise.sessionId)).athleteId))
                  .preferredUnit;
          await _db.into(_db.workoutSets).insert(values.copyWith(
                sessionExerciseId: Value(sessionExerciseId),
                setNumber: Value(sets.length + 1),
                setType: const Value(SetType.working),
                unit: Value(extraUnit),
                perSide: Value(sets.lastOrNull?.perSide ?? false),
                restTargetSeconds: Value(exercise.targetRestSeconds),
              ));
        }
        return _setRest(exercise.sessionId,
            exercise.targetRestSeconds ?? defaultRestSeconds, now);
      });

  /// Reverts a completed set: prescribed sets go back to planned, extra sets
  /// are removed.
  Future<void> undoSet(String setId) => _db.transaction(() async {
        final set = await (_db.select(_db.workoutSets)
              ..where((s) => s.id.equals(setId)))
            .getSingle();
        final exercise = await (_db.select(_db.workoutSessionExercises)
              ..where((e) => e.id.equals(set.sessionExerciseId)))
            .getSingle();
        if (set.setNumber > (exercise.targetSets ?? 0)) {
          await (_db.delete(_db.workoutSets)..where((s) => s.id.equals(setId)))
              .go();
        } else {
          await (_db.update(_db.workoutSets)..where((s) => s.id.equals(setId)))
              .write(WorkoutSetsCompanion(
            status: const Value(SetStatus.planned),
            weight: const Value(null),
            reps: const Value(null),
            completedAt: const Value(null),
            updatedAt: Value(DateTime.now().toUtc()),
          ));
        }
      });

  Future<DateTime> startRest(String sessionId, int seconds) =>
      _setRest(sessionId, seconds, DateTime.now().toUtc());

  /// Adds [deltaSeconds] (possibly negative) to the running or paused rest.
  /// Returns the new end while running; null if paused or finished.
  Future<DateTime?> adjustRest(String sessionId, int deltaSeconds) async {
    final s = await _session(sessionId);
    final now = DateTime.now().toUtc();
    final paused = s.restPausedRemainingSeconds;
    if (paused != null) {
      await _writeSession(
          sessionId,
          WorkoutSessionsCompanion(
            restPausedRemainingSeconds:
                Value((paused + deltaSeconds).clamp(0, 3600)),
          ));
      return null;
    }
    final remaining = restRemainingSeconds(now: now, endsAt: s.restEndsAt);
    if (remaining == null) return null;
    final next = remaining + deltaSeconds;
    if (next <= 0) {
      await clearRest(sessionId);
      return null;
    }
    return _setRest(sessionId, next, now);
  }

  /// Pauses a running rest or resumes a paused one. Returns the end instant
  /// when the rest is running afterwards.
  Future<DateTime?> toggleRestPause(String sessionId) async {
    final s = await _session(sessionId);
    final now = DateTime.now().toUtc();
    final paused = s.restPausedRemainingSeconds;
    if (paused != null) return _setRest(sessionId, paused, now);
    final remaining = restRemainingSeconds(now: now, endsAt: s.restEndsAt);
    if (remaining == null || remaining == 0) return null;
    await _writeSession(
        sessionId,
        WorkoutSessionsCompanion(
          restEndsAt: const Value(null),
          restPausedRemainingSeconds: Value(remaining),
        ));
    return null;
  }

  Future<void> clearRest(String sessionId) => _writeSession(
      sessionId,
      const WorkoutSessionsCompanion(
        restEndsAt: Value(null),
        restPausedRemainingSeconds: Value(null),
      ));

  Future<void> pause(String sessionId) async {
    final s = await _session(sessionId);
    if (s.pausedAt != null) return;
    await _writeSession(
        sessionId,
        WorkoutSessionsCompanion(
          pausedAt: Value(DateTime.now().toUtc()),
          status: const Value(WorkoutSessionStatus.paused),
        ));
  }

  Future<void> resume(String sessionId) async {
    final s = await _session(sessionId);
    final pausedAt = s.pausedAt;
    if (pausedAt == null) return;
    final now = DateTime.now().toUtc();
    await _writeSession(
        sessionId,
        WorkoutSessionsCompanion(
          pausedAt: const Value(null),
          pausedTotalSeconds: Value(
              s.pausedTotalSeconds + now.difference(pausedAt).inSeconds),
          status: const Value(WorkoutSessionStatus.inProgress),
        ));
  }

  /// Closes a strength session. Sets never done are marked skipped and make
  /// the session partial.
  Future<WorkoutSessionStatus> finishStrength(String sessionId) =>
      _db.transaction(() async {
        final s = await _session(sessionId);
        final exerciseIds = (await (_db.select(_db.workoutSessionExercises)
                  ..where((e) => e.sessionId.equals(sessionId)))
                .get())
            .map((e) => e.id);
        final skipped = await (_db.update(_db.workoutSets)
              ..where((x) =>
                  x.sessionExerciseId.isIn(exerciseIds) &
                  x.status.equalsValue(SetStatus.planned)))
            .write(const WorkoutSetsCompanion(
                status: Value(SetStatus.skipped)));
        final done = await (_db.select(_db.workoutSets)
              ..where((x) =>
                  x.sessionExerciseId.isIn(exerciseIds) &
                  x.status.equalsValue(SetStatus.completed)))
            .get();
        final status = skipped == 0 && done.isNotEmpty
            ? WorkoutSessionStatus.completed
            : WorkoutSessionStatus.partial;
        await _close(s, status);
        final scheduledId = s.scheduledWorkoutId;
        if (scheduledId != null) {
          await _markScheduled(
            await _scheduled(scheduledId),
            SessionType.strength,
            status == WorkoutSessionStatus.completed
                ? ScheduledStatus.completed
                : ScheduledStatus.partial,
          );
        }
        return status;
      });

  /// Stops a cardio clock and records the block with its active time.
  Future<void> finishCardio(
    String sessionId, {
    required CardioModality modality,
    double? distanceMeters,
    int? rpe,
  }) =>
      _db.transaction(() async {
        final s = await _session(sessionId);
        final seconds = elapsedSeconds(
          startedAt: s.startedAt,
          now: DateTime.now().toUtc(),
          pausedAt: s.pausedAt,
          pausedTotalSeconds: s.pausedTotalSeconds,
        );
        if (seconds < 1) {
          throw const ForgeException('Cardio block has no recorded time');
        }
        final scheduledId = s.scheduledWorkoutId;
        // On strength days the block belongs to that day's strength session.
        final strength = scheduledId == null
            ? null
            : await (_db.select(_db.workoutSessions)
                  ..where((w) =>
                      w.scheduledWorkoutId.equals(scheduledId) &
                      w.sessionType.equalsValue(SessionType.strength) &
                      w.status.equalsValue(WorkoutSessionStatus.cancelled).not())
                  ..orderBy([(w) => OrderingTerm.desc(w.startedAt)])
                  ..limit(1))
                .getSingleOrNull();
        await _db.into(_db.cardioSessions).insert(CardioSessionsCompanion.insert(
              athleteId: s.athleteId,
              scheduledWorkoutId: Value(scheduledId),
              workoutSessionId: Value(strength?.id),
              modality: modality,
              performedOn: s.performedOn,
              startedAt: Value(s.startedAt),
              durationSeconds: seconds,
              distanceMeters: Value(distanceMeters),
              sessionRpe: Value(rpe),
            ));
        await _close(s, WorkoutSessionStatus.completed);
        if (scheduledId != null) {
          await _markScheduled(await _scheduled(scheduledId),
              SessionType.conditioning, ScheduledStatus.completed);
        }
      });

  /// Abandons a session. Recorded sets are kept as cancelled history and the
  /// scheduled workout becomes pending again.
  Future<void> discard(String sessionId) => _db.transaction(() async {
        final s = await _session(sessionId);
        await _close(s, WorkoutSessionStatus.cancelled);
        final scheduledId = s.scheduledWorkoutId;
        if (scheduledId == null) return;
        final scheduled = await _scheduled(scheduledId);
        if (scheduled.status == ScheduledStatus.inProgress) {
          await _markScheduled(
              scheduled, s.sessionType, ScheduledStatus.scheduled);
        }
      });

  Future<void> _close(WorkoutSession s, WorkoutSessionStatus status) {
    final now = DateTime.now().toUtc();
    final pausedAt = s.pausedAt;
    return _writeSession(
        s.id,
        WorkoutSessionsCompanion(
          status: Value(status),
          endedAt: Value(now),
          pausedAt: const Value(null),
          pausedTotalSeconds: Value(s.pausedTotalSeconds +
              (pausedAt == null ? 0 : now.difference(pausedAt).inSeconds)),
          restEndsAt: const Value(null),
          restPausedRemainingSeconds: const Value(null),
        ));
  }

  Future<DateTime> _setRest(String sessionId, int seconds, DateTime now) async {
    final endsAt = now.add(Duration(seconds: seconds));
    await _writeSession(
        sessionId,
        WorkoutSessionsCompanion(
          restEndsAt: Value(endsAt),
          restPausedRemainingSeconds: const Value(null),
        ));
    return endsAt;
  }

  Future<void> _writeSession(String id, WorkoutSessionsCompanion values) =>
      (_db.update(_db.workoutSessions)..where((s) => s.id.equals(id)))
          .write(values.copyWith(updatedAt: Value(DateTime.now().toUtc())));

  /// Updates the scheduled workout only when the session is its main
  /// activity (cardio on a strength day does not complete the day).
  Future<void> _markScheduled(
      ScheduledWorkout scheduled, SessionType type, ScheduledStatus status) async {
    if (scheduled.sessionType != type) return;
    await (_db.update(_db.scheduledWorkouts)
          ..where((s) => s.id.equals(scheduled.id)))
        .write(ScheduledWorkoutsCompanion(
      status: Value(status),
      updatedAt: Value(DateTime.now().toUtc()),
    ));
  }

  Future<WorkoutSession> _session(String id) =>
      (_db.select(_db.workoutSessions)..where((s) => s.id.equals(id)))
          .getSingle();

  Future<ScheduledWorkout> _scheduled(String id) =>
      (_db.select(_db.scheduledWorkouts)..where((s) => s.id.equals(id)))
          .getSingle();

  Future<Athlete> _athlete(String id) =>
      (_db.select(_db.athletes)..where((a) => a.id.equals(id))).getSingle();

  Future<Athlete> _athleteForProgram(String programId) async {
    final program = await (_db.select(_db.trainingPrograms)
          ..where((p) => p.id.equals(programId)))
        .getSingle();
    final athleteId = program.athleteId;
    if (athleteId == null) {
      throw const ForgeException('Program has no athlete');
    }
    return _athlete(athleteId);
  }
}
