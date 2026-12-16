/// Enums shared between the domain layer and persistence.
///
/// Stored by name (`textEnum`), so values can be reordered but must not be
/// renamed without a migration.
library;

enum ExperienceLevel { beginner, returning, intermediate, advanced }

enum CardioBaseline { low, moderate, high }

enum WeightUnit { kg, lb }

enum ProgramStatus { draft, active, paused, completed, archived }

enum SessionType { strength, mobility, conditioning, soccer, rest }

enum PrescriptionRole { primary, secondary, accessory }

enum ExerciseCategory { strength, core, carry, plyometric, cardio }

enum BodyRegion { upper, lower, core, fullBody }

/// How the load of an exercise is recorded; determines what can be compared
/// and summed.
enum LoadType {
  /// Total load on a barbell or trap bar, bar included.
  barbellTotal,

  /// Load of each dumbbell or kettlebell.
  dumbbellEach,

  /// Selected weight on a machine stack or plate-loaded machine.
  machine,

  /// Body weight only; reps are the measure.
  bodyweight,

  /// Assistance subtracted from body weight (assisted pull-up, nordic).
  bodyweightAssisted,

  /// External load added to body weight.
  bodyweightPlusLoad,

  /// Elastic band or cable without a comparable load scale.
  band,
}

enum ScheduledStatus { scheduled, inProgress, completed, partial, skipped }

enum WorkoutSessionStatus { inProgress, paused, completed, partial, cancelled }

enum SetType { warmup, approach, working, backoff, failure }

enum SetStatus { planned, completed, skipped }

enum CardioModality { walk, run, bike, elliptical, rower, other }

enum IntervalKind { warmup, work, recovery, cooldown }

enum SoccerSessionKind {
  acceleration,
  changeOfDirection,
  sprints,
  runningTechnique,
  lowPlyometrics,
  intermittentRunning,
  ballWork,
  teamTraining,
  smallSidedGames,
}

enum SprintDrill {
  acceleration10m,
  acceleration20m,
  deceleration,
  changeOfDirection,
  sprint,
  jump,
}

enum MobilityLevel { basic, intermediate, advanced }

enum RecoveryStatus { normal, caution, priorityRecovery }

enum RecoveryDecision { followed, modified, ignored }

enum PersonalRecordType { maxWeight, estimatedOneRepMax, maxRepsAtWeight }

enum RecommendationKind { increase, hold, decrease, reduceSets }

enum RecommendationStatus { pending, accepted, rejected }
