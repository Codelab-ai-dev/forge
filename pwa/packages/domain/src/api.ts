/**
 * HTTP contract between the API and the PWA. Instants travel as ISO-8601
 * strings in UTC, calendar dates as `yyyy-MM-dd`.
 */
import type {
  BodyRegion,
  CardioBaseline,
  CardioModality,
  ExerciseCategory,
  ExperienceLevel,
  LoadType,
  MobilityLevel,
  PrescriptionRole,
  ProgramStatus,
  PersonalRecordType,
  RecoveryDecision,
  RecoveryStatus,
  ScheduledStatus,
  SessionType,
  SetStatus,
  SetType,
  SoccerSessionKind,
  WeightUnit,
  WorkoutSessionStatus,
} from './enums.ts';
import type { LocalDate } from './localDate.ts';
import type { WeekRule } from './periodization.ts';

type Iso = string;

export interface UserDto {
  id: string;
  email: string;
  /** The address was confirmed through a verification or reset link. */
  emailVerified: boolean;
  /** The user enabled the coach area (POST /api/coach/enable). */
  isCoach: boolean;
}

/** GET /api/auth/config (no session). */
export interface AuthConfigDto {
  allowRegistration: boolean;
  /** The server can send email (SMTP configured, or the dev log mailer). Hides "forgot password" when false. */
  emailEnabled: boolean;
}

export interface MeResponse {
  user: UserDto;
  athlete: AthleteDto | null;
}

export interface AthleteProfileInput {
  displayName: string;
  birthYear: number | null;
  heightCm: number | null;
  experienceLevel: ExperienceLevel;
  experienceNotes: string | null;
  gymDaysPerWeek: number;
  cardioBaseline: CardioBaseline;
  currentSport: string | null;
  injuryNotes: string | null;
  goals: string[];
  /** Unit of the plates and stacks at the athlete's gym. */
  preferredUnit: WeightUnit;
}

export interface AthleteDto extends AthleteProfileInput {
  id: string;
  createdAt: Iso;
  updatedAt: Iso;
}

export interface OnboardingRequest {
  profile: AthleteProfileInput;
  initialWeightKg: number | null;
  /** Client's calendar date, used for the first measurement. */
  today: LocalDate;
  program: { blueprintKey: string; start: LocalDate } | null;
}

export interface MeasurementDto {
  id: string;
  measuredOn: LocalDate;
  weightKg: number | null;
}

export interface ProgramDto {
  id: string;
  name: string;
  description: string | null;
  goals: string[];
  durationWeeks: number;
  startDate: LocalDate | null;
  status: ProgramStatus;
  cycle: number;
  createdAt: Iso;
}

export interface PhaseDto {
  id: string;
  phaseNumber: number;
  name: string;
  goals: string[];
  startWeek: number;
  endWeek: number;
}

export interface ScheduledWorkoutDto {
  id: string;
  programId: string;
  templateId: string | null;
  cycle: number;
  weekNumber: number;
  nameSnapshot: string;
  sessionType: SessionType;
  scheduledDate: LocalDate;
  originalDate: LocalDate;
  status: ScheduledStatus;
}

/** Raw program data; progress is computed on the client with its own "today". */
export interface ActiveProgramResponse {
  program: ProgramDto;
  phases: PhaseDto[];
  schedule: ScheduledWorkoutDto[];
}

export interface ProgramDetailResponse {
  program: ProgramDto;
  phases: PhaseDto[];
  weeks: WeekRule[];
}

export interface ExerciseDto {
  id: string;
  name: string;
  category: ExerciseCategory;
  bodyRegion: BodyRegion;
  primaryMuscles: string[];
  secondaryMuscles: string[];
  loadType: LoadType;
  isUnilateral: boolean;
  allowsOneRepMaxEstimate: boolean;
  instructions: string | null;
}

export interface MobilityExerciseDto {
  id: string;
  name: string;
  zone: string;
  description: string;
  instructions: string;
  initialDosage: string;
  commonErrors: string;
  variants: string;
  level: MobilityLevel;
  sourceReference: string | null;
}

export interface WorkoutSessionDto {
  id: string;
  scheduledWorkoutId: string | null;
  nameSnapshot: string;
  sessionType: SessionType;
  weekNumber: number | null;
  performedOn: LocalDate;
  status: WorkoutSessionStatus;
  startedAt: Iso;
  endedAt: Iso | null;
  pausedAt: Iso | null;
  pausedTotalSeconds: number;
  restEndsAt: Iso | null;
  restPausedRemainingSeconds: number | null;
  /** Free note on the whole session ("sessionNote" mutation). */
  notes: string | null;
}

