import type {
  BodyRegion,
  CardioBaseline,
  CardioModality,
  ExperienceLevel,
  IntervalKind,
  LoadType,
  MobilityLevel,
  PrescriptionNote,
  PrescriptionRole,
  ProgramStatus,
  ScheduledStatus,
  SessionType,
  SoccerSessionKind,
} from '@forge/domain';
import type { I18n, MessageKey } from './index.tsx';

/** Localized labels for enums and stable keys stored in the database. */
const maps = {
  experience: {
    beginner: 'experienceBeginner',
    returning: 'experienceReturning',
    intermediate: 'experienceIntermediate',
    advanced: 'experienceAdvanced',
  } satisfies Record<ExperienceLevel, MessageKey>,
  cardioBaseline: { low: 'cardioLow', moderate: 'cardioModerate', high: 'cardioHigh' } satisfies Record<CardioBaseline, MessageKey>,
  sessionType: {
    strength: 'sessionTypeStrength',
    mobility: 'sessionTypeMobility',
    conditioning: 'sessionTypeConditioning',
    soccer: 'sessionTypeSoccer',
    rest: 'sessionTypeRest',
  } satisfies Record<SessionType, MessageKey>,
  scheduledStatus: {
    scheduled: 'statusScheduled',
    inProgress: 'statusInProgress',
    completed: 'statusCompleted',
    partial: 'statusPartial',
    skipped: 'statusSkipped',
  } satisfies Record<ScheduledStatus, MessageKey>,
  programStatus: {
    draft: 'programStatusDraft',
    active: 'programStatusActive',
    paused: 'programStatusPaused',
    completed: 'programStatusCompleted',
    archived: 'programStatusArchived',
  } satisfies Record<ProgramStatus, MessageKey>,
  role: { primary: 'rolePrimary', secondary: 'roleSecondary', accessory: 'roleAccessory' } satisfies Record<PrescriptionRole, MessageKey>,
  loadType: {
    barbellTotal: 'loadBarbellTotal',
    dumbbellEach: 'loadDumbbellEach',
    machine: 'loadMachine',
    bodyweight: 'loadBodyweight',
    bodyweightAssisted: 'loadBodyweightAssisted',
    bodyweightPlusLoad: 'loadBodyweightPlusLoad',
    band: 'loadBand',
  } satisfies Record<LoadType, MessageKey>,
  bodyRegion: { upper: 'regionUpper', lower: 'regionLower', core: 'regionCore', fullBody: 'regionFullBody' } satisfies Record<
    BodyRegion,
    MessageKey
  >,
  mobilityLevel: { basic: 'levelBasic', intermediate: 'levelIntermediate', advanced: 'levelAdvanced' } satisfies Record<
    MobilityLevel,
    MessageKey
  >,
  cardioModality: {
    walk: 'modalityWalk',
    run: 'modalityRun',
    bike: 'modalityBike',
    elliptical: 'modalityElliptical',
    rower: 'modalityRower',
    other: 'modalityOther',
  } satisfies Record<CardioModality, MessageKey>,
  intervalKind: {
    warmup: 'intervalWarmup',
    work: 'intervalWork',
    recovery: 'intervalRecovery',
    cooldown: 'intervalCooldown',
  } satisfies Record<IntervalKind, MessageKey>,
  note: {
    weekRuleApplied: 'noteWeekRuleApplied',
    setsCappedByWeek: 'noteSetsCapped',
    templateRepsKept: 'noteTemplateReps',
    extraSetsIfTolerated: 'optionalExtraSets',
    deloadWeek: 'deloadWeek',
  } satisfies Record<PrescriptionNote, MessageKey>,
  muscle: {
    quads: 'muscleQuads',
    glutes: 'muscleGlutes',
    hamstrings: 'muscleHamstrings',
    adductors: 'muscleAdductors',
    calves: 'muscleCalves',
    lower_back: 'muscleLowerBack',
    chest: 'muscleChest',
    lats: 'muscleLats',
    upper_back: 'muscleUpperBack',
    shoulders: 'muscleShoulders',
    rear_delts: 'muscleRearDelts',
    biceps: 'muscleBiceps',
    triceps: 'muscleTriceps',
    core: 'muscleCore',
    forearms: 'muscleForearms',
    traps: 'muscleTraps',
  } as Record<string, MessageKey>,
  soccerKind: {
    acceleration: 'soccerAcceleration',
    changeOfDirection: 'soccerChangeOfDirection',
    sprints: 'soccerSprints',
    runningTechnique: 'soccerRunningTechnique',
    lowPlyometrics: 'soccerLowPlyometrics',
    intermittentRunning: 'soccerIntermittentRunning',
    ballWork: 'soccerBallWork',
    teamTraining: 'soccerTeamTraining',
    smallSidedGames: 'soccerSmallSidedGames',
  } satisfies Record<SoccerSessionKind, MessageKey>,
  goal: { strength: 'goalStrength', hypertrophy: 'goalHypertrophy', performance: 'goalPerformance', soccer: 'goalSoccer' } as Record<
    string,
    MessageKey
  >,
};

type Maps = typeof maps;

/** label(i18n, 'loadType', 'machine') → "Máquina / polea"; unknown keys are shown as is. */
export function label<K extends keyof Maps>(i18n: I18n, kind: K, value: keyof Maps[K] & string): string {
  const key = (maps[kind] as Record<string, MessageKey>)[value];
  return key ? i18n.t(key) : value;
}

/** Goal keys stored on the athlete; labels come from localization. */
export const ATHLETE_GOAL_KEYS = ['strength', 'hypertrophy', 'performance', 'soccer'] as const;
