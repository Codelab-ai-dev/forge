// Drift column checks reference their own getter by design.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import '../../../shared/models/enums.dart';
import '../converters.dart';
import 'athletes.dart';
import 'common.dart';
import 'exercises.dart';
import 'programs.dart';

/// A performed (or in-progress) workout. Everything needed to read it later is
/// copied here, so editing or deleting templates never changes history.
@TableIndex(name: 'workout_sessions_by_date', columns: {#athleteId, #performedOn})
@TableIndex(name: 'workout_sessions_by_status', columns: {#status})
class WorkoutSessions extends Table with IdColumn, Timestamps, Editable {
  TextColumn get athleteId =>
      text().references(Athletes, #id, onDelete: KeyAction.restrict)();
  TextColumn get scheduledWorkoutId => text()
      .nullable()
      .references(ScheduledWorkouts, #id, onDelete: KeyAction.setNull)();
  TextColumn get programId => text()
      .nullable()
      .references(TrainingPrograms, #id, onDelete: KeyAction.setNull)();
  TextColumn get nameSnapshot => text()();
  TextColumn get sessionType => textEnum<SessionType>()();
  IntColumn get weekNumber => integer().nullable()();
  TextColumn get performedOn => text().map(const LocalDateConverter())();
  TextColumn get status => textEnum<WorkoutSessionStatus>()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();

  /// Set while paused; elapsed time excludes paused intervals.
  DateTimeColumn get pausedAt => dateTime().nullable()();
  IntColumn get pausedTotalSeconds =>
      integer().withDefault(const Constant(0))();

  /// Persisted rest timer: the end instant is the source of truth, so the
  /// remaining time can be recomputed after the app is killed.
  DateTimeColumn get restEndsAt => dateTime().nullable()();
  IntColumn get restPausedRemainingSeconds => integer().nullable()();
  TextColumn get notes => text().nullable()();
}

@TableIndex(
    name: 'session_exercises_by_session', columns: {#sessionId, #sortOrder})
class WorkoutSessionExercises extends Table with IdColumn, Timestamps {
  TextColumn get sessionId => text()
      .references(WorkoutSessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId =>
      text().references(Exercises, #id, onDelete: KeyAction.restrict)();

  /// Exercise originally prescribed when this one is a substitution.
  TextColumn get substitutedExerciseId => text()
      .nullable()
      .references(Exercises, #id, onDelete: KeyAction.restrict)();
  TextColumn get nameSnapshot => text()();
  TextColumn get loadType => textEnum<LoadType>()();
  BoolColumn get isUnilateral =>
      boolean().withDefault(const Constant(false))();
  TextColumn get role => textEnum<PrescriptionRole>().nullable()();
  IntColumn get sortOrder => integer()();
  IntColumn get targetSets => integer().nullable()();
  IntColumn get targetRepsMin => integer().nullable()();
  IntColumn get targetRepsMax => integer().nullable()();
  IntColumn get targetRirMin => integer().nullable()();
  IntColumn get targetRirMax => integer().nullable()();
  IntColumn get targetRestSeconds => integer().nullable()();
  TextColumn get notes => text().nullable()();
}

@TableIndex(name: 'workout_sets_by_exercise', columns: {#sessionExerciseId, #setNumber})
class WorkoutSets extends Table with IdColumn, Timestamps, Editable {
  TextColumn get sessionExerciseId => text().references(WorkoutSessionExercises,
      #id, onDelete: KeyAction.cascade)();
  IntColumn get setNumber => integer()();
  TextColumn get setType => textEnum<SetType>()();
  TextColumn get status => textEnum<SetStatus>()();

  /// Load in [unit] as entered; interpretation depends on the exercise's
  /// load type (total, per dumbbell, assistance…).
  RealColumn get weight => real().nullable()();
  TextColumn get unit => textEnum<WeightUnit>()();
  IntColumn get targetReps => integer().nullable()();
  IntColumn get reps => integer().nullable().check(reps.isBiggerOrEqualValue(0))();
  IntColumn get durationSeconds => integer().nullable()();
  IntColumn get distanceMeters => integer().nullable()();

  /// True when load and reps refer to each side of a unilateral exercise.
  BoolColumn get perSide => boolean().withDefault(const Constant(false))();
  IntColumn get rir =>
      integer().nullable().check(rir.isBetweenValues(0, 10))();
  RealColumn get rpe => real().nullable().check(rpe.isBetweenValues(1, 10))();
  IntColumn get restTargetSeconds => integer().nullable()();
  IntColumn get restActualSeconds => integer().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  TextColumn get notes => text().nullable()();
}

@TableIndex(
    name: 'personal_records_by_exercise', columns: {#athleteId, #exerciseId})
class PersonalRecords extends Table with IdColumn {
  TextColumn get athleteId =>
      text().references(Athletes, #id, onDelete: KeyAction.restrict)();
  TextColumn get exerciseId =>
      text().references(Exercises, #id, onDelete: KeyAction.restrict)();
  TextColumn get recordType => textEnum<PersonalRecordType>()();
  RealColumn get value => real()();
  RealColumn get weight => real().nullable()();
  IntColumn get reps => integer().nullable()();
  TextColumn get unit => textEnum<WeightUnit>()();
  TextColumn get workoutSetId => text()
      .nullable()
      .references(WorkoutSets, #id, onDelete: KeyAction.setNull)();
  DateTimeColumn get achievedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime().clientDefault(nowUtc)();
}

@TableIndex(
    name: 'recommendations_by_exercise', columns: {#athleteId, #exerciseId})
class ProgressionRecommendations extends Table with IdColumn {
  TextColumn get athleteId =>
      text().references(Athletes, #id, onDelete: KeyAction.restrict)();
  TextColumn get exerciseId =>
      text().references(Exercises, #id, onDelete: KeyAction.restrict)();
  TextColumn get basedOnSessionId => text()
      .nullable()
      .references(WorkoutSessions, #id, onDelete: KeyAction.setNull)();
  TextColumn get kind => textEnum<RecommendationKind>()();
  RealColumn get currentWeight => real().nullable()();
  RealColumn get proposedWeight => real().nullable()();
  IntColumn get proposedSets => integer().nullable()();
  TextColumn get unit => textEnum<WeightUnit>()();

  /// Human-readable reasons, one per rule that fired.
  TextColumn get explanation =>
      text().map(const StringListConverter())();
  TextColumn get status => textEnum<RecommendationStatus>()();
  DateTimeColumn get createdAt => dateTime().clientDefault(nowUtc)();
  DateTimeColumn get decidedAt => dateTime().nullable()();
}
