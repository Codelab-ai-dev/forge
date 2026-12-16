import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../core/utils/local_date.dart';
import '../../shared/models/enums.dart';
import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  String get localeName => l10n.localeName;

  /// "jue 22 oct"
  String shortDate(LocalDate d) =>
      DateFormat.MMMEd(localeName).format(d.toLocalDateTime());

  /// "jueves, 22 de octubre de 2026"
  String longDate(LocalDate d) =>
      DateFormat.yMMMMEEEEd(localeName).format(d.toLocalDateTime());

  String weekdayName(int isoWeekday) => DateFormat.EEEE(localeName)
      .format(DateTime(2024, 1, isoWeekday)); // 2024-01-01 is a Monday

  /// Up to [decimals] fraction digits, without trailing zeros ("84", "84,5").
  String number(num value, {int decimals = 0}) => (NumberFormat.decimalPattern(
        localeName,
      )..maximumFractionDigits = decimals)
          .format(value);
}

/// Localized labels for enums and stable keys stored in the database.
extension EnumLabels on AppLocalizations {
  String experience(ExperienceLevel v) => switch (v) {
        ExperienceLevel.beginner => experienceBeginner,
        ExperienceLevel.returning => experienceReturning,
        ExperienceLevel.intermediate => experienceIntermediate,
        ExperienceLevel.advanced => experienceAdvanced,
      };

  String cardioBaseline(CardioBaseline v) => switch (v) {
        CardioBaseline.low => cardioLow,
        CardioBaseline.moderate => cardioModerate,
        CardioBaseline.high => cardioHigh,
      };

  String sessionType(SessionType v) => switch (v) {
        SessionType.strength => sessionTypeStrength,
        SessionType.mobility => sessionTypeMobility,
        SessionType.conditioning => sessionTypeConditioning,
        SessionType.soccer => sessionTypeSoccer,
        SessionType.rest => sessionTypeRest,
      };

  String scheduledStatus(ScheduledStatus v) => switch (v) {
        ScheduledStatus.scheduled => statusScheduled,
        ScheduledStatus.inProgress => statusInProgress,
        ScheduledStatus.completed => statusCompleted,
        ScheduledStatus.partial => statusPartial,
        ScheduledStatus.skipped => statusSkipped,
      };

  String programStatus(ProgramStatus v) => switch (v) {
        ProgramStatus.draft => programStatusDraft,
        ProgramStatus.active => programStatusActive,
        ProgramStatus.paused => programStatusPaused,
        ProgramStatus.completed => programStatusCompleted,
        ProgramStatus.archived => programStatusArchived,
      };

  String role(PrescriptionRole v) => switch (v) {
        PrescriptionRole.primary => rolePrimary,
        PrescriptionRole.secondary => roleSecondary,
        PrescriptionRole.accessory => roleAccessory,
      };

  String loadType(LoadType v) => switch (v) {
        LoadType.barbellTotal => loadBarbellTotal,
        LoadType.dumbbellEach => loadDumbbellEach,
        LoadType.machine => loadMachine,
        LoadType.bodyweight => loadBodyweight,
        LoadType.bodyweightAssisted => loadBodyweightAssisted,
        LoadType.bodyweightPlusLoad => loadBodyweightPlusLoad,
        LoadType.band => loadBand,
      };

  String bodyRegion(BodyRegion v) => switch (v) {
        BodyRegion.upper => regionUpper,
        BodyRegion.lower => regionLower,
        BodyRegion.core => regionCore,
        BodyRegion.fullBody => regionFullBody,
      };

  String mobilityLevel(MobilityLevel v) => switch (v) {
        MobilityLevel.basic => levelBasic,
        MobilityLevel.intermediate => levelIntermediate,
        MobilityLevel.advanced => levelAdvanced,
      };

  String cardioModality(CardioModality v) => switch (v) {
        CardioModality.walk => modalityWalk,
        CardioModality.run => modalityRun,
        CardioModality.bike => modalityBike,
        CardioModality.elliptical => modalityElliptical,
        CardioModality.rower => modalityRower,
        CardioModality.other => modalityOther,
      };

  String intervalKind(IntervalKind v) => switch (v) {
        IntervalKind.warmup => intervalWarmup,
        IntervalKind.work => intervalWork,
        IntervalKind.recovery => intervalRecovery,
        IntervalKind.cooldown => intervalCooldown,
      };

  String muscleGroup(String key) => switch (key) {
        'quads' => muscleQuads,
        'glutes' => muscleGlutes,
        'hamstrings' => muscleHamstrings,
        'adductors' => muscleAdductors,
        'calves' => muscleCalves,
        'lower_back' => muscleLowerBack,
        'chest' => muscleChest,
        'lats' => muscleLats,
        'upper_back' => muscleUpperBack,
        'shoulders' => muscleShoulders,
        'rear_delts' => muscleRearDelts,
        'biceps' => muscleBiceps,
        'triceps' => muscleTriceps,
        'core' => muscleCore,
        'forearms' => muscleForearms,
        'traps' => muscleTraps,
        _ => key,
      };
}
