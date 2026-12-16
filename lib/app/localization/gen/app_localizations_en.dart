// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FORGE';

  @override
  String get appTagline => 'Strength, performance & recovery';

  @override
  String get actionBack => 'Back';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionSave => 'Save';

  @override
  String get navHome => 'Home';

  @override
  String get navTrain => 'Train';

  @override
  String get navProgress => 'Progress';

  @override
  String get navRecovery => 'Recovery';

  @override
  String get navProfile => 'Profile';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String saveFailed(String error) {
    return 'Could not save: $error';
  }

  @override
  String get notFound => 'Not found';

  @override
  String get noDataYet => 'No data yet';

  @override
  String get search => 'Search';

  @override
  String get disclaimer =>
      'FORGE offers practical training guidance. It is not a medical device and does not replace assessment by a health professional.';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get onboardingWelcomeBody =>
      'Everything is stored on this phone. No accounts, no server and no internet connection needed.';

  @override
  String get onboardingProfileTitle => 'Your profile';

  @override
  String get onboardingProfileBody =>
      'Suggested starting values. Change them now or later.';

  @override
  String get onboardingProgramTitle => 'Starting program';

  @override
  String get onboardingProgramBody =>
      'The calendar starts on the date you choose, not when the app is installed.';

  @override
  String get onboardingNoProgram => 'Start without a program';

  @override
  String get onboardingNoProgramHint => 'You can activate one later.';

  @override
  String get onboardingStartDate => 'Start date';

  @override
  String get onboardingFirstSession => 'First session';

  @override
  String get onboardingEndsOn => 'Ends';

  @override
  String get onboardingFinish => 'Create profile';

  @override
  String get defaultExperienceNotes =>
      'Previous sports training; returning after a break.';

  @override
  String programSummary(int weeks, int phases, int sessions) {
    return '$weeks weeks · $phases phases · $sessions sessions per week';
  }

  @override
  String get fieldName => 'Name';

  @override
  String get fieldBirthYear => 'Birth year';

  @override
  String get fieldHeightCm => 'Height (cm)';

  @override
  String get fieldWeightKg => 'Current weight (kg)';

  @override
  String get fieldWeightHelper => 'Saved as your first body measurement.';

  @override
  String get fieldExperience => 'Experience';

  @override
  String get fieldExperienceNotes => 'Experience notes';

  @override
  String get fieldGymDays => 'Gym days per week';

  @override
  String get fieldCardioBaseline => 'Cardio fitness';

  @override
  String get fieldCurrentSport => 'Current sport';

  @override
  String get fieldInjuries => 'Injuries or discomfort';

  @override
  String get fieldNoneHint => 'None';

  @override
  String get fieldGoals => 'Goals';

  @override
  String get validationRequired => 'Required';

  @override
  String validationRange(int min, int max) {
    return 'Between $min and $max';
  }

  @override
  String daysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days per week',
      one: '1 day per week',
    );
    return '$_temp0';
  }

  @override
  String get goalStrength => 'Strength';

  @override
  String get goalHypertrophy => 'Hypertrophy';

  @override
  String get goalPerformance => 'Performance';

  @override
  String get goalSoccer => 'Soccer preparation';

  @override
  String get experienceBeginner => 'Beginner';

  @override
  String get experienceReturning => 'Returning after a break';

  @override
  String get experienceIntermediate => 'Intermediate';

  @override
  String get experienceAdvanced => 'Advanced';

  @override
  String get cardioLow => 'Low';

  @override
  String get cardioModerate => 'Moderate';

  @override
  String get cardioHigh => 'High';

  @override
  String greeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get dashboardProgram => 'Program';

  @override
  String get dashboardNoProgram => 'No active program';

  @override
  String dashboardWeekOf(int week, int total) {
    return 'Week $week of $total';
  }

  @override
  String dashboardStartsIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Starts in $days days',
      one: 'Starts tomorrow',
      zero: 'Starts today',
    );
    return '$_temp0';
  }

  @override
  String get dashboardProgramFinished => 'Program completed';

  @override
  String dashboardElapsed(int percent) {
    return '$percent% of the program elapsed';
  }

  @override
  String get dashboardSessionsDone => 'sessions completed';

  @override
  String dashboardWeeksLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'weeks left',
      one: 'week left',
    );
    return '$_temp0';
  }

  @override
  String dashboardNextSession(String name, String date) {
    return 'Next: $name · $date';
  }

  @override
  String get dashboardToday => 'Today';

  @override
  String get dashboardRestDay => 'No session scheduled today';

  @override
  String dashboardExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'exercises',
      one: 'exercise',
    );
    return '$_temp0';
  }

  @override
  String get dashboardThisWeek => 'This week';

  @override
  String get adherence => 'adherence';

  @override
  String get bodyWeight => 'Body weight';

  @override
  String get targetRir => 'target RIR';

  @override
  String get unitMinutes => 'min';

  @override
  String phaseLabel(int number, String name) {
    return 'Phase $number · $name';
  }

  @override
  String get sessionTypeStrength => 'Strength';

  @override
  String get sessionTypeMobility => 'Mobility';

  @override
  String get sessionTypeConditioning => 'Conditioning';

  @override
  String get sessionTypeSoccer => 'Soccer';

  @override
  String get sessionTypeRest => 'Rest';

  @override
  String get statusScheduled => 'Pending';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusPartial => 'Partial';

  @override
  String get statusSkipped => 'Skipped';

  @override
  String get programStatusDraft => 'Draft';

  @override
  String get programStatusActive => 'Active';

  @override
  String get programStatusPaused => 'Paused';

  @override
  String get programStatusCompleted => 'Completed';

  @override
  String get programStatusArchived => 'Archived';

  @override
  String get rolePrimary => 'MAIN LIFT';

  @override
  String get roleSecondary => 'SECONDARY';

  @override
  String get roleAccessory => 'ACCESSORY';

  @override
  String get trainNoProgramHint => 'Activate a program to see your calendar.';

  @override
  String get previousWeek => 'Previous week';

  @override
  String get nextWeek => 'Next week';

  @override
  String get sessionPlanTitle => 'Session';

  @override
  String get sessionPlanMissing => 'Template unavailable';

  @override
  String get sessionPlanMissingHint =>
      'This session\'s template was deleted. Recorded history is kept.';

  @override
  String weekNumber(int week) {
    return 'Week $week';
  }

  @override
  String get deloadWeek => 'Deload week';

  @override
  String get cardio => 'Cardio';

  @override
  String get cardioTolerance => 'Guideline volumes, subject to tolerance.';

  @override
  String get prescriptionDisclaimer =>
      'Prescriptions are practical guidelines, not a clinically validated algorithm. Reduce sets, load or volume according to how you actually recover.';

  @override
  String get perSide => 'per side';

  @override
  String get rir => 'RIR';

  @override
  String restSeconds(String time) {
    return 'rest $time';
  }

  @override
  String optionalExtraSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count optional sets if the volume is tolerated',
      one: '+1 optional set if the volume is tolerated',
    );
    return '$_temp0';
  }

  @override
  String get noteWeekRuleApplied => 'Sets, reps and RIR from the program week';

  @override
  String get noteSetsCapped => 'Sets reduced to this week\'s cap';

  @override
  String get noteTemplateReps => 'Template reps; sets and RIR from the week';

  @override
  String get programsTitle => 'Programs';

  @override
  String get programTitle => 'Program';

  @override
  String get programsEmpty => 'No programs';

  @override
  String get programsEmptyHint =>
      'Creating and editing programs arrives in the next development phase.';

  @override
  String weeksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String weeksRange(int from, int to) {
    return 'Weeks $from–$to';
  }

  @override
  String startsOn(String date) {
    return 'Start: $date';
  }

  @override
  String get libraryTitle => 'Exercise library';

  @override
  String get libraryStrength => 'Strength';

  @override
  String get libraryMobility => 'Mobility';

  @override
  String get libraryDetails => 'Details';

  @override
  String get primaryMuscles => 'Primary muscles';

  @override
  String get secondaryMuscles => 'Secondary muscles';

  @override
  String get loadRecording => 'Load recording';

  @override
  String get unilateral => 'Unilateral';

  @override
  String get unilateralHint => 'Load and reps are recorded per side.';

  @override
  String get oneRepMaxEstimate => 'Estimated 1RM';

  @override
  String get oneRepMaxAllowed =>
      'Calculated (Epley) on suitable sets; it is an estimate.';

  @override
  String get oneRepMaxNotAllowed =>
      'Not calculated: the load is not comparable.';

  @override
  String get instructions => 'Instructions';

  @override
  String get initialDosage => 'Initial dosage';

  @override
  String get commonErrors => 'Common mistakes';

  @override
  String get variants => 'Variants';

  @override
  String get reference => 'Reference';

  @override
  String get zone => 'Area';

  @override
  String get level => 'Level';

  @override
  String get levelBasic => 'Basic';

  @override
  String get levelIntermediate => 'Intermediate';

  @override
  String get levelAdvanced => 'Advanced';

  @override
  String get loadBarbellTotal => 'Total load (bar included)';

  @override
  String get loadDumbbellEach => 'Per dumbbell';

  @override
  String get loadMachine => 'Machine / cable';

  @override
  String get loadBodyweight => 'Body weight';

  @override
  String get loadBodyweightAssisted => 'Assistance (less is harder)';

  @override
  String get loadBodyweightPlusLoad => 'Body weight + added load';

  @override
  String get loadBand => 'Band / no comparable scale';

  @override
  String get regionUpper => 'Upper body';

  @override
  String get regionLower => 'Lower body';

  @override
  String get regionCore => 'Core';

  @override
  String get regionFullBody => 'Full body';

  @override
  String get muscleQuads => 'quads';

  @override
  String get muscleGlutes => 'glutes';

  @override
  String get muscleHamstrings => 'hamstrings';

  @override
  String get muscleAdductors => 'adductors';

  @override
  String get muscleCalves => 'calves';

  @override
  String get muscleLowerBack => 'lower back';

  @override
  String get muscleChest => 'chest';

  @override
  String get muscleLats => 'lats';

  @override
  String get muscleUpperBack => 'upper back';

  @override
  String get muscleShoulders => 'shoulders';

  @override
  String get muscleRearDelts => 'rear delts';

  @override
  String get muscleBiceps => 'biceps';

  @override
  String get muscleTriceps => 'triceps';

  @override
  String get muscleCore => 'core';

  @override
  String get muscleForearms => 'forearms';

  @override
  String get muscleTraps => 'traps';

  @override
  String get profileAthlete => 'Athlete';

  @override
  String get profileAge => 'years';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get progressEmpty =>
      'Charts will show only real records once you log workouts. Session logging arrives in the next development phase.';

  @override
  String get recoveryEmpty =>
      'The daily sleep, energy and fatigue check-in arrives in an upcoming development phase.';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionPause => 'Pause';

  @override
  String get actionResume => 'Resume';

  @override
  String get liveStart => 'Start workout';

  @override
  String get liveResume => 'Resume workout';

  @override
  String get liveFinish => 'Finish';

  @override
  String get liveFinishTitle => 'Finish the session?';

  @override
  String liveFinishBody(int done, int target) {
    return '$done of $target sets logged. Pending sets will be marked as skipped.';
  }

  @override
  String get liveDiscard => 'Discard session';

  @override
  String get liveDiscardBody =>
      'The session is cancelled and the day becomes pending again. Logged sets stay in history.';

  @override
  String get liveEmpty => 'This session has no strength exercises to log.';

  @override
  String get liveCompleted => 'Session completed';

  @override
  String get livePartial => 'Session saved as partial';

  @override
  String setsProgress(int done, int total) {
    return '$done/$total sets';
  }

  @override
  String logSet(int n) {
    return 'Log set $n';
  }

  @override
  String get logExtraSet => 'Log extra set';

  @override
  String fieldWeight(String unit) {
    return 'Weight ($unit)';
  }

  @override
  String get fieldReps => 'Reps';

  @override
  String get fieldSeconds => 'Seconds';

  @override
  String get fieldMeters => 'Meters';

  @override
  String lastTime(String weight) {
    return 'Last time: $weight';
  }

  @override
  String undoSet(int n) {
    return 'Undo set $n';
  }

  @override
  String get restTitle => 'Rest';

  @override
  String get restOver => 'Rest is over!';

  @override
  String get restSkip => 'Skip';

  @override
  String restStart(String time) {
    return 'Rest $time';
  }

  @override
  String restAlertBody(String name) {
    return 'Back to $name';
  }

  @override
  String get timerPaused => 'Paused';

  @override
  String get cardioStart => 'Start timer';

  @override
  String get cardioResume => 'Resume cardio';

  @override
  String get cardioActivity => 'Activity';

  @override
  String get modalityWalk => 'Walk';

  @override
  String get modalityRun => 'Run';

  @override
  String get modalityBike => 'Bike';

  @override
  String get modalityElliptical => 'Elliptical';

  @override
  String get modalityRower => 'Rower';

  @override
  String get modalityOther => 'Other';

  @override
  String get cardioGoal => 'Goal';

  @override
  String get cardioGoalFree => 'Open';

  @override
  String cardioRemaining(String time) {
    return '$time left';
  }

  @override
  String get cardioGoalReached => 'Goal reached';

  @override
  String cardioGoalAlert(int minutes) {
    return '$minutes min goal reached';
  }

  @override
  String get cardioFinish => 'Finish and save';

  @override
  String get cardioDistance => 'Distance in km (optional)';

  @override
  String get cardioRpe => 'Perceived effort (1–10)';

  @override
  String get cardioTooShort => 'No time recorded yet.';

  @override
  String cardioSaved(String time) {
    return 'Cardio saved: $time';
  }

  @override
  String cardioLogged(String time, String activity) {
    return 'Logged: $time · $activity';
  }

  @override
  String get intervalWarmup => 'Warm-up';

  @override
  String get intervalWork => 'Work';

  @override
  String get intervalRecovery => 'Recovery';

  @override
  String get intervalCooldown => 'Cool-down';

  @override
  String intervalRound(int n, int total) {
    return 'Round $n of $total';
  }

  @override
  String intervalNext(String step) {
    return 'Next: $step';
  }

  @override
  String get intervalsDone => 'Intervals completed. Keep going or save.';

  @override
  String get fieldWeightUnit => 'Gym weight unit';

  @override
  String get converterTitle => 'kg ↔ lb converter';

  @override
  String get converterInput => 'Weight';

  @override
  String converterLoadable(String value) {
    return 'Rounded to plates: $value';
  }
}