export interface SessionExerciseDto {
  id: string;
  exerciseId: string;
  nameSnapshot: string;
  loadType: LoadType;
  isUnilateral: boolean;
  role: PrescriptionRole | null;
  sortOrder: number;
  targetSets: number | null;
  targetRepsMin: number | null;
  targetRepsMax: number | null;
  targetRirMin: number | null;
  targetRirMax: number | null;
  targetRestSeconds: number | null;
  notes: string | null;
  /**
   * Exercise the plan prescribed when this row was swapped for another one
   * ("substituteExercise"); null when it was not substituted. `exerciseId`,
   * `nameSnapshot`, `loadType` and `isUnilateral` describe the exercise done.
   */
  substitutedExerciseId: string | null;
}

export interface WorkoutSetDto {
  id: string;
  sessionExerciseId: string;
  setNumber: number;
  setType: SetType;
  status: SetStatus;
  weight: number | null;
  unit: WeightUnit;
  targetReps: number | null;
  reps: number | null;
  durationSeconds: number | null;
  distanceMeters: number | null;
  perSide: boolean;
  restTargetSeconds: number | null;
  completedAt: Iso | null;
  /** Reps in reserve the athlete reported, 0–10. */
  rir: number | null;
  /** Free note on the set ("setNote" mutation). */
  notes: string | null;
}

/** A completed set of an earlier session, for load suggestions. */
export interface PreviousSetDto {
  weight: number | null;
  unit: WeightUnit;
  reps: number | null;
  rir: number | null;
}

/** The most recent earlier session where the athlete did this exercise. */
export interface PreviousPerformanceDto {
  sessionId: string;
  performedOn: LocalDate;
  /** Targets of that session's row. */
  targetSets: number | null;
  targetRepsMin: number | null;
  targetRepsMax: number | null;
  targetRirMin: number | null;
  targetRirMax: number | null;
  /** Completed working sets ordered by set number. */
  sets: PreviousSetDto[];
}

export interface LiveExerciseDto {
  row: SessionExerciseDto;
  /** Planned, completed and skipped sets ordered by set number. */
  sets: WorkoutSetDto[];
  /** Most recent completed load of this exercise in an earlier session. */
  lastWeight: number | null;
  lastUnit: WeightUnit | null;
  /** Earlier session with completed sets of the same exercise, or null. */
  previous: PreviousPerformanceDto | null;
  /** Whether this week is a deload week of the program (false without a program week). */
  isDeloadWeek: boolean;
}

export interface LiveSessionDto {
  session: WorkoutSessionDto;
  exercises: LiveExerciseDto[];
}

export interface CardioLoggedDto {
  id: string;
  modality: CardioModality;
  durationSeconds: number;
  distanceMeters: number | null;
  sessionRpe: number | null;
  performedOn: LocalDate;
}

/** Mobility or soccer work recorded for a scheduled day. */
export interface ActivityLoggedDto {
  id: string;
  kind: 'mobility' | 'soccer';
  soccerKind: SoccerSessionKind | null;
  durationSeconds: number | null;
  sessionRpe: number | null;
  performedOn: LocalDate;
}

/** Imports a built-in program and starts it on [start]. */
export interface ImportProgramRequest {
  blueprintKey: string;
  start: LocalDate;
}

/**
 * Starts a program on [start]. If its current cycle already has recorded
 * sessions a new cycle begins and the earlier one stays as history.
 */
export interface StartProgramRequest {
  start: LocalDate;
}

export interface StartProgramResponse {
  program: ProgramDto;
  /** True when a new cycle was opened. */
  restarted: boolean;
}

/** Rest started after a set when the prescription gives none. */
export const DEFAULT_REST_SECONDS = 90;

// ── Mutations ───────────────────────────────────────────────────────────────

/**
 * Changes to a live session. They can be queued offline and replayed in
 * order: `id` makes each one idempotent and `at` is the client instant the
 * athlete acted, so rest timers and durations keep their real values.
 */
interface MutationBase {
  /** Client-generated UUID. */
  id: string;
  /** Client instant (ISO). */
  at: Iso;
  sessionId: string;
}

