import 'package:drift/drift.dart';

import '../app_database.dart';
import 'exercise_seed.dart';
import 'mobility_seed.dart';

/// Inserts the built-in exercise and mobility libraries. Idempotent: rows are
/// matched by `seedKey`, and existing rows (possibly edited by the user) are
/// never overwritten.
class SeedService {
  SeedService(this._db);

  final AppDatabase _db;

  Future<void> ensureLibraries() => _db.transaction(() async {
        final existing = {
          for (final row in await (_db.selectOnly(_db.exercises)
                ..addColumns([_db.exercises.seedKey]))
              .get())
            row.read(_db.exercises.seedKey),
        };
        for (final s in exerciseSeeds) {
          if (existing.contains(s.key)) continue;
          await _db.into(_db.exercises).insert(ExercisesCompanion.insert(
                seedKey: Value(s.key),
                name: s.name,
                category: s.category,
                bodyRegion: s.region,
                primaryMuscles: Value(s.primaryMuscles),
                secondaryMuscles: Value(s.secondaryMuscles),
                loadType: s.loadType,
                isUnilateral: Value(s.isUnilateral),
                allowsOneRepMaxEstimate: Value(s.allowsOneRepMaxEstimate),
                instructions: Value(s.instructions),
              ));
        }

        final ids = await exerciseIdsBySeedKey();
        for (final s in exerciseSeeds) {
          for (final alt in s.alternatives) {
            final a = ids[s.key], b = ids[alt];
            if (a == null || b == null) continue;
            await _db.into(_db.exerciseAlternatives).insert(
                  ExerciseAlternativesCompanion.insert(
                      exerciseId: a, alternativeId: b),
                  mode: InsertMode.insertOrIgnore,
                );
          }
        }

        final existingMobility = {
          for (final row in await (_db.selectOnly(_db.mobilityExercises)
                ..addColumns([_db.mobilityExercises.seedKey]))
              .get())
            row.read(_db.mobilityExercises.seedKey),
        };
        for (final s in mobilitySeeds) {
          if (existingMobility.contains(s.key)) continue;
          await _db.into(_db.mobilityExercises).insert(
                MobilityExercisesCompanion.insert(
                  seedKey: Value(s.key),
                  name: s.name,
                  zone: s.zone,
                  description: s.description,
                  instructions: s.instructions,
                  initialDosage: s.initialDosage,
                  commonErrors: s.commonErrors,
                  variants: s.variants,
                  level: s.level,
                  sourceReference: Value(s.sourceReference),
                ),
              );
        }
      });

  Future<Map<String, String>> exerciseIdsBySeedKey() async {
    final rows = await (_db.select(_db.exercises)
          ..where((e) => e.seedKey.isNotNull()))
        .get();
    return {for (final r in rows) r.seedKey!: r.id};
  }

  Future<Map<String, String>> mobilityIdsBySeedKey() async {
    final rows = await (_db.select(_db.mobilityExercises)
          ..where((e) => e.seedKey.isNotNull()))
        .get();
    return {for (final r in rows) r.seedKey!: r.id};
  }
}
