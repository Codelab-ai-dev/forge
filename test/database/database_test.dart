import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forge/core/database/app_database.dart';
import 'package:forge/core/database/seed/athletic_prep_program.dart';
import 'package:forge/core/database/seed/exercise_seed.dart';
import 'package:forge/core/database/seed/mobility_seed.dart';
import 'package:forge/core/database/seed/seed_service.dart';
import 'package:forge/core/errors/forge_exception.dart';
import 'package:forge/core/utils/local_date.dart';
import 'package:forge/features/athlete_profile/data/athlete_repository.dart';
import 'package:forge/features/settings/data/settings_repository.dart';
import 'package:forge/features/training_programs/data/program_repository.dart';
import 'package:forge/shared/models/enums.dart';

import 'generated/schema.dart';

AppDatabase _memoryDb() => AppDatabase(
      DatabaseConnection(NativeDatabase.memory(),
          closeStreamsSynchronously: true),
    );

const _profile = AthleteProfileInput(
  displayName: 'Test',
  birthYear: 1984,
  heightCm: 174,
  experienceLevel: ExperienceLevel.returning,
  gymDaysPerWeek: 4,
  cardioBaseline: CardioBaseline.low,
  goals: ['Fuerza'],
);

void main() {
  late AppDatabase db;
  late AthleteRepository athletes;
  late ProgramRepository programs;

  setUp(() {
    db = _memoryDb();
    athletes = AthleteRepository(db, SettingsRepository(db));
    programs = ProgramRepository(db);
  });
  tearDown(() => db.close());

  test('created schema matches the exported v1 schema', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    await verifier.migrateAndValidate(db, 1);
  });

  test('foreign keys are enforced', () async {
    await expectLater(
      db.into(db.athleteMeasurements).insert(
            AthleteMeasurementsCompanion.insert(
              athleteId: 'missing',
              measuredOn: LocalDate(2026, 1, 1),
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('check constraints reject invalid values', () async {
    final id = await athletes.create(_profile);
    await expectLater(
      db.into(db.recoveryCheckins).insert(RecoveryCheckinsCompanion.insert(
            athleteId: id,
            date: LocalDate(2026, 1, 1),
            energy: const Value(6),
          )),
      throwsA(isA<SqliteException>()),
    );
  });

  test('library seeding is idempotent and keeps user edits', () async {
    final seeds = SeedService(db);
    await seeds.ensureLibraries();
    await (db.update(db.exercises)..where((e) => e.seedKey.equals('back_squat')))
        .write(const ExercisesCompanion(name: Value('Sentadilla trasera')));
    await seeds.ensureLibraries();

    expect(await db.select(db.exercises).get(), hasLength(exerciseSeeds.length));
    expect(await db.select(db.mobilityExercises).get(),
        hasLength(mobilitySeeds.length));
    final squat = await (db.select(db.exercises)
          ..where((e) => e.seedKey.equals('back_squat')))
        .getSingle();
    expect(squat.name, 'Sentadilla trasera');
  });

  test('profile creation stores weight and sets the active athlete', () async {
    final id = await athletes.create(_profile, initialWeightKg: 84);
    final active = await athletes.watchActive().first;
    expect(active!.id, id);
    expect(active.goals, ['Fuerza']);
    final weight = await athletes.watchLatestWeight(id).first;
    expect(weight!.weightKg, 84);
  });

  group('program import and activation', () {
    late String athleteId;
    late String programId;

    setUp(() async {
      athleteId = await athletes.create(_profile);
      programId =
          await programs.importBlueprint(buildAthleticPrepProgram(), athleteId);
    });

    test('imports phases, weeks and templates as a draft', () async {
      final program = await (db.select(db.trainingPrograms)
            ..where((p) => p.id.equals(programId)))
          .getSingle();
      expect(program.status, ProgramStatus.draft);
      expect(program.startDate, isNull);
      expect(await programs.phases(programId), hasLength(4));
      expect(await programs.weekRules(programId), hasLength(16));
      expect(await db.select(db.workoutTemplates).get(), hasLength(6));
    });

    test('mid-week activation generates 96 dated sessions', () async {
      final start = LocalDate(2026, 10, 22); // Thursday
      await programs.activate(programId, start);
      final schedule = await programs.watchSchedule(programId, 1).first;
      expect(schedule, hasLength(96));
      expect(schedule.first.scheduledDate, start);
      expect(schedule.first.nameSnapshot, 'Lower Body B');
      expect(schedule.every((s) => s.status == ScheduledStatus.scheduled),
          isTrue);
      expect(schedule.where((s) => s.weekNumber == 1), hasLength(6));
      final active = await programs.watchActiveProgram(athleteId).first;
      expect(active!.startDate, start);
    });

    test('changing the start date regenerates the calendar', () async {
      await programs.activate(programId, LocalDate(2026, 10, 22));
      await programs.activate(programId, LocalDate(2026, 11, 2));
      final schedule = await programs.watchSchedule(programId, 1).first;
      expect(schedule, hasLength(96));
      expect(schedule.first.scheduledDate, LocalDate(2026, 11, 2));
    });

    test('start date is locked once sessions are recorded', () async {
      await programs.activate(programId, LocalDate(2026, 10, 22));
      final first = (await programs.watchSchedule(programId, 1).first).first;
      await (db.update(db.scheduledWorkouts)
            ..where((s) => s.id.equals(first.id)))
          .write(const ScheduledWorkoutsCompanion(
              status: Value(ScheduledStatus.completed)));
      await expectLater(programs.activate(programId, LocalDate(2026, 11, 2)),
          throwsA(isA<ForgeException>()));
    });

    test('session plans apply the week rules', () async {
      final lowerA = await (db.select(db.workoutTemplates)
            ..where((t) => t.seedKey.equals('lower_a')))
          .getSingle();
      final w1 = (await programs.planFor(lowerA.id, 1))!;
      final squat = w1.exercises.first;
      expect(squat.name, 'Sentadilla con barra');
      expect(squat.prescription.sets, 2);
      expect((squat.prescription.repsMin, squat.prescription.repsMax), (10, 12));
      expect(w1.targetRir, (4, 5));
      expect(w1.estimatedMinutes, greaterThan(0));

      final lowerB = await (db.select(db.workoutTemplates)
            ..where((t) => t.seedKey.equals('lower_b')))
          .getSingle();
      final names1 =
          (await programs.planFor(lowerB.id, 1))!.exercises.map((e) => e.name);
      final names5 =
          (await programs.planFor(lowerB.id, 5))!.exercises.map((e) => e.name);
      expect(names1, isNot(contains('Nordic Hamstring Curl asistido')));
      expect(names5, contains('Nordic Hamstring Curl asistido'));

      final upperA = await (db.select(db.workoutTemplates)
            ..where((t) => t.seedKey.equals('upper_a')))
          .getSingle();
      final cardio = (await programs.planFor(upperA.id, 1))!.cardio;
      expect(cardio.single.targetMinutes, 8);
    });

    test('deleting a template keeps scheduled history', () async {
      await programs.activate(programId, LocalDate(2026, 10, 22));
      final template = await (db.select(db.workoutTemplates)
            ..where((t) => t.seedKey.equals('mobility')))
          .getSingle();
      await (db.delete(db.workoutTemplates)
            ..where((t) => t.id.equals(template.id)))
          .go();
      final schedule = await programs.watchSchedule(programId, 1).first;
      expect(schedule, hasLength(96));
      final mobility =
          schedule.where((s) => s.nameSnapshot == 'Movilidad y recuperación');
      expect(mobility, hasLength(16));
      expect(mobility.every((s) => s.templateId == null), isTrue);
    });
  });
}
