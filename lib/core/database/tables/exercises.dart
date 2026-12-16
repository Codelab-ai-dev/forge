import 'package:drift/drift.dart';

import '../../../shared/models/enums.dart';
import '../converters.dart';
import 'common.dart';

@TableIndex(name: 'exercises_by_name', columns: {#name})
class Exercises extends Table with IdColumn, Timestamps {
  /// Stable key for seeded exercises (e.g. `back_squat`); null for custom ones.
  TextColumn get seedKey => text().nullable().unique()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get category => textEnum<ExerciseCategory>()();
  TextColumn get bodyRegion => textEnum<BodyRegion>()();
  TextColumn get primaryMuscles =>
      text().map(const StringListConverter()).withDefault(const Constant('[]'))();
  TextColumn get secondaryMuscles =>
      text().map(const StringListConverter()).withDefault(const Constant('[]'))();
  TextColumn get loadType => textEnum<LoadType>()();
  BoolColumn get isUnilateral =>
      boolean().withDefault(const Constant(false))();

  /// Whether an estimated 1RM is meaningful (clear load equivalence).
  BoolColumn get allowsOneRepMaxEstimate =>
      boolean().withDefault(const Constant(false))();
  TextColumn get description => text().nullable()();
  TextColumn get instructions => text().nullable()();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();
  DateTimeColumn get archivedAt => dateTime().nullable()();
}

class ExerciseAlternatives extends Table {
  TextColumn get exerciseId =>
      text().references(Exercises, #id, onDelete: KeyAction.cascade)();
  TextColumn get alternativeId =>
      text().references(Exercises, #id, onDelete: KeyAction.cascade)();
  TextColumn get reason => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {exerciseId, alternativeId};
}

@TableIndex(name: 'mobility_exercises_by_zone', columns: {#zone})
class MobilityExercises extends Table with IdColumn, Timestamps {
  TextColumn get seedKey => text().nullable().unique()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get zone => text()();
  TextColumn get description => text()();
  TextColumn get instructions => text()();
  TextColumn get initialDosage => text()();
  TextColumn get commonErrors => text()();
  TextColumn get variants => text()();
  TextColumn get level => textEnum<MobilityLevel>()();

  /// Where the guidance comes from, when it follows a published protocol.
  TextColumn get sourceReference => text().nullable()();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();
  DateTimeColumn get archivedAt => dateTime().nullable()();
}
