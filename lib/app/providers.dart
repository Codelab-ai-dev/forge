import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_database.dart';
import '../core/database/seed/seed_service.dart';
import '../features/athlete_profile/data/athlete_repository.dart';
import '../features/settings/data/settings_repository.dart';
import '../features/training_programs/data/program_repository.dart';
import '../features/workout_session/data/timer_alerts.dart';
import '../features/workout_session/data/workout_session_repository.dart';

/// Overridden in tests with an in-memory database.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});

final settingsRepositoryProvider = Provider(
  (ref) => SettingsRepository(ref.watch(appDatabaseProvider)),
);

final athleteRepositoryProvider = Provider(
  (ref) => AthleteRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(settingsRepositoryProvider),
  ),
);

final programRepositoryProvider = Provider(
  (ref) => ProgramRepository(ref.watch(appDatabaseProvider)),
);

final workoutSessionRepositoryProvider = Provider(
  (ref) => WorkoutSessionRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(programRepositoryProvider),
  ),
);

/// Overridden in tests with [NoTimerAlerts].
final timerAlertsProvider =
    Provider<TimerAlerts>((ref) => LocalNotificationAlerts());

/// Seeds the built-in libraries once per launch (idempotent).
final librarySeedProvider = FutureProvider<void>(
  (ref) => SeedService(ref.watch(appDatabaseProvider)).ensureLibraries(),
);

final activeAthleteProvider = StreamProvider<Athlete?>(
  (ref) => ref.watch(athleteRepositoryProvider).watchActive(),
);
