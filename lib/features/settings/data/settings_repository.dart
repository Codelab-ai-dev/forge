import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

/// Settings stored in SQLite so they travel with backups.
class SettingsRepository {
  SettingsRepository(this._db);

  static const activeAthleteId = 'active_athlete_id';

  final AppDatabase _db;

  Future<String?> read(String key) async =>
      (await (_db.select(_db.appSettings)..where((s) => s.key.equals(key)))
              .getSingleOrNull())
          ?.value;

  Stream<String?> watch(String key) =>
      (_db.select(_db.appSettings)..where((s) => s.key.equals(key)))
          .watchSingleOrNull()
          .map((row) => row?.value)
          .distinct();

  Future<void> write(String key, String value) =>
      _db.into(_db.appSettings).insertOnConflictUpdate(
            AppSettingsCompanion.insert(
              key: key,
              value: value,
              updatedAt: Value(DateTime.now().toUtc()),
            ),
          );
}
