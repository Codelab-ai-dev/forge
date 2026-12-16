import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forge/core/database/app_database.dart';
import 'package:forge/core/database/seed/athletic_prep_program.dart';
import 'package:forge/core/utils/local_date.dart';
import 'package:forge/features/athlete_profile/data/athlete_repository.dart';
import 'package:forge/features/onboarding/data/onboarding_service.dart';
import 'package:forge/features/settings/data/settings_repository.dart';
import 'package:forge/features/training_programs/data/program_repository.dart';
import 'package:forge/features/workout_session/data/workout_session_repository.dart';
import 'package:forge/shared/models/enums.dart';

void main() {
  late AppDatabase db;
  late WorkoutSessionRepository sessions;

  /// Scheduled workout of week 1 with the given template name.
  Future<ScheduledWorkout> scheduled(String name) async =>
      (await (db.select(db.scheduledWorkouts)
                ..where((s) => s.nameSnapshot.equals(name) & s.weekNumber.equals(1)))
              .get())
          .single;

  setUp(() async {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(),
        closeStreamsSynchronously: true));
    final programs = ProgramRepository(db);
    sessions = WorkoutSessionRepository(db, programs);
    final athletes = AthleteRepository(db, SettingsRepository(db));
    await OnboardingService(db, athletes, programs).complete(
      profile: const AthleteProfileInput(
        displayName: 'Test',
        birthYear: 1984,
        heightCm: 174,
        experienceLevel: ExperienceLevel.returning,
        gymDaysPerWeek: 4,
        cardioBaseline: CardioBaseline.low,
        goals: ['Fuerza'],
      ),
      initialWeightKg: 84,
      program: buildAthleticPrepProgram(),
      start: LocalDate(2026, 10, 19), // a Monday
    );
  });
  tearDown(() => db.close());

  test('starting snapshots week 1 targets as planned sets and is idempotent',
      () async {
    final lowerA = await scheduled('Lower Body A');
    final id = await sessions.startStrength(lowerA.id);
    expect(await sessions.startStrength(lowerA.id), id);

    final live = (await sessions.watchLive(id).first)!;
    expect(live.exercises, hasLength(6));
    final squat = live.exercises.first;
    expect(squat.row.nameSnapshot, 'Sentadilla con barra');
    expect(squat.sets.map((s) => s.status), [SetStatus.planned, SetStatus.planned]);
    expect(squat.sets.first.targetReps, 12);
    expect(squat.restSeconds, 150);
    expect((await scheduled('Lower Body A')).status, ScheduledStatus.inProgress);
  });

  test('logging a set completes it and starts the prescribed rest', () async {
    final id = await sessions.startStrength((await scheduled('Lower Body A')).id);
    var live = (await sessions.watchLive(id).first)!;
    final squat = live.exercises.first;

    final before = DateTime.now().toUtc();
    final endsAt = await sessions.completeSet(squat.row.id, weight: 60, reps: 12);
    expect(endsAt.difference(before).inSeconds, inInclusiveRange(149, 151));

    live = (await sessions.watchLive(id).first)!;
    final sets = live.exercises.first.sets;
    expect(sets.first.status, SetStatus.completed);
    expect(sets.first.weight, 60);
    expect(sets.first.reps, 12);
    expect(live.session.restEndsAt, endsAt);
    expect(live.completedSets, 1);

    // Pause freezes the remainder; resuming starts a new end instant.
    await sessions.toggleRestPause(id);
    var s = (await sessions.watchLive(id).first)!.session;
    expect(s.restEndsAt, isNull);
    expect(s.restPausedRemainingSeconds, inInclusiveRange(148, 150));
    expect(await sessions.toggleRestPause(id), isNotNull);

    await sessions.adjustRest(id, -15);
    await sessions.clearRest(id);
    s = (await sessions.watchLive(id).first)!.session;
    expect(s.restEndsAt, isNull);
    expect(s.restPausedRemainingSeconds, isNull);
  });

  test('extra sets are added past the target and removed on undo', () async {
    final id = await sessions.startStrength((await scheduled('Lower Body A')).id);
    final squat = (await sessions.watchLive(id).first)!.exercises.first;
    for (var i = 0; i < 3; i++) {
      await sessions.completeSet(squat.row.id, weight: 60, reps: 10);
    }
    var sets = (await sessions.watchLive(id).first)!.exercises.first.sets;
    expect(sets.map((s) => s.setNumber), [1, 2, 3]);
    expect(sets.every((s) => s.status == SetStatus.completed), isTrue);

    await sessions.undoSet(sets[2].id);
    await sessions.undoSet(sets[0].id);
    sets = (await sessions.watchLive(id).first)!.exercises.first.sets;
    expect(sets, hasLength(2));
    expect(sets.first.status, SetStatus.planned);
    expect(sets.first.weight, isNull);
  });

  test('finishing with pending sets is partial; all sets done is completed',
      () async {
    final lowerA = await scheduled('Lower Body A');
    final id = await sessions.startStrength(lowerA.id);
    final live = (await sessions.watchLive(id).first)!;
    await sessions.completeSet(live.exercises.first.row.id, weight: 60, reps: 12);
    expect(await sessions.finishStrength(id), WorkoutSessionStatus.partial);
    expect((await scheduled('Lower Body A')).status, ScheduledStatus.partial);

    final upperB = await scheduled('Upper Body B');
    final id2 = await sessions.startStrength(upperB.id);
    for (final e in (await sessions.watchLive(id2).first)!.exercises) {
      for (final _ in e.sets) {
        await sessions.completeSet(e.row.id, reps: 10);
      }
    }
    expect(await sessions.finishStrength(id2), WorkoutSessionStatus.completed);
    expect((await scheduled('Upper Body B')).status, ScheduledStatus.completed);
  });

  test('last weight of an exercise is suggested in the next session',
      () async {
    final id = await sessions.startStrength((await scheduled('Lower Body A')).id);
    final squat = (await sessions.watchLive(id).first)!.exercises.first;
    await sessions.completeSet(squat.row.id, weight: 62.5, reps: 12);
    await sessions.finishStrength(id);

    final week2 = (await (db.select(db.scheduledWorkouts)
              ..where((s) =>
                  s.nameSnapshot.equals('Lower Body A') & s.weekNumber.equals(2)))
            .get())
        .single;
    final next = await sessions.startStrength(week2.id);
    final live = (await sessions.watchLive(next).first)!;
    expect(live.exercises.first.lastWeight, 62.5);
  });

  test('cardio clock excludes pauses and completes a conditioning day',
      () async {
    final saturday = await scheduled('Acondicionamiento / fútbol');
    final id = await sessions.startCardio(saturday.id, name: 'Caminata');
    // Pretend the block started 20 minutes ago with 2 minutes paused.
    await (db.update(db.workoutSessions)..where((s) => s.id.equals(id))).write(
        WorkoutSessionsCompanion(
      startedAt: Value(DateTime.now().toUtc().subtract(const Duration(minutes: 20))),
      pausedTotalSeconds: const Value(120),
    ));
    await sessions.pause(id);
    await sessions.resume(id);
    await sessions.finishCardio(id,
        modality: CardioModality.walk, distanceMeters: 1800, rpe: 4);

    final cardio = await db.select(db.cardioSessions).getSingle();
    expect(cardio.durationSeconds, inInclusiveRange(1078, 1081));
    expect(cardio.modality, CardioModality.walk);
    expect(cardio.distanceMeters, 1800);
    expect(cardio.workoutSessionId, isNull);
    expect((await scheduled('Acondicionamiento / fútbol')).status,
        ScheduledStatus.completed);
  });

  test('cardio on a strength day links to it without completing the day',
      () async {
    final upperA = await scheduled('Upper Body A');
    final strength = await sessions.startStrength(upperA.id);
    final cardio = await sessions.startCardio(upperA.id, name: 'Cardio');
    await (db.update(db.workoutSessions)..where((s) => s.id.equals(cardio)))
        .write(WorkoutSessionsCompanion(
      startedAt:
          Value(DateTime.now().toUtc().subtract(const Duration(minutes: 15))),
    ));
    await sessions.finishCardio(cardio, modality: CardioModality.bike);

    final row = await db.select(db.cardioSessions).getSingle();
    expect(row.workoutSessionId, strength);
    expect(row.modality, CardioModality.bike);
    expect((await scheduled('Upper Body A')).status, ScheduledStatus.inProgress);
  });

  test('discarding returns the day to pending', () async {
    final lowerA = await scheduled('Lower Body A');
    final id = await sessions.startStrength(lowerA.id);
    await sessions.discard(id);
    expect((await scheduled('Lower Body A')).status, ScheduledStatus.scheduled);
    expect(await sessions.watchOpen(lowerA.id, SessionType.strength).first,
        isNull);
  });

  test('a set keeps the unit it was entered in and is suggested next time',
      () async {
    final id = await sessions.startStrength((await scheduled('Lower Body A')).id);
    final squat = (await sessions.watchLive(id).first)!.exercises.first;
    expect(squat.sets.first.unit, WeightUnit.kg, reason: 'athlete default');
    await sessions.completeSet(squat.row.id,
        weight: 135, unit: WeightUnit.lb, reps: 12);
    await sessions.completeSet(squat.row.id,
        weight: 135, unit: WeightUnit.lb, reps: 12);
    final extraUnit = (await sessions.watchLive(id).first)!.exercises.first;
    expect(extraUnit.sets.map((s) => s.unit), [WeightUnit.lb, WeightUnit.lb]);
    await sessions.finishStrength(id);

    final week2 = (await (db.select(db.scheduledWorkouts)
              ..where((s) =>
                  s.nameSnapshot.equals('Lower Body A') & s.weekNumber.equals(2)))
            .get())
        .single;
    final next = (await sessions.watchLive(
            await sessions.startStrength(week2.id)).first)!
        .exercises
        .first;
    expect(next.lastWeight, 135);
    expect(next.lastUnit, WeightUnit.lb);
  });
}