export type SessionMutation = MutationBase &
  (
    | {
        type: 'completeSet';
        sessionExerciseId: string;
        /** Planned set to complete; absent for an extra set. */
        setId: string | null;
        /** Id for the extra set created when no planned set remains. */
        newSetId: string;
        weight: number | null;
        unit: WeightUnit | null;
        reps: number | null;
        durationSeconds: number | null;
        distanceMeters: number | null;
        /** Reps in reserve, 0–10. Optional so mutations queued by older clients stay valid. */
        rir?: number | null;
      }
    | { type: 'undoSet'; setId: string }
    | { type: 'startRest'; seconds: number }
    | { type: 'adjustRest'; deltaSeconds: number }
    | { type: 'toggleRestPause' }
    | { type: 'clearRest' }
    | { type: 'pause' }
    | { type: 'resume' }
    | { type: 'finishStrength' }
    | {
        /** Opens a cardio clock with a client-chosen session id. */
        type: 'startCardio';
        scheduledId: string;
        name: string;
        performedOn: LocalDate;
      }
    | { type: 'finishCardio'; modality: CardioModality; distanceMeters: number | null; rpe: number | null }
    | { type: 'discard' }
    /** Note on a set of the session (≤ 500 chars; null or blank clears it). Allowed on closed sessions too. */
    | { type: 'setNote'; setId: string; notes: string | null }
    /** Note on the session (≤ 2000 chars; null or blank clears it). Allowed on closed sessions too. */
    | { type: 'sessionNote'; notes: string | null }
    /**
     * Swaps the exercise of a row while the session is open and none of its
     * sets is completed (409 `sets_recorded` otherwise). `exerciseId` must be
     * a library exercise visible to the user. Choosing the originally
     * prescribed exercise undoes the substitution. Planned sets are kept.
     */
    | { type: 'substituteExercise'; sessionExerciseId: string; exerciseId: string }
    | {
        /**
         * Opens a strength session with client-chosen ids, so it can start
         * offline. `exerciseIds[i]` and `setIds[i]` follow the order of the
         * plan's strength exercises (mobility items excluded).
         */
        type: 'startStrength';
        scheduledId: string;
        performedOn: LocalDate;
        exerciseIds: string[];
        setIds: string[][];
      }
    | {
        /** `sessionId` is the id of the new mobility record. */
        type: 'logMobility';
        scheduledId: string;
        performedOn: LocalDate;
        durationSeconds: number | null;
        /** Template exercise ids the athlete completed. */
        completed: string[];
        notes: string | null;
      }
    | {
        /** `sessionId` is the id of the new soccer record. */
        type: 'logSoccer';
        scheduledId: string;
        performedOn: LocalDate;
        kind: SoccerSessionKind;
        durationSeconds: number;
        rpe: number | null;
        notes: string | null;
      }
    /** Calendar changes; `sessionId` repeats the scheduled workout id. */
    | { type: 'moveScheduled'; scheduledId: string; date: LocalDate }
    | { type: 'skipScheduled'; scheduledId: string }
    | { type: 'restoreScheduled'; scheduledId: string }
  );

export type SessionMutationType = SessionMutation['type'];

export interface MutationResponse {
  /** Session after a live-session change. */
  session?: WorkoutSessionDto;
  /** Scheduled workout after a calendar or activity change. */
  scheduled?: ScheduledWorkoutDto;
  /** Outcome of finishStrength. */
  finishedStatus?: WorkoutSessionStatus;
}

export interface ApiErrorBody {
  error: string;
  /** English, for logs; UIs localize by `error` (and `issue` when present). */
  message: string;
  /** Structured validation problem (invalid_program). */
  issue?: ValidationIssue;
}

/**
 * A localizable validation problem. `code` names the rule; `params` carry its
 * values (max, from, to, id…) and the location: session (1-based) +
 * sessionName, exercise / block (1-based within the session), week, phase.
 */
export interface ValidationIssue {
  code: string;
  params: Record<string, string | number>;
}

// ── Body weight ─────────────────────────────────────────────────────────────
//
// GET    /api/athlete/measurements?from=yyyy-MM-dd  → MeasurementDto[] (weighed only, oldest first; from optional)
// POST   /api/athlete/measurements                  AddWeightRequest → MeasurementDto (201)
//        A second weight on the same date replaces that date's weight.
// DELETE /api/athlete/measurements/:id              → { ok: true }
// GET    /api/athlete/latest-weight                 → MeasurementDto | null (unchanged)

export interface AddWeightRequest {
  measuredOn: LocalDate;
  /** Always kilograms, 20–400; the UI converts from the athlete's unit. */
  weightKg: number;
}

// ── Recovery check-in ───────────────────────────────────────────────────────
//
// GET  /api/recovery/checkins?from=&to=     → RecoveryCheckinDto[] (newest first; both optional, default last 30 days)
// GET  /api/recovery/checkins/:date         → RecoveryCheckinDto | null
// PUT  /api/recovery/checkins/:date         RecoveryCheckinInput → RecoveryCheckinDto (one per day; replaces it)
// POST /api/recovery/checkins/:date/decision RecoveryDecisionRequest → RecoveryCheckinDto (404 without a check-in)

export interface RecoveryCheckinInput {
  /** 0–24, one decimal. */
  sleepHours: number | null;
  /** 1 (very bad) – 5 (very good). */
  sleepQuality: number | null;
  /** 1 (exhausted) – 5 (full of energy). */
  energy: number | null;
  /** 1 (fresh) – 5 (very fatigued). */
  fatigue: number | null;
  /** 0 (none) – 10 (very sore). */
  soreness: number | null;
  /** 1 (calm) – 5 (very stressed). */
  stress: number | null;
  jointDiscomfort: boolean;
  /** Free labels, ≤ 10 items of ≤ 40 chars ("rodilla izquierda"). */
  discomfortLocations: string[];
  discomfortAltersMovement: boolean;
  /** ≤ 1000 chars. */
  comments: string | null;
}

