import '../../../core/database/app_database.dart';
import '../../../core/utils/local_date.dart';
import '../../athlete_profile/data/athlete_repository.dart';
import '../../training_programs/data/program_repository.dart';
import '../../training_programs/domain/program_blueprint.dart';

class OnboardingService {
  OnboardingService(this._db, this._athletes, this._programs);

  final AppDatabase _db;
  final AthleteRepository _athletes;
  final ProgramRepository _programs;

  /// Creates the profile and, if [program] and [start] are given, imports and
  /// activates the program — all or nothing.
  Future<String> complete({
    required AthleteProfileInput profile,
    double? initialWeightKg,
    ProgramBlueprint? program,
    LocalDate? start,
  }) {
    return _db.transaction(() async {
      final athleteId =
          await _athletes.create(profile, initialWeightKg: initialWeightKg);
      if (program != null && start != null) {
        final programId = await _programs.importBlueprint(program, athleteId);
        await _programs.activate(programId, start);
      }
      return athleteId;
    });
  }
}
