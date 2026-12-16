import '../../../shared/models/enums.dart';
import 'duration_estimator.dart';
import 'periodization.dart';

class PlannedExercise {
  const PlannedExercise({
    required this.templateExerciseId,
    required this.exerciseId,
    required this.name,
    required this.isMobility,
    required this.role,
    required this.prescription,
    this.loadType,
    this.notes,
  });

  final String templateExerciseId;
  final String exerciseId;
  final String name;
  final bool isMobility;
  final PrescriptionRole role;
  final ResolvedPrescription prescription;
  final LoadType? loadType;
  final String? notes;
}

class PlannedCardio {
  const PlannedCardio({
    required this.modality,
    required this.description,
    this.targetMinutes,
    this.warmupMinutes,
    this.cooldownMinutes,
    this.repeats,
    this.workSeconds,
    this.recoverySeconds,
  });

  final CardioModality modality;
  final String description;
  final int? targetMinutes;
  final int? warmupMinutes;
  final int? cooldownMinutes;
  final int? repeats;
  final int? workSeconds;
  final int? recoverySeconds;
}

class SessionPlan {
  const SessionPlan({
    required this.name,
    required this.type,
    required this.weekNumber,
    required this.week,
    required this.exercises,
    required this.cardio,
    required this.estimatedMinutes,
    this.focus,
    this.notes,
  });

  final String name;
  final String? focus;
  final SessionType type;
  final int weekNumber;
  final WeekRule? week;
  final List<PlannedExercise> exercises;
  final List<PlannedCardio> cardio;

  /// Null when the plan has nothing to time (e.g. cardio "per tolerance").
  final int? estimatedMinutes;
  final String? notes;

  /// Target RIR shown for the session; only meaningful for strength work.
  (int, int)? get targetRir =>
      type == SessionType.strength && week != null
          ? (week!.rirMin, week!.rirMax)
          : null;
}

/// Raw template row with display data, as read from storage.
class TemplateExerciseInput {
  const TemplateExerciseInput({
    required this.templateExerciseId,
    required this.exerciseId,
    required this.name,
    required this.isMobility,
    required this.template,
    this.loadType,
    this.notes,
  });

  final String templateExerciseId;
  final String exerciseId;
  final String name;
  final bool isMobility;
  final PrescriptionTemplate template;
  final LoadType? loadType;
  final String? notes;
}

class SessionPlanner {
  const SessionPlanner({
    this.engine = const PeriodizationEngine(),
    this.estimator = const DurationEstimator(),
  });

  final PeriodizationEngine engine;
  final DurationEstimator estimator;

  SessionPlan plan({
    required String name,
    String? focus,
    String? notes,
    required SessionType type,
    required int weekNumber,
    required WeekRule? week,
    required List<TemplateExerciseInput> exercises,
    required List<PlannedCardio> cardio,
  }) {
    final planned = <PlannedExercise>[];
    for (final e in exercises) {
      if (!e.template.isActiveInWeek(weekNumber)) continue;
      final ResolvedPrescription? resolved;
      if (e.isMobility || week == null) {
        resolved = _unperiodized(e.template);
      } else {
        resolved = engine.resolve(e.template, week);
      }
      if (resolved == null) continue;
      planned.add(PlannedExercise(
        templateExerciseId: e.templateExerciseId,
        exerciseId: e.exerciseId,
        name: e.name,
        isMobility: e.isMobility,
        role: e.template.role,
        prescription: resolved,
        loadType: e.loadType,
        notes: e.notes,
      ));
    }

    final cardioKnown = cardio.every((c) => c.targetMinutes != null);
    final cardioMinutes =
        cardio.fold<int>(0, (sum, c) => sum + (c.targetMinutes ?? 0));
    int? minutes;
    switch (type) {
      case SessionType.strength:
        minutes = planned.isEmpty
            ? null
            : estimator.strengthMinutes(
                planned.map((p) => p.prescription),
                cardioMinutes: cardioMinutes,
              );
      case SessionType.mobility:
        minutes = estimator.mobilityMinutes(exercises
            .where((e) => e.template.isActiveInWeek(weekNumber))
            .map((e) => e.template));
      case SessionType.conditioning:
      case SessionType.soccer:
        minutes = cardio.isNotEmpty && cardioKnown ? cardioMinutes : null;
      case SessionType.rest:
        minutes = null;
    }

    return SessionPlan(
      name: name,
      focus: focus,
      notes: notes,
      type: type,
      weekNumber: weekNumber,
      week: week,
      exercises: planned,
      cardio: cardio,
      estimatedMinutes: minutes,
    );
  }

  static ResolvedPrescription _unperiodized(PrescriptionTemplate t) =>
      ResolvedPrescription(
        sets: t.baseSets,
        optionalExtraSets: 0,
        repsMin: t.baseRepsMin,
        repsMax: t.baseRepsMax,
        rirMin: null,
        rirMax: null,
        restSeconds: t.restSeconds,
        durationSeconds: t.durationSeconds,
        distanceMeters: t.distanceMeters,
        perSide: t.perSide,
        notes: const [],
      );
}