/**
 * Why a check-in was assessed as it was; the UI localizes them.
 * Rules (server-side, a training heuristic, not medical advice):
 *  - priorityRecovery: movementLimited (joint discomfort that alters movement),
 *    veryShortSleep (< 5 h), severeSoreness (≥ 8), or 3+ caution reasons.
 *  - caution: shortSleep (5 – < 6.5 h), poorSleepQuality (≤ 2), lowEnergy (≤ 2),
 *    highFatigue (≥ 4), soreness (6–7), highStress (≥ 4), jointDiscomfort.
 *  - normal otherwise. Missing answers add no reason.
 * Reasons are listed priority ones first, then in the order above.
 */
export type RecoveryReason =
  | 'movementLimited'
  | 'veryShortSleep'
  | 'severeSoreness'
  | 'shortSleep'
  | 'poorSleepQuality'
  | 'lowEnergy'
  | 'highFatigue'
  | 'soreness'
  | 'highStress'
  | 'jointDiscomfort';

export interface RecoveryCheckinDto extends RecoveryCheckinInput {
  id: string;
  date: LocalDate;
  assessedStatus: RecoveryStatus;
  assessmentReasons: RecoveryReason[];
  /** What the athlete did with the suggestion, once told. */
  decision: RecoveryDecision | null;
  decisionNote: string | null;
  updatedAt: Iso;
}

export interface RecoveryDecisionRequest {
  decision: RecoveryDecision;
  /** ≤ 500 chars. */
  note: string | null;
}

// ── Progress & history ──────────────────────────────────────────────────────
//
// Loads are converted to the athlete's preferred unit and rounded to 0.1.
// Only completed sets with weight and reps count; e1RM uses Epley
// (weight × (1 + reps / 30)) for sets of 1–12 reps of exercises that allow it.
//
// GET /api/progress/exercises            → ExerciseProgressSummaryDto[] (exercises with completed sets, most recent first)
// GET /api/progress/exercises/:id        → ExerciseProgressDto (404 if the exercise is not visible to the user)
// GET /api/progress/weekly?weeks=12&today=yyyy-MM-dd → WeeklyProgressDto[] (1–52 weeks ending with the week of `today` — the
//                                          client's local date; server UTC date when absent — oldest first; ISO weeks, Monday start)
// GET /api/history/sessions?before=&beforeId=&limit= → HistorySessionDto[] (finished sessions — completed, partial, cancelled —
//                                            ordered by performedOn desc, then id desc; limit 1–50, default 20).
//                                            Next page: before = last item's performedOn and beforeId = its id; the cursor
//                                            is exclusive on the pair, so sessions sharing a date are never skipped.
//                                            beforeId requires before; before alone means "dates earlier than before".
// GET /api/sessions/:id/live             → LiveSessionDto (also for finished sessions: the history detail view)

export interface ExerciseProgressSummaryDto {
  exerciseId: string;
  name: string;
  loadType: LoadType;
  unit: WeightUnit;
  sessions: number;
  /** Empty string when `sessions` is 0 (only possible in the detail of an exercise never done). */
  lastPerformedOn: LocalDate | '';
  /** Heaviest completed load, or null for unloaded work. */
  maxWeight: number | null;
  bestE1rm: number | null;
}

export interface ExerciseProgressPointDto {
  sessionId: string;
  performedOn: LocalDate;
  /** Heaviest set of the session and its reps. */
  topWeight: number | null;
  topReps: number | null;
  /** Best e1RM of the session. */
  e1rm: number | null;
  /** Σ weight × reps of the session's completed sets. */
  volume: number;
  sets: number;
}

export interface PersonalRecordDto {
  type: PersonalRecordType;
  value: number;
  weight: number | null;
  reps: number | null;
  unit: WeightUnit;
  performedOn: LocalDate;
  sessionId: string;
}

export interface ExerciseProgressDto {
  summary: ExerciseProgressSummaryDto;
  /** One point per session, oldest first (at most the last 100 sessions). */
  points: ExerciseProgressPointDto[];
  /** maxWeight, estimatedOneRepMax and, per load, the most reps (maxRepsAtWeight; at most 5, heaviest first). */
  records: PersonalRecordDto[];
}

export interface WeeklyProgressDto {
  /** Monday of the week. */
  weekStart: LocalDate;
  /** Σ weight × reps of completed sets, in the athlete's unit. */
  volume: number;
  unit: WeightUnit;
  completedSets: number;
  strengthSessions: number;
  cardioMinutes: number;
  /** Scheduled sessions of the active program that week and how many were done (completed or partial). */
  scheduled: number;
  done: number;
}

export interface HistorySessionDto {
  id: string;
  nameSnapshot: string;
  sessionType: SessionType;
  performedOn: LocalDate;
  status: WorkoutSessionStatus;
  /** Active time (ended − started − paused), or null if never ended. */
  durationSeconds: number | null;
  completedSets: number;
  volume: number;
  unit: WeightUnit;
  notes: string | null;
}

