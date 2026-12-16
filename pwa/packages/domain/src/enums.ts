/**
 * Enums shared by the domain, the API and the database. Stored by name, so
 * values can be reordered but must not be renamed without a migration.
 * Mirrors lib/shared/models/enums.dart in the Flutter app.
 */

const values = <const T extends readonly string[]>(...v: T) => v;

export const ExperienceLevels = values('beginner', 'returning', 'intermediate', 'advanced');
export type ExperienceLevel = (typeof ExperienceLevels)[number];

export const CardioBaselines = values('low', 'moderate', 'high');
export type CardioBaseline = (typeof CardioBaselines)[number];

export const WeightUnits = values('kg', 'lb');
export type WeightUnit = (typeof WeightUnits)[number];

export const ProgramStatuses = values('draft', 'active', 'paused', 'completed', 'archived');
export type ProgramStatus = (typeof ProgramStatuses)[number];

export const SessionTypes = values('strength', 'mobility', 'conditioning', 'soccer', 'rest');
export type SessionType = (typeof SessionTypes)[number];

export const PrescriptionRoles = values('primary', 'secondary', 'accessory');
export type PrescriptionRole = (typeof PrescriptionRoles)[number];

export const ExerciseCategories = values('strength', 'core', 'carry', 'plyometric', 'cardio');
export type ExerciseCategory = (typeof ExerciseCategories)[number];

export const BodyRegions = values('upper', 'lower', 'core', 'fullBody');
export type BodyRegion = (typeof BodyRegions)[number];

/** How the load of an exercise is recorded; decides what can be compared. */
export const LoadTypes = values(
  'barbellTotal',
  'dumbbellEach',
  'machine',
  'bodyweight',
  'bodyweightAssisted',
  'bodyweightPlusLoad',
  'band',
);
export type LoadType = (typeof LoadTypes)[number];

export const ScheduledStatuses = values('scheduled', 'inProgress', 'completed', 'partial', 'skipped');
export type ScheduledStatus = (typeof ScheduledStatuses)[number];

export const WorkoutSessionStatuses = values('inProgress', 'paused', 'completed', 'partial', 'cancelled');
export type WorkoutSessionStatus = (typeof WorkoutSessionStatuses)[number];

export const SetTypes = values('warmup', 'approach', 'working', 'backoff', 'failure');
export type SetType = (typeof SetTypes)[number];

export const SetStatuses = values('planned', 'completed', 'skipped');
export type SetStatus = (typeof SetStatuses)[number];

export const CardioModalities = values('walk', 'run', 'bike', 'elliptical', 'rower', 'other');
export type CardioModality = (typeof CardioModalities)[number];

export const IntervalKinds = values('warmup', 'work', 'recovery', 'cooldown');
export type IntervalKind = (typeof IntervalKinds)[number];

export const SoccerSessionKinds = values(
  'acceleration',
  'changeOfDirection',
  'sprints',
  'runningTechnique',
  'lowPlyometrics',
  'intermittentRunning',
  'ballWork',
  'teamTraining',
  'smallSidedGames',
);
export type SoccerSessionKind = (typeof SoccerSessionKinds)[number];

export const SprintDrills = values(
  'acceleration10m',
  'acceleration20m',
  'deceleration',
  'changeOfDirection',
  'sprint',
  'jump',
);
export type SprintDrill = (typeof SprintDrills)[number];

export const MobilityLevels = values('basic', 'intermediate', 'advanced');
export type MobilityLevel = (typeof MobilityLevels)[number];

export const RecoveryStatuses = values('normal', 'caution', 'priorityRecovery');
export type RecoveryStatus = (typeof RecoveryStatuses)[number];

export const RecoveryDecisions = values('followed', 'modified', 'ignored');
export type RecoveryDecision = (typeof RecoveryDecisions)[number];

export const PersonalRecordTypes = values('maxWeight', 'estimatedOneRepMax', 'maxRepsAtWeight');
export type PersonalRecordType = (typeof PersonalRecordTypes)[number];

export const RecommendationKinds = values('increase', 'hold', 'decrease', 'reduceSets');
export type RecommendationKind = (typeof RecommendationKinds)[number];

export const RecommendationStatuses = values('pending', 'accepted', 'rejected');
export type RecommendationStatus = (typeof RecommendationStatuses)[number];
