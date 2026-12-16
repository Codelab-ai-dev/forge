import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/seed/seed_service.dart';
import '../../../core/errors/forge_exception.dart';
import '../../../core/utils/local_date.dart';
import '../../../shared/models/enums.dart';
import '../domain/periodization.dart';
import '../domain/program_blueprint.dart';
import '../domain/schedule.dart';
import '../domain/session_plan.dart';

class ProgramRepository {
  ProgramRepository(this._db);

  final AppDatabase _db;

  /// Copies [blueprint] into editable rows owned by [athleteId]. The program
  /// starts as a draft until [activate] gives it a start date.
  Future<String> importBlueprint(
      ProgramBlueprint blueprint, String athleteId) {
    return _db.transaction(() async {
      final seeds = SeedService(_db);
      await seeds.ensureLibraries();
      final exerciseIds = await seeds.exerciseIdsBySeedKey();
      final mobilityIds = await seeds.mobilityIdsBySeedKey();

      final program = await _db.into(_db.trainingPrograms).insertReturning(
            TrainingProgramsCompanion.insert(
              athleteId: Value(athleteId),
              seedKey: Value(blueprint.key),
              name: blueprint.name,
              description: Value(blueprint.description),
              goals: Value(blueprint.goals),
              durationWeeks: blueprint.durationWeeks,
              status: ProgramStatus.draft,
            ),
          );

      final phaseIds = <int, String>{};
      for (final p in blueprint.phases) {
        final row = await _db.into(_db.trainingPhases).insertReturning(
              TrainingPhasesCompanion.insert(
                programId: program.id,
                phaseNumber: p.number,
                name: p.name,
                goals: Value(p.goals),
                startWeek: p.startWeek,
                endWeek: p.endWeek,
              ),
            );
        phaseIds[p.number] = row.id;
      }

      for (final w in blueprint.weeks) {
        await _db.into(_db.trainingWeeks).insert(TrainingWeeksCompanion.insert(
              programId: program.id,
              phaseId: phaseIds[w.phaseNumber]!,
              weekNumber: w.weekNumber,
              isDeload: Value(w.isDeload),
              mainSetsMin: w.mainSetsMin,
              mainSetsMax: w.mainSetsMax,
              mainRepsMin: w.mainRepsMin,
              mainRepsMax: w.mainRepsMax,
              rirMin: w.rirMin,
              rirMax: w.rirMax,
              accessorySetsCap: w.accessorySetsCap,
              cardioTargetMinutes: Value(w.cardioTargetMinutes),
              notes: Value(w.notes),
            ));
      }

      for (final (i, t) in blueprint.templates.indexed) {
        final template = await _db.into(_db.workoutTemplates).insertReturning(
              WorkoutTemplatesCompanion.insert(
                programId: program.id,
                seedKey: Value(t.key),
                name: t.name,
                focus: Value(t.focus),
                sessionType: t.type,
                weekday: t.weekday,
                sortOrder: Value(i),
                isLegDemanding: Value(t.isLegDemanding),
                notes: Value(t.notes),
              ),
            );
        for (final (order, e) in t.exercises.indexed) {
          final p = e.prescription;
          final exerciseId =
              e.exerciseKey == null ? null : exerciseIds[e.exerciseKey];
          final mobilityId =
              e.mobilityKey == null ? null : mobilityIds[e.mobilityKey];
          if (exerciseId == null && mobilityId == null) {
            throw ForgeException(
                'Missing seed exercise ${e.exerciseKey ?? e.mobilityKey}');
          }
          await _db.into(_db.workoutTemplateExercises).insert(
                WorkoutTemplateExercisesCompanion.insert(
                  templateId: template.id,
                  exerciseId: Value(exerciseId),
                  mobilityExerciseId: Value(mobilityId),
                  sortOrder: order,
                  role: p.role,
                  baseSets: p.baseSets,
                  baseRepsMin: Value(p.baseRepsMin),
                  baseRepsMax: Value(p.baseRepsMax),
                  durationSeconds: Value(p.durationSeconds),
                  distanceMeters: Value(p.distanceMeters),
                  restSeconds: Value(p.restSeconds),
                  perSide: Value(p.perSide),
                  fromWeek: Value(p.fromWeek),
                  toWeek: Value(p.toWeek),
                  notes: Value(e.notes),
                ),
              );
        }
        for (final c in t.cardio) {
          await _db.into(_db.cardioPrescriptions).insert(
                CardioPrescriptionsCompanion.insert(
                  templateId: template.id,
                  fromWeek: c.fromWeek,
                  toWeek: c.toWeek,
                  modality: c.modality,
                  targetMinutes: Value(c.targetMinutes),
                  warmupMinutes: Value(c.warmupMinutes),
                  cooldownMinutes: Value(c.cooldownMinutes),
                  repeats: Value(c.repeats),
                  workSeconds: Value(c.workSeconds),
                  recoverySeconds: Value(c.recoverySeconds),
                  description: c.description,
                ),
              );
        }
      }
      return program.id;
    });
  }

