// Drift column checks reference their own getter by design.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import '../../../shared/models/enums.dart';
import '../converters.dart';
import 'athletes.dart';
import 'common.dart';
import 'exercises.dart';
import 'programs.dart';

class MobilitySessions extends Table with IdColumn, Timestamps, Editable {
  TextColumn get athleteId =>
      text().references(Athletes, #id, onDelete: KeyAction.restrict)();
  TextColumn get scheduledWorkoutId => text()
      .nullable()
      .references(ScheduledWorkouts, #id, onDelete: KeyAction.setNull)();
  TextColumn get performedOn => text().map(const LocalDateConverter())();
  DateTimeColumn get startedAt => dateTime().nullable()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  IntColumn get durationSeconds => integer().nullable()();
  TextColumn get notes => text().nullable()();
}

class MobilitySessionEntries extends Table with IdColumn {
  TextColumn get mobilitySessionId => text()
      .references(MobilitySessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get mobilityExerciseId => text()
      .references(MobilityExercises, #id, onDelete: KeyAction.restrict)();
  TextColumn get nameSnapshot => text()();
  IntColumn get sortOrder => integer()();
  TextColumn get prescribed => text().nullable()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  IntColumn get setsDone => integer().nullable()();
  TextColumn get notes => text().nullable()();
}

/// One subjective check-in per athlete and calendar day.
class RecoveryCheckins extends Table with IdColumn, Timestamps, Editable {
  TextColumn get athleteId =>
      text().references(Athletes, #id, onDelete: KeyAction.restrict)();
  TextColumn get date => text().map(const LocalDateConverter())();
  RealColumn get sleepHours =>
      real().nullable().check(sleepHours.isBetweenValues(0, 24))();
  IntColumn get sleepQuality =>
      integer().nullable().check(sleepQuality.isBetweenValues(1, 5))();
  IntColumn get energy =>
      integer().nullable().check(energy.isBetweenValues(1, 5))();
  IntColumn get fatigue =>
      integer().nullable().check(fatigue.isBetweenValues(1, 5))();
  IntColumn get soreness =>
      integer().nullable().check(soreness.isBetweenValues(0, 10))();
  IntColumn get stress =>
      integer().nullable().check(stress.isBetweenValues(1, 5))();
  BoolColumn get jointDiscomfort =>
      boolean().withDefault(const Constant(false))();
  TextColumn get discomfortLocations =>
      text().map(const StringListConverter()).withDefault(const Constant('[]'))();

  /// Whether the discomfort changes how the athlete moves.
  BoolColumn get discomfortAltersMovement =>
      boolean().withDefault(const Constant(false))();
  TextColumn get comments => text().nullable()();
  TextColumn get assessedStatus => textEnum<RecoveryStatus>().nullable()();
  TextColumn get assessmentReasons =>
      text().map(const StringListConverter()).withDefault(const Constant('[]'))();
  TextColumn get decision => textEnum<RecoveryDecision>().nullable()();
  TextColumn get decisionNote => text().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {athleteId, date},
      ];
}
