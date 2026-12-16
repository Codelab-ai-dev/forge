// Drift column checks reference their own getter by design.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import '../../../shared/models/enums.dart';
import '../converters.dart';
import 'common.dart';

class Athletes extends Table with IdColumn, Timestamps {
  TextColumn get displayName => text().withLength(min: 1, max: 80)();

  /// Approximate year of birth; age is derived so it never goes stale.
  IntColumn get birthYear => integer().nullable()();
  RealColumn get heightCm => real().nullable()();
  TextColumn get experienceLevel => textEnum<ExperienceLevel>()();
  TextColumn get experienceNotes => text().nullable()();
  IntColumn get gymDaysPerWeek =>
      integer().check(gymDaysPerWeek.isBetweenValues(1, 7))();
  TextColumn get cardioBaseline => textEnum<CardioBaseline>()();
  TextColumn get currentSport => text().nullable()();
  TextColumn get injuryNotes => text().nullable()();
  TextColumn get goals =>
      text().map(const StringListConverter()).withDefault(const Constant('[]'))();
  TextColumn get preferredUnit =>
      textEnum<WeightUnit>().withDefault(const Constant('kg'))();

  /// Smallest load jump available, in kg, used to round recommendations.
  RealColumn get barbellIncrementKg =>
      real().withDefault(const Constant(2.5))();
  RealColumn get dumbbellIncrementKg =>
      real().withDefault(const Constant(2.0))();
  RealColumn get machineIncrementKg =>
      real().withDefault(const Constant(5.0))();
}

@TableIndex(name: 'athlete_measurements_by_date', columns: {#athleteId, #measuredOn})
class AthleteMeasurements extends Table with IdColumn, Timestamps, Editable {
  TextColumn get athleteId => text().references(Athletes, #id,
      onDelete: KeyAction.restrict)();
  TextColumn get measuredOn => text().map(const LocalDateConverter())();
  RealColumn get weightKg =>
      real().nullable().check(weightKg.isBiggerThanValue(0))();
  RealColumn get waistCm => real().nullable()();
  RealColumn get hipCm => real().nullable()();
  RealColumn get chestCm => real().nullable()();
  RealColumn get armCm => real().nullable()();
  RealColumn get thighCm => real().nullable()();
  RealColumn get bodyFatPercent =>
      real().nullable().check(bodyFatPercent.isBetweenValues(1, 70))();
  TextColumn get notes => text().nullable()();
}

/// Key/value settings that belong in backups.
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime().clientDefault(nowUtc)();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Progress photo kept in the app's private storage (never the shared gallery).
class MeasurementPhotos extends Table with IdColumn {
  TextColumn get measurementId => text().references(AthleteMeasurements, #id,
      onDelete: KeyAction.cascade)();

  /// Path relative to the app's private photo directory.
  TextColumn get relativePath => text()();
  TextColumn get pose => text().nullable()();
  DateTimeColumn get createdAt => dateTime().clientDefault(nowUtc)();
}