  /// Sets the start date, marks the program active and generates its
  /// calendar for the current cycle. Any other active program is paused.
  Future<void> activate(String programId, LocalDate start) {
    return _db.transaction(() async {
      final program = await (_db.select(_db.trainingPrograms)
            ..where((p) => p.id.equals(programId)))
          .getSingle();

      final started = await (_db.select(_db.scheduledWorkouts)
            ..where((s) =>
                s.programId.equals(programId) &
                s.cycle.equals(program.cycle) &
                s.status.equalsValue(ScheduledStatus.scheduled).not()))
          .get();
      if (started.isNotEmpty) {
        throw const ForgeException(
            'The current cycle already has recorded sessions; restart the '
            'program instead of changing its start date.');
      }

      await (_db.update(_db.trainingPrograms)
            ..where((p) =>
                p.athleteId.equalsNullable(program.athleteId) &
                p.status.equalsValue(ProgramStatus.active) &
                p.id.isNotValue(programId)))
          .write(TrainingProgramsCompanion(
        status: const Value(ProgramStatus.paused),
        pausedAt: Value(DateTime.now().toUtc()),
        updatedAt: Value(DateTime.now().toUtc()),
      ));

      await (_db.update(_db.trainingPrograms)
            ..where((p) => p.id.equals(programId)))
          .write(TrainingProgramsCompanion(
        startDate: Value(start),
        status: const Value(ProgramStatus.active),
        pausedAt: const Value(null),
        updatedAt: Value(DateTime.now().toUtc()),
      ));

      await (_db.delete(_db.scheduledWorkouts)
            ..where((s) =>
                s.programId.equals(programId) &
                s.cycle.equals(program.cycle)))
          .go();

      final templates = await (_db.select(_db.workoutTemplates)
            ..where((t) => t.programId.equals(programId)))
          .get();
      final byId = {for (final t in templates) t.id: t};
      final slots = const ScheduleGenerator().generate(
        start: start,
        durationWeeks: program.durationWeeks,
        templates: [
          for (final t in templates)
            if (t.sessionType != SessionType.rest)
              TemplateSlot(
                templateId: t.id,
                weekday: t.weekday,
                isLegDemanding: t.isLegDemanding,
              ),
        ],
      );
      await _db.batch((b) {
        b.insertAll(_db.scheduledWorkouts, [
          for (final s in slots)
            ScheduledWorkoutsCompanion.insert(
              programId: programId,
              templateId: Value(s.templateId),
              cycle: program.cycle,
              weekNumber: s.weekNumber,
              nameSnapshot: byId[s.templateId]!.name,
              sessionType: byId[s.templateId]!.sessionType,
              scheduledDate: s.date,
              originalDate: s.date,
              status: ScheduledStatus.scheduled,
            ),
        ]);
      });
    });
  }

  Stream<TrainingProgram?> watchActiveProgram(String athleteId) =>
      (_db.select(_db.trainingPrograms)
            ..where((p) =>
                p.athleteId.equals(athleteId) &
                p.status.equalsValue(ProgramStatus.active))
            ..limit(1))
          .watchSingleOrNull();

  Stream<List<TrainingProgram>> watchPrograms(String athleteId) =>
      (_db.select(_db.trainingPrograms)
            ..where((p) => p.athleteId.equals(athleteId))
            ..orderBy([(p) => OrderingTerm.desc(p.createdAt)]))
          .watch();

  Future<List<TrainingPhase>> phases(String programId) =>
      (_db.select(_db.trainingPhases)
            ..where((p) => p.programId.equals(programId))
            ..orderBy([(p) => OrderingTerm.asc(p.phaseNumber)]))
          .get();

  Future<List<WeekRule>> weekRules(String programId) async {
    final query = _db.select(_db.trainingWeeks).join([
      innerJoin(_db.trainingPhases,
          _db.trainingPhases.id.equalsExp(_db.trainingWeeks.phaseId)),
    ])
      ..where(_db.trainingWeeks.programId.equals(programId))
      ..orderBy([OrderingTerm.asc(_db.trainingWeeks.weekNumber)]);
    return [
      for (final row in await query.get())
        _toRule(row.readTable(_db.trainingWeeks),
            row.readTable(_db.trainingPhases).phaseNumber),
    ];
  }