// ── Exercise alternatives ───────────────────────────────────────────────────
//
// GET /api/library/exercises/:id/alternatives → ExerciseDto[] (seeded alternatives of the exercise, by name)

// ── Web Push (rest alerts with the phone locked) ────────────────────────────
//
// The server sends a Web Push (VAPID, RFC 8292; payload encrypted with
// aes128gcm, RFC 8291) to every subscription of the user when a running rest
// of one of their open sessions reaches `restEndsAt`. It sends at most one
// push per (session, restEndsAt): adjusting, pausing or restarting the rest
// schedules a new one; clearing, pausing or finishing cancels it. Pushes are
// sent only within 2 minutes after `restEndsAt` (late ones are dropped).
// Push is disabled when the server has no VAPID_SUBJECT configured.
//
// GET  /api/push/config                → PushConfigDto (no session required)
// POST /api/push/subscriptions         PushSubscriptionRequest → { ok: true } (201; upsert by endpoint, re-assigned to the caller)
// POST /api/push/subscriptions/remove  { endpoint: string } → { ok: true } (only the caller's own; unknown endpoint is not an error)
// POST /api/push/test                  → { sent: number } (sends a test notification to the caller's subscriptions now)
// Subscriptions the push service rejects with 404/410 are deleted.

export interface PushConfigDto {
  enabled: boolean;
  /** VAPID public key, base64url (uncompressed P-256 point), for PushManager.subscribe. */
  publicKey: string | null;
}

export interface PushSubscriptionRequest {
  /** https URL of the push service (≤ 2000 chars). */
  endpoint: string;
  keys: { p256dh: string; auth: string };
  /** Language of the notifications for this device. */
  locale: 'es' | 'en';
}

/** JSON payload of every push; the service worker shows it as a notification. */
export interface PushPayload {
  title: string;
  body: string;
  /** Notification tag: 'forge-rest' for rest alerts (same tag as the in-page alert, so they never duplicate), 'forge-test' for tests. */
  tag: string;
  /** Path to open when the notification is tapped, e.g. /train/live/:sessionId. */
  url: string;
}

// ── Account: email verification, password, data, deletion ───────────────────
//
// Email tokens: 32 random bytes, base64url, stored as a sha256 hash, single
// use. Verification links last 48 h, reset links 1 h. Links point to the web
// app: `${PUBLIC_URL}/verify-email?token=…` and `${PUBLIC_URL}/reset-password?token=…`.
// Emails are plain text + HTML in the user's `locale` ('es' default).
//
// POST /api/auth/register gains an optional `locale` ('es' | 'en'); when email
//      is enabled it sends a verification email (failure to send never fails registration).
// POST /api/auth/verify/send        { locale } → { ok: true } (session; 409 already_verified; ≤ 3 per hour per user → 429)
// POST /api/auth/verify             { token } → { ok: true } (no session; 400 invalid_token if unknown, used or expired)
// POST /api/auth/password/forgot    { email, locale } → { ok: true } always (no account enumeration; rate limited like login)
// POST /api/auth/password/reset     { token, password } → { ok: true } (password ≥ 10 like register; revokes every session of the
//                                    user and earlier reset tokens; marks the email verified; 400 invalid_token)
// POST /api/auth/password/change    { currentPassword, newPassword } → { ok: true } (session; newPassword ≥ 10; 400 wrong_password;
//                                    revokes the user's other sessions, keeps the current one)
// GET  /api/account/export?format=json → AccountExport as an attachment (forge-export-yyyy-MM-dd.json)
// GET  /api/account/export?format=csv  → text/csv attachment of completed sets, one row per set:
//                                    date,session,exercise,set_number,set_type,weight,unit,reps,rir,rpe,notes
// POST /api/account/import          AccountExport → ImportResultDto (201). Only for a user without an athlete
//                                    (409 account_not_empty); 400 invalid_export on wrong format/version;
//                                    409 already_imported when any row id already exists. Rows keep their ids;
//                                    every user-id column is rewritten to the caller. Body limit 20 MB.
// POST /api/account/delete          { password } → { ok: true } (400 wrong_password). Deletes the user and every
//                                    row that belongs to them, in one transaction; clears the session cookie.
// POST /api/client-errors           ClientErrorReport → 204 (no session required; rate limited; written to the server log)

export interface PasswordChangeRequest {
  currentPassword: string;
  newPassword: string;
}

export interface PasswordResetRequest {
  token: string;
  password: string;
}

/** Full copy of a user's data. `tables` maps a table name to its rows (snake_case columns, as stored). */
export interface AccountExport {
  format: 'forge-export';
  version: 1;
  exportedAt: Iso;
  email: string;
  tables: Record<string, Record<string, unknown>[]>;
}

export interface ImportResultDto {
  /** Rows inserted per table. */
  counts: Record<string, number>;
}

export interface ClientErrorReport {
  message: string;
  stack: string | null;
  url: string;
  userAgent: string;
  appVersion: string | null;
}

