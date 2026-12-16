import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/local_date.dart';
import '../../../shared/models/enums.dart';
import '../../settings/data/settings_repository.dart';

/// Editable profile values. Initial values come from onboarding defaults and
/// are never referenced by business rules.
class AthleteProfileInput {
  const AthleteProfileInput({
    required this.displayName,
    required this.birthYear,
    required this.heightCm,
    required this.experienceLevel,
    required this.gymDaysPerWeek,
    required this.cardioBaseline,
    required this.goals,
    this.experienceNotes,
    this.currentSport,
    this.injuryNotes,
    this.preferredUnit = WeightUnit.kg,
  });

  final String displayName;
  final int? birthYear;
  final double? heightCm;
  final ExperienceLevel experienceLevel;
  final String? experienceNotes;
  final int gymDaysPerWeek;
  final CardioBaseline cardioBaseline;
  final String? currentSport;
  final String? injuryNotes;
  final List<String> goals;

  /// Unit of the plates and stacks at the athlete's gym.
  final WeightUnit preferredUnit;
}

class AthleteRepository {
  AthleteRepository(this._db, this._settings);

  final AppDatabase _db;
  final SettingsRepository _settings;

  /// Creates the athlete, records the initial body weight (if any) and makes
  /// it the active profile.
  Future<String> create(AthleteProfileInput input, {double? initialWeightKg}) {
    return _db.transaction(() async {
      final athlete = await _db
          .into(_db.athletes)
          .insertReturning(_companion(input));
      if (initialWeightKg != null) {
        await _db.into(_db.athleteMeasurements).insert(
              AthleteMeasurementsCompanion.insert(
                athleteId: athlete.id,
                measuredOn: LocalDate.today(),
                weightKg: Value(initialWeightKg),
              ),
            );
      }
      await _settings.write(SettingsRepository.activeAthleteId, athlete.id);
      return athlete.id;
    });
  }

  Future<void> update(String id, AthleteProfileInput input) =>
      (_db.update(_db.athletes)..where((a) => a.id.equals(id))).write(
        _companion(input).copyWith(updatedAt: Value(DateTime.now().toUtc())),
      );

  Stream<Athlete?> watchActive() {
    return _settings.watch(SettingsRepository.activeAthleteId).asyncExpand(
          (id) => id == null
              ? Stream.value(null)
              : (_db.select(_db.athletes)..where((a) => a.id.equals(id)))
                  .watchSingleOrNull(),
        );
  }

  Stream<AthleteMeasurement?> watchLatestWeight(String athleteId) =>
      (_db.select(_db.athleteMeasurements)
            ..where((m) => m.athleteId.equals(athleteId) & m.weightKg.isNotNull())
            ..orderBy([
              (m) => OrderingTerm.desc(m.measuredOn),
              (m) => OrderingTerm.desc(m.createdAt),
            ])
            ..limit(1))
          .watchSingleOrNull();

  static AthletesCompanion _companion(AthleteProfileInput i) =>
      AthletesCompanion.insert(
        displayName: i.displayName.trim(),
        birthYear: Value(i.birthYear),
        heightCm: Value(i.heightCm),
        experienceLevel: i.experienceLevel,
        experienceNotes: Value(_blankToNull(i.experienceNotes)),
        gymDaysPerWeek: i.gymDaysPerWeek,
        cardioBaseline: i.cardioBaseline,
        currentSport: Value(_blankToNull(i.currentSport)),
        injuryNotes: Value(_blankToNull(i.injuryNotes)),
        goals: Value(i.goals),
        preferredUnit: Value(i.preferredUnit),
      );

  static String? _blankToNull(String? s) =>
      s == null || s.trim().isEmpty ? null : s.trim();
}
