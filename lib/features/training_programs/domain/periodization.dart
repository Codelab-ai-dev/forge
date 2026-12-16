import '../../../shared/models/enums.dart';

/// Week-level rules of a program (sets, reps and RIR for main lifts).
class WeekRule {
  const WeekRule({
    required this.weekNumber,
    required this.phaseNumber,
    required this.mainSetsMin,
    required this.mainSetsMax,
    required this.mainRepsMin,
    required this.mainRepsMax,
    required this.rirMin,
    required this.rirMax,
    required this.accessorySetsCap,
    this.isDeload = false,
    this.cardioTargetMinutes,
    this.notes,
  });

  final int weekNumber;
  final int phaseNumber;
  final int mainSetsMin;
  final int mainSetsMax;
  final int mainRepsMin;
  final int mainRepsMax;
  final int rirMin;
  final int rirMax;
  final int accessorySetsCap;
  final bool isDeload;
  final int? cardioTargetMinutes;
  final String? notes;
}

/// Target prescription of one exercise inside a workout template.
class PrescriptionTemplate {
  const PrescriptionTemplate({
    required this.role,
    required this.baseSets,
    this.baseRepsMin,
    this.baseRepsMax,
    this.durationSeconds,
    this.distanceMeters,
    this.restSeconds,
    this.perSide = false,
    this.fromWeek,
    this.toWeek,
  });

  final PrescriptionRole role;
  final int baseSets;
  final int? baseRepsMin;
  final int? baseRepsMax;
  final int? durationSeconds;
  final int? distanceMeters;
  final int? restSeconds;
  final bool perSide;
  final int? fromWeek;
  final int? toWeek;

  bool isActiveInWeek(int week) =>
      (fromWeek == null || week >= fromWeek!) &&
      (toWeek == null || week <= toWeek!);
}

/// Why the engine produced a given value; localized by the UI.
enum PrescriptionNote {
  /// Sets, reps and RIR taken from the week rule (primary lifts).
  weekRuleApplied,

  /// The week allows more sets only if the volume is tolerated.
  extraSetsIfTolerated,

  /// Sets reduced from the template target to the week's cap.
  setsCappedByWeek,

  /// Template reps kept; only sets and RIR follow the week.
  templateRepsKept,

  /// Deload week: reduced volume and higher RIR.
  deloadWeek,
}

class ResolvedPrescription {
  const ResolvedPrescription({
    required this.sets,
    required this.optionalExtraSets,
    required this.repsMin,
    required this.repsMax,
    required this.rirMin,
    required this.rirMax,
    required this.restSeconds,
    required this.durationSeconds,
    required this.distanceMeters,
    required this.perSide,
    required this.notes,
  });

  final int sets;

  /// Additional sets the week permits when recovery allows it. Never
  /// prescribed by default.
  final int optionalExtraSets;
  final int? repsMin;
  final int? repsMax;
  final int? rirMin;
  final int? rirMax;
  final int? restSeconds;
  final int? durationSeconds;
  final int? distanceMeters;
  final bool perSide;
  final List<PrescriptionNote> notes;
}

/// Adapts template targets to the current program week.
///
/// - primary: sets, reps and RIR from the week; prescribes the minimum sets.
/// - secondary: template reps; sets from the week but never above the
///   template target; RIR from the week.
/// - accessory: template reps; sets capped by the week; RIR from the week.
///
/// Mobility work is not periodized and should not be passed here.
class PeriodizationEngine {
  const PeriodizationEngine();

  /// Returns null when the prescription does not apply to [week].
  ResolvedPrescription? resolve(PrescriptionTemplate template, WeekRule week) {
    if (!template.isActiveInWeek(week.weekNumber)) return null;

    final notes = <PrescriptionNote>[];
    if (week.isDeload) notes.add(PrescriptionNote.deloadWeek);

    late int sets;
    var extra = 0;
    int? repsMin = template.baseRepsMin;
    int? repsMax = template.baseRepsMax;

    switch (template.role) {
      case PrescriptionRole.primary:
        sets = week.mainSetsMin;
        extra = week.mainSetsMax - week.mainSetsMin;
        repsMin = week.mainRepsMin;
        repsMax = week.mainRepsMax;
        notes.add(PrescriptionNote.weekRuleApplied);
      case PrescriptionRole.secondary:
        sets = _min(week.mainSetsMin, template.baseSets);
        extra = _min(week.mainSetsMax, template.baseSets) - sets;
        if (sets < template.baseSets) notes.add(PrescriptionNote.setsCappedByWeek);
        notes.add(PrescriptionNote.templateRepsKept);
      case PrescriptionRole.accessory:
        sets = _min(template.baseSets, week.accessorySetsCap);
        if (sets < template.baseSets) notes.add(PrescriptionNote.setsCappedByWeek);
        notes.add(PrescriptionNote.templateRepsKept);
    }
    if (extra > 0) notes.add(PrescriptionNote.extraSetsIfTolerated);

    return ResolvedPrescription(
      sets: sets,
      optionalExtraSets: extra < 0 ? 0 : extra,
      repsMin: repsMin,
      repsMax: repsMax,
      rirMin: week.rirMin,
      rirMax: week.rirMax,
      restSeconds: template.restSeconds,
      durationSeconds: template.durationSeconds,
      distanceMeters: template.distanceMeters,
      perSide: template.perSide,
      notes: List.unmodifiable(notes),
    );
  }

  static int _min(int a, int b) => a < b ? a : b;
}