// ── Program editor & templates ──────────────────────────────────────────────
//
// A program is editable as one document. Who may read or edit a program:
// its athlete (training_programs.athlete_id = caller's athlete) or, for a coach
// library program (athlete_id null), its owner (owner_user_id = caller).
// Otherwise 404.
//
// GET  /api/programs/blueprints          → BlueprintSummaryDto[] (built-in programs that can be imported)
// GET  /api/programs/:id/document        → ProgramDocument
// PUT  /api/programs/:id/document        SaveProgramRequest → ProgramDetailResponse
//      Validation (400 invalid_program with a message): weeks numbered 1..durationWeeks exactly once; each
//      week's phaseNumber exists; phases are contiguous from week 1 to durationWeeks without overlap;
//      weekday 1..7 (templates may share a weekday); 1–20 templates; strength templates need ≥ 1
//      exercise; each exercise sets exactly one of exerciseId / mobilityExerciseId and the id is visible to
//      the caller; fromWeek ≤ toWeek within 1..durationWeeks; cardio blocks only on strength or conditioning templates.
//      Templates keep their ids (null = new); templates left out are deleted (scheduled rows keep their
//      snapshot, template_id becomes null). Template exercises and cardio blocks are replaced.
//      If the program is active with a start date: scheduled workouts of the current cycle with status
//      'scheduled', scheduled_date ≥ `today` and no recorded session are deleted and regenerated from the
//      new document for the remaining dates of the cycle; past and started ones stay as they are.
// POST /api/programs/:id/duplicate       { name } → ProgramDto (201; a 'draft' copy in the same scope: the
//                                         athlete's programs, or the coach library for a library program)
// POST /api/programs/drafts              { blueprintKey } → ProgramDto (201; imports a built-in as a 'draft' of
//                                         the caller's athlete, not started; 400 unknown_program)
// POST /api/programs/:id/archive         → ProgramDto (status 'archived'; 409 program_active for the active one)
// DELETE /api/programs/:id               → { ok: true }: deletes a draft that was never started (discarding an
//                                         AI program after its preview); 409 program_not_draft otherwise
//
// Coach library (requires isCoach, else 403 not_coach):
// GET  /api/coach/programs               → ProgramDto[] (owner_user_id = caller, athlete_id null, not archived)
// POST /api/coach/programs               { blueprintKey } | { fromProgramId } → ProgramDto (201; a library draft;
//                                         fromProgramId may be any program the caller can read)
// POST /api/coach/athletes/:athleteId/assign AssignProgramRequest → StartProgramResponse
//      Requires a coach link (404 otherwise). Copies the library program to the athlete
//      (source_program_id = library id, assigned_by_user_id = coach) and starts it on `start`;
//      the athlete's previously active program is paused.

export interface BlueprintSummaryDto {
  key: string;
  name: string;
  description: string;
  durationWeeks: number;
  /** Gym (strength) days per week of the template. */
  strengthDaysPerWeek: number;
  goals: string[];
}

export interface ProgramDocument {
  name: string;
  description: string | null;
  goals: string[];
  durationWeeks: number;
  phases: PhaseDocument[];
  weeks: WeekRule[];
  templates: TemplateDocument[];
}

export interface PhaseDocument {
  phaseNumber: number;
  name: string;
  goals: string[];
  startWeek: number;
  endWeek: number;
}

export interface TemplateDocument {
  /** Existing template id, or null for a new one. */
  id: string | null;
  name: string;
  focus: string | null;
  sessionType: SessionType;
  /** ISO weekday, 1 = Monday … 7 = Sunday. */
  weekday: number;
  estimatedMinutes: number | null;
  isLegDemanding: boolean;
  notes: string | null;
  /** In order. */
  exercises: TemplateExerciseDocument[];
  cardio: CardioBlockDocument[];
}

export interface TemplateExerciseDocument {
  exerciseId: string | null;
  mobilityExerciseId: string | null;
  role: PrescriptionRole;
  baseSets: number;
  baseRepsMin: number | null;
  baseRepsMax: number | null;
  durationSeconds: number | null;
  distanceMeters: number | null;
  restSeconds: number | null;
  perSide: boolean;
  fromWeek: number | null;
  toWeek: number | null;
  notes: string | null;
}

export interface CardioBlockDocument {
  fromWeek: number;
  toWeek: number;
  modality: CardioModality;
  description: string;
  targetMinutes: number | null;
  warmupMinutes: number | null;
  cooldownMinutes: number | null;
  repeats: number | null;
  workSeconds: number | null;
  recoverySeconds: number | null;
}

export interface SaveProgramRequest {
  document: ProgramDocument;
  /** Client's calendar date: future pending sessions from this date are regenerated. */
  today: LocalDate;
}

export interface AssignProgramRequest {
  programId: string;
  start: LocalDate;
}

