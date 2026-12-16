import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/database/app_database.dart';
import '../../../shared/models/enums.dart';
import '../data/timer_alerts.dart';
import '../data/workout_session_repository.dart';

final liveSessionProvider =
    StreamProvider.autoDispose.family<LiveSession?, String>(
  (ref, id) => ref.watch(workoutSessionRepositoryProvider).watchLive(id),
);

final workoutSessionProvider =
    StreamProvider.autoDispose.family<WorkoutSession?, String>(
  (ref, id) => ref.watch(workoutSessionRepositoryProvider).watchSession(id),
);

/// Unfinished session of a type for a scheduled workout.
final openSessionProvider = StreamProvider.autoDispose
    .family<WorkoutSession?, (String, SessionType)>(
  (ref, key) =>
      ref.watch(workoutSessionRepositoryProvider).watchOpen(key.$1, key.$2),
);

final cardioLoggedProvider =
    StreamProvider.autoDispose.family<List<CardioSession>, String>(
  (ref, scheduledId) => ref
      .watch(workoutSessionRepositoryProvider)
      .watchCardioLogged(scheduledId),
);

final scheduledWorkoutProvider =
    StreamProvider.autoDispose.family<ScheduledWorkout?, String>((ref, id) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.scheduledWorkouts)..where((s) => s.id.equals(id)))
      .watchSingleOrNull();
});

final sessionActionsProvider = Provider(
  (ref) => SessionActions(
    ref.watch(workoutSessionRepositoryProvider),
    ref.watch(timerAlertsProvider),
  ),
);

/// Repository writes that also keep the rest notification in sync.
class SessionActions {
  SessionActions(this.repo, this._alerts);

  final WorkoutSessionRepository repo;
  final TimerAlerts _alerts;

  Future<void> completeSet(
    LiveExercise exercise, {
    double? weight,
    WeightUnit? unit,
    int? reps,
    int? durationSeconds,
    int? distanceMeters,
    required String alertTitle,
    required String alertBody,
  }) async {
    final endsAt = await repo.completeSet(
      exercise.row.id,
      weight: weight,
      unit: unit,
      reps: reps,
      durationSeconds: durationSeconds,
      distanceMeters: distanceMeters,
    );
    await _scheduleRest(endsAt, alertTitle, alertBody);
  }

  Future<void> startRest(String sessionId, int seconds,
      {required String alertTitle, required String alertBody}) async {
    final endsAt = await repo.startRest(sessionId, seconds);
    await _scheduleRest(endsAt, alertTitle, alertBody);
  }

  Future<void> adjustRest(String sessionId, int deltaSeconds,
      {required String alertTitle, required String alertBody}) async {
    await _scheduleRest(await repo.adjustRest(sessionId, deltaSeconds),
        alertTitle, alertBody);
  }

  Future<void> toggleRestPause(String sessionId,
      {required String alertTitle, required String alertBody}) async {
    await _scheduleRest(
        await repo.toggleRestPause(sessionId), alertTitle, alertBody);
  }

  Future<void> skipRest(String sessionId) async {
    await repo.clearRest(sessionId);
    await _alerts.cancel(TimerAlertIds.rest);
  }

  Future<WorkoutSessionStatus> finishStrength(String sessionId) async {
    await _alerts.cancel(TimerAlertIds.rest);
    return repo.finishStrength(sessionId);
  }

  Future<void> discard(String sessionId, {required bool isCardio}) async {
    await _alerts
        .cancel(isCardio ? TimerAlertIds.cardio : TimerAlertIds.rest);
    await repo.discard(sessionId);
  }

  Future<void> scheduleCardioAlert(
          DateTime at, String title, String body) =>
      _alerts.schedule(
          id: TimerAlertIds.cardio, at: at, title: title, body: body);

  Future<void> cancelCardioAlert() => _alerts.cancel(TimerAlertIds.cardio);

  Future<void> _scheduleRest(DateTime? endsAt, String title, String body) =>
      endsAt == null
          ? _alerts.cancel(TimerAlertIds.rest)
          : _alerts.schedule(
              id: TimerAlertIds.rest, at: endsAt, title: title, body: body);
}
