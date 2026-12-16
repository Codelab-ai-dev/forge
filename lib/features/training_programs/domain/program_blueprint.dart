import '../../../shared/models/enums.dart';
import 'periodization.dart';

/// Declarative description of a program, used to seed the database. Once
/// imported, the program lives in SQLite and is fully editable.
class ProgramBlueprint {
  const ProgramBlueprint({
    required this.key,
    required this.name,
    required this.description,
    required this.goals,
    required this.durationWeeks,
    required this.phases,
    required this.weeks,
    required this.templates,
  });

  final String key;
  final String name;
  final String description;
  final List<String> goals;
  final int durationWeeks;
  final List<PhaseBlueprint> phases;
  final List<WeekRule> weeks;
  final List<TemplateBlueprint> templates;
}

class PhaseBlueprint {
  const PhaseBlueprint({
    required this.number,
    required this.name,
    required this.goals,
    required this.startWeek,
    required this.endWeek,
  });

  final int number;
  final String name;
  final List<String> goals;
  final int startWeek;
  final int endWeek;
}

class TemplateBlueprint {
  const TemplateBlueprint({
    required this.key,
    required this.name,
    required this.type,
    required this.weekday,
    this.focus,
    this.isLegDemanding = false,
    this.exercises = const [],
    this.cardio = const [],
    this.notes,
  });

  final String key;
  final String name;
  final String? focus;
  final SessionType type;
  final int weekday;
  final bool isLegDemanding;
  final List<TemplateExerciseBlueprint> exercises;
  final List<CardioBlueprint> cardio;
  final String? notes;
}

class TemplateExerciseBlueprint {
  const TemplateExerciseBlueprint.exercise(
    String this.exerciseKey,
    this.prescription, {
    this.notes,
  }) : mobilityKey = null;

  const TemplateExerciseBlueprint.mobility(
    String this.mobilityKey,
    this.prescription, {
    this.notes,
  }) : exerciseKey = null;

  final String? exerciseKey;
  final String? mobilityKey;
  final PrescriptionTemplate prescription;
  final String? notes;
}

class CardioBlueprint {
  const CardioBlueprint({
    required this.fromWeek,
    required this.toWeek,
    required this.modality,
    required this.description,
    this.targetMinutes,
    this.warmupMinutes,
    this.cooldownMinutes,
    this.repeats,
    this.workSeconds,
    this.recoverySeconds,
  });

  final int fromWeek;
  final int toWeek;
  final CardioModality modality;
  final String description;
  final int? targetMinutes;
  final int? warmupMinutes;
  final int? cooldownMinutes;
  final int? repeats;
  final int? workSeconds;
  final int? recoverySeconds;
}

class ExerciseSeed {
  const ExerciseSeed({
    required this.key,
    required this.name,
    required this.category,
    required this.region,
    required this.primaryMuscles,
    required this.loadType,
    required this.instructions,
    this.secondaryMuscles = const [],
    this.isUnilateral = false,
    this.allowsOneRepMaxEstimate = false,
    this.alternatives = const [],
  });

  final String key;
  final String name;
  final ExerciseCategory category;
  final BodyRegion region;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final LoadType loadType;
  final bool isUnilateral;
  final bool allowsOneRepMaxEstimate;
  final String instructions;
  final List<String> alternatives;
}

class MobilitySeed {
  const MobilitySeed({
    required this.key,
    required this.name,
    required this.zone,
    required this.description,
    required this.instructions,
    required this.initialDosage,
    required this.commonErrors,
    required this.variants,
    required this.level,
    this.sourceReference,
  });

  final String key;
  final String name;
  final String zone;
  final String description;
  final String instructions;
  final String initialDosage;
  final String commonErrors;
  final String variants;
  final MobilityLevel level;
  final String? sourceReference;
}