// ── Coach ───────────────────────────────────────────────────────────────────
//
// Any user can enable the coach area. A coach invites athletes with a code;
// an athlete who accepts it creates a coach link. Linked coaches read the
// athlete's data and assign programs; they never write the athlete's training
// data. Either side can remove the link.
//
// Read-as-athlete: a GET request with header `X-Forge-Athlete: <athleteId>` is
// served as if the linked athlete made it — every athlete-scoped GET endpoint
// (programs, scheduled, plans, live/history sessions, progress, recovery,
// measurements, activities) and GET /api/auth/me, whose `athlete` is then the linked
// athlete's profile (`user` stays the coach). Without a link → 404 not_found. The header on any
// non-GET request → 403 coach_read_only. API responses carry `Vary: X-Forge-Athlete`.
//
// POST   /api/coach/enable                → UserDto (sets isCoach)
// POST   /api/coach/invites               → CoachInviteDto (201; code of 8 chars from A–Z and 2–9 without
//                                           0/O/1/I, valid 7 days, single use; ≤ 20 open invites → 409 too_many_invites)
// GET    /api/coach/invites               → CoachInviteDto[] (open ones: unused and not expired, newest first)
// DELETE /api/coach/invites/:code         → { ok: true }
// GET    /api/coach/athletes              → CoachAthleteDto[] (by display name)
// DELETE /api/coach/athletes/:athleteId   → { ok: true } (the coach removes the link)
// All /api/coach/* except /enable answer 403 not_coach when isCoach is false.
//
// Athlete side (requires an athlete):
// GET    /api/invites/:code               → CoachInvitePreviewDto (no session required; 404 when unknown, used or expired)
// POST   /api/invites/:code/accept        → AthleteCoachDto (201; 409 own_invite when the coach is the caller;
//                                           already linked → 200 with the existing link; the invite is consumed)
// GET    /api/athlete/coaches             → AthleteCoachDto[]
// DELETE /api/athlete/coaches/:linkId     → { ok: true }
// Invite link in the web app: `${origin}/join/<code>`.

export const COACH_ATHLETE_HEADER = 'X-Forge-Athlete';

export interface CoachInviteDto {
  code: string;
  createdAt: Iso;
  expiresAt: Iso;
}

export interface CoachInvitePreviewDto {
  /** Coach's athlete display name when they have one, else the email's local part. */
  coachName: string;
  expiresAt: Iso;
}

export interface CoachAthleteDto {
  athleteId: string;
  displayName: string;
  linkedAt: Iso;
  activeProgram: { id: string; name: string; startDate: LocalDate | null } | null;
  /** performedOn of the latest finished strength session, cardio or activity. */
  lastSessionOn: LocalDate | null;
  /** Last 28 days up to the server's date: scheduled non-rest sessions and how many were completed or partial. */
  adherence: { scheduled: number; done: number };
  latestCheckin: { date: LocalDate; status: RecoveryStatus | null } | null;
}

export interface AthleteCoachDto {
  linkId: string;
  coachName: string;
  coachEmail: string;
  linkedAt: Iso;
}

// ── AI analysis (Groq) ──────────────────────────────────────────────────────
//
// Optional. Enabled when the server has GROQ_API_KEY (model: GROQ_MODEL, default
// "openai/gpt-oss-120b"; base URL GROQ_BASE_URL, default "https://api.groq.com/openai/v1").
// Analyses are generated only on demand (POST), stored, and returned by GET until
// generated again (a new POST replaces the stored one). Generating sends the athlete's
// profile and training data (no email, no user id) to Groq; it needs the user's
// consent first.
//
// GET  /api/ai/config                    → AiConfigDto (session required; `consented` is the caller's)
// POST /api/ai/consent                   { consent: boolean } → AiConfigDto (true records consent now, false withdraws it)
//
// Generation (POST) rules, in order: 503 ai_disabled when not configured; 403 coach_read_only with
// X-Forge-Athlete (coaches never generate); 403 ai_consent_required without consent; 429 ai_quota
// after AI_DAILY_LIMIT generations (default 20, all kinds together) by the user in the last 24 h;
// 502 ai_unavailable when Groq fails, times out (60 s per attempt, 80 s in all) or returns output that
// is not valid after one retry. Nothing is stored then and the quota is not used up, but failures have
// their own cap: AI_DAILY_LIMIT of them in 24 h also give 429 ai_quota (and `remaining` 0).
//
// Session summary (strength sessions with status completed or partial; others → 409 session_not_finished;
// not the athlete's → 404):
// GET  /api/ai/sessions/:sessionId/summary   → AiAnalysisDto | null
// POST /api/ai/sessions/:sessionId/summary   AiGenerateRequest → AiAnalysisDto (201)
//      Input: the session's exercises and sets (planned and done), notes, the previous performance of
//      each exercise, that day's recovery check-in, and the athlete profile.
//
// Weekly report (:weekStart is a Monday, else 400 invalid_request; a week starting after `today` → 400):
// GET  /api/ai/weekly                        → AiAnalysisDto[] (kind 'week', newest weekStart first, at most 26)
// GET  /api/ai/weekly/:weekStart             → AiAnalysisDto | null
// POST /api/ai/weekly/:weekStart             AiGenerateRequest → AiAnalysisDto (201)
//      Input: that week's sessions (strength summary per exercise, cardio, activities), scheduled vs
//      done, recovery check-ins, the previous 3 weeks' WeeklyProgressDto, and the athlete profile.
//
// Coaches read analyses with X-Forge-Athlete like any athlete-scoped GET.
//
// AI program (requires an athlete; same generation rules):
// POST /api/ai/program                   AiProgramRequest → ProgramDto (201)
//      Builds a program from the athlete's profile (goals, experience, gym days, cardio baseline,
//      sport, injuries) and `notes`. The model picks exercises only from the caller's library; the
//      server turns its answer into a ProgramDocument and validates it like PUT /api/programs/:id/document
//      (an invalid answer counts as a failed attempt: up to three in all, then 502 ai_unavailable). It is also
//      reviewed for training quality (weekly sets per muscle, frequency, push/pull balance, progression,
//      deloads, leg days apart and away from matches, session length): the model is asked to correct what
//      is found, and the best answer is kept. The result is a
//      'draft' program of the athlete (not started), with goals from the profile; the client may edit
//      it and starts it with POST /api/programs/:id/start. Used by onboarding (after POST /api/onboarding
//      with program null) and by the programs screen.

