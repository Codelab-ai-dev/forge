// Drift column checks reference their own getter by design.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import '../../../shared/models/enums.dart';
import '../converters.dart';
import 'athletes.dart';
import 'common.dart';
import 'programs.dart';
import 'sessions.dart';

@TableIndex(name: 'cardio_sessions_by_date', columns: {#athleteId, #performedOn})
class CardioSessions extends Table with IdColumn, Timestamps, Editable {
  TextColumn get athleteId =>
      text().references(Athletes, #id, onDelete: KeyAction.restrict)();
  TextColumn get scheduledWorkoutId => text()
      .nullable()
      .references(ScheduledWorkouts, #id, onDelete: KeyAction.setNull)();

  /// Strength session this cardio block was done in, if any.
  TextColumn get workoutSessionId => text()
      .nullable()
      .references(WorkoutSessions, #id, onDelete: KeyAction.setNull)();
  TextColumn get modality => textEnum<CardioModality>()();
  TextColumn get modalityLabel => text().nullable()();
  TextColumn get performedOn => text().map(const LocalDateConverter())();
  DateTimeColumn get startedAt => dateTime().nullable()();
  IntColumn get durationSeconds =>
      integer().check(durationSeconds.isBiggerThanValue(0))();
  RealColumn get distanceMeters => real().nullable()();
  IntColumn get avgHeartRate =>
      integer().nullable().check(avgHeartRate.isBetweenValues(25, 250))();
  IntColumn get maxHeartRate =>
      integer().nullable().check(maxHeartRate.isBetweenValues(25, 250))();
  IntColumn get sessionRpe =>
      integer().nullable().check(sessionRpe.isBetweenValues(1, 10))();
  TextColumn get notes => text().nullable()();
}

class CardioIntervals extends Table with IdColumn {
  TextColumn get cardioSessionId => text()
      .references(CardioSessions, #id, onDelete: KeyAction.cascade)();
  IntColumn get sortOrder => integer()();
  TextColumn get kind => textEnum<IntervalKind>()();
  TextColumn get modality => textEnum<CardioModality>()();
  IntColumn get durationSeconds => integer()();
  RealColumn get distanceMeters => real().nullable()();
  IntColumn get rpe => integer().nullable()();
  TextColumn get notes => text().nullable()();
}

@TableIndex(name: 'soccer_sessions_by_date', columns: {#athleteId, #performedOn})
class SoccerPerformanceSessions extends Table
    with IdColumn, Timestamps, Editable {
  TextColumn get athleteId =>
      text().references(Athletes, #id, onDelete: KeyAction.restrict)();
  TextColumn get scheduledWorkoutId => text()
      .nullable()
      .references(ScheduledWorkouts, #id, onDelete: KeyAction.setNull)();
  TextColumn get kind => textEnum<SoccerSessionKind>()();
  TextColumn get performedOn => text().map(const LocalDateConverter())();
  IntColumn get durationSeconds => integer()();
  IntColumn get workSeconds => integer().nullable()();
  IntColumn get recoverySeconds => integer().nullable()();
  IntColumn get sessionRpe =>
      integer().nullable().check(sessionRpe.isBetweenValues(1, 10))();
  TextColumn get notes => text().nullable()();
}

class SprintRecords extends Table with IdColumn {
  TextColumn get soccerSessionId => text().references(SoccerPerformanceSessions,
      #id, onDelete: KeyAction.cascade)();
  IntColumn get sortOrder => integer()();
  TextColumn get drill => textEnum<SprintDrill>()();
  IntColumn get repetitions =>
      integer().withDefault(const Constant(1))();

  /// Only what the athlete actually measured; nothing is estimated.
  RealColumn get distanceMeters => real().nullable()();
  RealColumn get timeSeconds => real().nullable()();
  IntColumn get restSeconds => integer().nullable()();
  TextColumn get notes => text().nullable()();
}