  Stream<List<ScheduledWorkout>> watchSchedule(String programId, int cycle) =>
      (_db.select(_db.scheduledWorkouts)
            ..where((s) => s.programId.equals(programId) & s.cycle.equals(cycle))
            ..orderBy([(s) => OrderingTerm.asc(s.scheduledDate)]))
          .watch();

  Future<WorkoutTemplate?> template(String id) =>
      (_db.select(_db.workoutTemplates)..where((t) => t.id.equals(id)))
          .getSingleOrNull();

  Future<List<WorkoutTemplateExercise>> templateExercises(String templateId) =>
      (_db.select(_db.workoutTemplateExercises)
            ..where((e) => e.templateId.equals(templateId))
            ..orderBy([(e) => OrderingTerm.asc(e.sortOrder)]))
          .get();

  Future<List<CardioPrescription>> cardioFor(String templateId, int week) =>
      (_db.select(_db.cardioPrescriptions)
            ..where((c) =>
                c.templateId.equals(templateId) &
                c.fromWeek.isSmallerOrEqualValue(week) &
                c.toWeek.isBiggerOrEqualValue(week)))
          .get();

  /// Resolves what [templateId] prescribes in program week [weekNumber].
  Future<SessionPlan?> planFor(String templateId, int weekNumber) async {
    final t = await template(templateId);
    if (t == null) return null;
    final rules = await weekRules(t.programId);
    final week = rules.where((r) => r.weekNumber == weekNumber).firstOrNull;

    final query = _db.select(_db.workoutTemplateExercises).join([
      leftOuterJoin(_db.exercises,
          _db.exercises.id.equalsExp(_db.workoutTemplateExercises.exerciseId)),
      leftOuterJoin(
          _db.mobilityExercises,
          _db.mobilityExercises.id
              .equalsExp(_db.workoutTemplateExercises.mobilityExerciseId)),
    ])
      ..where(_db.workoutTemplateExercises.templateId.equals(templateId))
      ..orderBy([OrderingTerm.asc(_db.workoutTemplateExercises.sortOrder)]);

    final inputs = <TemplateExerciseInput>[];
    for (final row in await query.get()) {
      final te = row.readTable(_db.workoutTemplateExercises);
      final ex = row.readTableOrNull(_db.exercises);
      final mob = row.readTableOrNull(_db.mobilityExercises);
      inputs.add(TemplateExerciseInput(
        templateExerciseId: te.id,
        exerciseId: ex?.id ?? mob!.id,
        name: ex?.name ?? mob!.name,
        isMobility: mob != null,
        template: toPrescription(te),
        loadType: ex?.loadType,
        notes: te.notes,
      ));
    }

    final cardio = await cardioFor(templateId, weekNumber);
    return const SessionPlanner().plan(
      name: t.name,
      focus: t.focus,
      notes: t.notes,
      type: t.sessionType,
      weekNumber: weekNumber,
      week: week,
      exercises: inputs,
      cardio: [
        for (final c in cardio)
          PlannedCardio(
            modality: c.modality,
            description: c.description,
            targetMinutes: c.targetMinutes,
            warmupMinutes: c.warmupMinutes,
            cooldownMinutes: c.cooldownMinutes,
            repeats: c.repeats,
            workSeconds: c.workSeconds,
            recoverySeconds: c.recoverySeconds,
          ),
      ],
    );
  }

  static WeekRule _toRule(TrainingWeek w, int phaseNumber) => WeekRule(
        weekNumber: w.weekNumber,
        phaseNumber: phaseNumber,
        mainSetsMin: w.mainSetsMin,
        mainSetsMax: w.mainSetsMax,
        mainRepsMin: w.mainRepsMin,
        mainRepsMax: w.mainRepsMax,
        rirMin: w.rirMin,
        rirMax: w.rirMax,
        accessorySetsCap: w.accessorySetsCap,
        isDeload: w.isDeload,
        cardioTargetMinutes: w.cardioTargetMinutes,
        notes: w.notes,
      );

  static PrescriptionTemplate toPrescription(WorkoutTemplateExercise e) =>
      PrescriptionTemplate(
        role: e.role,
        baseSets: e.baseSets,
        baseRepsMin: e.baseRepsMin,
        baseRepsMax: e.baseRepsMax,
        durationSeconds: e.durationSeconds,
        distanceMeters: e.distanceMeters,
        restSeconds: e.restSeconds,
        perSide: e.perSide,
        fromWeek: e.fromWeek,
        toWeek: e.toWeek,
      );
}