// ── Connections for other assistants (MCP) ─────────────────────────────────
//
// /mcp is an MCP server (Streamable HTTP) for assistants such as Claude, ChatGPT or Gemini.
// They authenticate with OAuth 2.1 (metadata at /.well-known/oauth-protected-resource/mcp and
// /.well-known/oauth-authorization-server, dynamic registration at /oauth/register, PKCE S256,
// tokens at /oauth/token, revocation at /oauth/revoke) or with a personal key as a bearer token.
// Scopes: forge.read (profile, programs, schedule, history, progress, recovery, body weight, library)
// and forge.drafts (create_program_draft: a draft the athlete reviews at /programs/:id/preview).
//
// GET  /api/oauth/authorize?<authorization request> → OAuthAuthorizeInfo (400 unknown_client | bad_redirect,
//                                         shown to the user and never redirected)
// POST /api/oauth/authorize OAuthAuthorizeAnswer → { redirectTo } (back to the assistant with a code or an error)
// GET  /api/mcp/connections               → McpConnectionDto[] (OAuth connections and personal keys)
// POST /api/mcp/keys { name }             → CreateMcpKeyResponse (201; the key is shown only once; 409 too_many_keys)
// DELETE /api/mcp/connections/:id         → { ok: true }: disconnects and invalidates its tokens

export type McpScope = 'forge.read' | 'forge.drafts';

export interface OAuthAuthorizeInfo {
  /** As the assistant registered itself: not verified. */
  clientName: string;
  /** scheme://host the user returns to. */
  redirectHost: string;
  scopes: McpScope[];
  /** Set when the request is invalid for the assistant: go there instead of asking. */
  errorRedirect?: string;
}

export interface OAuthAuthorizeAnswer {
  clientId: string;
  redirectUri: string;
  responseType: string;
  codeChallenge: string;
  codeChallengeMethod: string;
  scope: string;
  state: string;
  resource: string;
  approve: boolean;
}

export interface McpConnectionDto {
  id: string;
  name: string;
  kind: 'oauth' | 'key';
  scopes: McpScope[];
  createdAt: string;
  lastUsedAt: string | null;
}

export interface CreateMcpKeyResponse {
  connection: McpConnectionDto;
  token: string;
}

export type AiLocale = 'es' | 'en';
export type AiAnalysisKind = 'session' | 'week';

export interface AiConfigDto {
  enabled: boolean;
  /** Model id, when enabled. */
  model: string | null;
  consented: boolean;
  /** Generations allowed per rolling 24 h, and how many the caller has left. */
  dailyLimit: number;
  remaining: number;
}

export interface AiGenerateRequest {
  /** Language of the generated text. */
  locale: AiLocale;
}

export interface AiProgramRequest extends AiGenerateRequest {
  /** Extra wishes in free text (≤ 500 chars), e.g. "no tengo barra", "quiero 45 min máximo". */
  notes: string | null;
}

/** Generated text, structured for display. Plain text, no markdown. */
export interface AiReport {
  /** One sentence. */
  headline: string;
  /** 2–4 sentences. */
  summary: string;
  /** What went well (0–5 items). */
  highlights: string[];
  /** Risks or things to watch: fatigue, pain, missed sessions, stalls (0–5 items). */
  concerns: string[];
  /** Concrete next steps (1–5 items). */
  recommendations: string[];
}

export interface AiAnalysisDto {
  id: string;
  kind: AiAnalysisKind;
  /** Session id for 'session', week start (Monday) for 'week'. */
  refKey: string;
  locale: AiLocale;
  report: AiReport;
  model: string;
  createdAt: Iso;
}
