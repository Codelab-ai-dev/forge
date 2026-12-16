// Drift column checks reference their own getter by design.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import '../../../shared/models/enums.dart';
import '../converters.dart';
import 'athletes.dart';
import 'common.dart';
import 'exercises.dart';

class TrainingPrograms extends Table with IdColumn, Timestamps {
  TextColumn get athleteId => text()
      .nullable()
      .references(Athletes, #id, onDelete: KeyAction.restrict)();

  /// Program this one was duplicated from, if any.
  TextColumn get sourceProgramId => text().nullable()();
  TextColumn get seedKey => text().nullable()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get description => text().nullable()();
  TextColumn get goals =>
      text().map(const StringListConverter()).withDefault(const Constant('[]'))();
  IntColumn get durationWeeks =>
      integer().check(durationWeeks.isBetweenValues(1, 104))();
  TextColumn get startDate =>
      text().map(const LocalDateConverter()).nullable()();
  TextColumn get status => textEnum<ProgramStatus>()();

  /// Incremented on restart; earlier cycles keep their scheduled history.
  IntColumn get cycle => integer().withDefault(const Constant(1))();
  DateTimeColumn get pausedAt => dateTime().nullable()();
}

class TrainingPhases extends Table with IdColumn {
  TextColumn get programId => text()
      .references(TrainingPrograms, #id, onDelete: KeyAction.cascade)();
  IntColumn get phaseNumber => integer()();
  TextColumn get name => text()();
  TextColumn get goals =>
      text().map(const StringListConverter()).withDefault(const Constant('[]'))();
  IntColumn get startWeek => integer()();
  IntColumn get endWeek => integer()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {programId, phaseNumber},
      ];

  @override
  List<String> get customConstraints => ['CHECK (end_week >= start_week)'];
}

/// Week-level rules applied by the periodization engine.
class TrainingWeeks extends Table with IdColumn {
  TextColumn get programId => text()
      .references(TrainingPrograms, #id, onDelete: KeyAction.cascade)();
  TextColumn get phaseId =>
      text().references(TrainingPhases, #id, onDelete: KeyAction.cascade)();
  IntColumn get weekNumber => integer()();
  BoolColumn get isDeload => boolean().withDefault(const Constant(false))();
  IntColumn get mainSetsMin => integer()();
  IntColumn get mainSetsMax => integer()();
  IntColumn get mainRepsMin => integer()();
  IntColumn get mainRepsMax => integer()();
  IntColumn get rirMin => integer()();
  IntColumn get rirMax => integer()();
  IntColumn get accessorySetsCap => integer()();
  IntColumn get cardioTargetMinutes => integer().nullable()();
  TextColumn get notes => text().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {programId, weekNumber},
      ];

  @override
  List<String> get customConstraints => [
        'CHECK (main_sets_max >= main_sets_min AND main_sets_min >= 1)',
        'CHECK (main_reps_max >= main_reps_min AND main_reps_min >= 1)',
        'CHECK (rir_max >= rir_min AND rir_min >= 0)',
      ];
}

@TableIndex(name: 'workout_templates_by_program', columns: {#programId})
class WorkoutTemplates extends Table with IdColumn, Timestamps {
  TextColumn get programId => text()
      .references(TrainingPrograms, #id, onDelete: KeyAction.cascade)();
  TextColumn get seedKey => text().nullable()();
  TextColumn get name => text()();
  TextColumn get focus => text().nullable()();
  TextColumn get sessionType => textEnum<SessionType>()();

  /// ISO weekday 1 (Monday) … 7 (Sunday).
  IntColumn get weekday => integer().check(weekday.isBetweenValues(1, 7))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get estimatedMinutes => integer().nullable()();

  /// Demanding lower-body sessions must not land on consecutive days.
  BoolColumn get isLegDemanding =>
      boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().nullable()();
}

/// One prescribed exercise inside a template. Exactly one of [exerciseId] or
/// [mobilityExerciseId] is set.
@TableIndex(
    name: 'template_exercises_by_template', columns: {#templateId, #sortOrder})
class WorkoutTemplateExercises extends Table with IdColumn {
  TextColumn get templateId => text()
      .references(WorkoutTemplates, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId => text()
      .nullable()
      .references(Exercises, #id, onDelete: KeyAction.restrict)();
  TextColumn get mobilityExerciseId => text()
      .nullable()
      .references(MobilityExercises, #id, onDelete: KeyAction.restrict)();
  IntColumn get sortOrder => integer()();
  TextColumn get role => textEnum<PrescriptionRole>()();
  IntColumn get baseSets => integer()();
  IntColumn get baseRepsMin => integer().nullable()();
  IntColumn get baseRepsMax => integer().nullable()();
  IntColumn get durationSeconds => integer().nullable()();
  IntColumn get distanceMeters => integer().nullable()();
  IntColumn get restSeconds => integer().nullable()();
  BoolColumn get perSide => boolean().withDefault(const Constant(false))();

  /// Inclusive program-week window in which this prescription applies.
  IntColumn get fromWeek => integer().nullable()();
  IntColumn get toWeek => integer().nullable()();
  TextColumn get notes => text().nullable()();

  @override
  List<String> get customConstraints => [
        'CHECK ((exercise_id IS NULL) <> (mobility_exercise_id IS NULL))',
        'CHECK (base_sets >= 1)',
      ];
}

/// Cardio block attached to a template for a range of program weeks.
class CardioPrescriptions extends Table with IdColumn {
  TextColumn get templateId => text()
      .references(WorkoutTemplates, #id, onDelete: KeyAction.cascade)();
  IntColumn get fromWeek => integer()();
  IntColumn get toWeek => integer()();
  TextColumn get modality => textEnum<CardioModality>()();

  /// Total planned minutes including warm-up and cool-down; null when the
  /// source program sets no volume (e.g. "according to tolerance").
  IntColumn get targetMinutes => integer().nullable()();
  IntColumn get warmupMinutes => integer().nullable()();
  IntColumn get cooldownMinutes => integer().nullable()();
  IntColumn get repeats => integer().nullable()();
  IntColumn get workSeconds => integer().nullable()();
  IntColumn get recoverySeconds => integer().nullable()();
  TextColumn get description => text()();
}

@TableIndex(
    name: 'scheduled_workouts_by_date', columns: {#programId, #scheduledDate})
class ScheduledWorkouts extends Table with IdColumn, Timestamps {
  TextColumn get programId => text()
      .references(TrainingPrograms, #id, onDelete: KeyAction.restrict)();
  TextColumn get templateId => text()
      .nullable()
      .references(WorkoutTemplates, #id, onDelete: KeyAction.setNull)();
  IntColumn get cycle => integer()();
  IntColumn get weekNumber => integer()();
  TextColumn get nameSnapshot => text()();
  TextColumn get sessionType => textEnum<SessionType>()();
  TextColumn get scheduledDate => text().map(const LocalDateConverter())();

  /// Date produced by the generator; differs from [scheduledDate] once the
  /// session has been moved.
  TextColumn get originalDate => text().map(const LocalDateConverter())();
  TextColumn get status => textEnum<ScheduledStatus>()();
  DateTimeColumn get rescheduledAt => dateTime().nullable()();
}
