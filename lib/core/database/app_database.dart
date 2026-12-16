import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../shared/models/enums.dart';
import '../utils/ids.dart';
import '../utils/local_date.dart';
import 'converters.dart';
import 'tables/common.dart';
import 'tables/athletes.dart';
import 'tables/conditioning.dart';
import 'tables/exercises.dart';
import 'tables/programs.dart';
import 'tables/recovery.dart';
import 'tables/sessions.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  Athletes,
  AthleteMeasurements,
  MeasurementPhotos,
  AppSettings,
  Exercises,
  ExerciseAlternatives,
  MobilityExercises,
  TrainingPrograms,
  TrainingPhases,
  TrainingWeeks,
  WorkoutTemplates,
  WorkoutTemplateExercises,
  CardioPrescriptions,
  ScheduledWorkouts,
  WorkoutSessions,
  WorkoutSessionExercises,
  WorkoutSets,
  PersonalRecords,
  ProgressionRecommendations,
  CardioSessions,
  CardioIntervals,
  SoccerPerformanceSessions,
  SprintRecords,
  MobilitySessions,
  MobilitySessionEntries,
  RecoveryCheckins,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Opens the on-device database file `forge.sqlite`.
  factory AppDatabase.open() => AppDatabase(driftDatabase(name: 'forge'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        // Future versions add `from1To2`… steps generated with
        // `dart run drift_dev make-migrations`.
        onUpgrade: (m, from, to) async {},
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
