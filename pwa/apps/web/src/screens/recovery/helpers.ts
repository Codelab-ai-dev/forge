import type { RecoveryCheckinDto, RecoveryCheckinInput, RecoveryDecision, RecoveryReason, RecoveryStatus } from '@forge/domain';
import type { MessageKey } from '../../i18n/index.tsx';
import type { Tone } from '../../ui/components.tsx';

/** Editable state of the check-in form; null means "not answered". */
export interface RecoveryForm {
  sleepHours: number | null;
  sleepQuality: number | null;
  energy: number | null;
  fatigue: number | null;
  soreness: number | null;
  stress: number | null;
  jointDiscomfort: boolean;
  discomfortLocations: string[];
  discomfortAltersMovement: boolean;
  comments: string;
}

export const emptyForm = (): RecoveryForm => ({
  sleepHours: null,
  sleepQuality: null,
  energy: null,
  fatigue: null,
  soreness: null,
  stress: null,
  jointDiscomfort: false,
  discomfortLocations: [],
  discomfortAltersMovement: false,
  comments: '',
});

export function formFromDto(dto: RecoveryCheckinInput): RecoveryForm {
  return {
    sleepHours: dto.sleepHours,
    sleepQuality: dto.sleepQuality,
    energy: dto.energy,
    fatigue: dto.fatigue,
    soreness: dto.soreness,
    stress: dto.stress,
    jointDiscomfort: dto.jointDiscomfort,
    discomfortLocations: [...dto.discomfortLocations],
    discomfortAltersMovement: dto.discomfortAltersMovement,
    comments: dto.comments ?? '',
  };
}

export const MAX_LOCATIONS = 10;
export const MAX_LOCATION_LENGTH = 40;
export const MAX_COMMENTS = 1000;
export const MAX_DECISION_NOTE = 500;

/** Trimmed, deduplicated (case-insensitive), length-limited labels. */
export function cleanLocations(labels: string[]): string[] {
  const seen = new Set<string>();
  const out: string[] = [];
  for (const raw of labels) {
    const label = raw.trim().slice(0, MAX_LOCATION_LENGTH).trim();
    const key = label.toLocaleLowerCase();
    if (!label || seen.has(key)) continue;
    seen.add(key);
    out.push(label);
    if (out.length === MAX_LOCATIONS) break;
  }
  return out;
}

/** Request body; locations and the movement flag only apply with joint discomfort. */
export function buildInput(f: RecoveryForm): RecoveryCheckinInput {
  const comments = f.comments.trim().slice(0, MAX_COMMENTS);
  return {
    sleepHours: f.sleepHours,
    sleepQuality: f.sleepQuality,
    energy: f.energy,
    fatigue: f.fatigue,
    soreness: f.soreness,
    stress: f.stress,
    jointDiscomfort: f.jointDiscomfort,
    discomfortLocations: f.jointDiscomfort ? cleanLocations(f.discomfortLocations) : [],
    discomfortAltersMovement: f.jointDiscomfort && f.discomfortAltersMovement,
    comments: comments === '' ? null : comments,
  };
}

/** At least one answer is needed to save. */
export function hasAnyAnswer(f: RecoveryForm): boolean {
  return (
    f.sleepHours !== null ||
    f.sleepQuality !== null ||
    f.energy !== null ||
    f.fatigue !== null ||
    f.soreness !== null ||
    f.stress !== null ||
    f.jointDiscomfort ||
    f.comments.trim() !== ''
  );
}

const REASON_SET: Record<RecoveryReason, true> = {
  movementLimited: true,
  veryShortSleep: true,
  severeSoreness: true,
  shortSleep: true,
  poorSleepQuality: true,
  lowEnergy: true,
  highFatigue: true,
  soreness: true,
  highStress: true,
  jointDiscomfort: true,
};
/** Every reason code (the Record makes a missing one a compile error). */
export const ALL_REASONS = Object.keys(REASON_SET) as RecoveryReason[];

export const reasonKey = (r: RecoveryReason): MessageKey => `rcReason_${r}`;
export const statusKey = (s: RecoveryStatus): MessageKey => `rcStatus_${s}`;
export const adviceKey = (s: RecoveryStatus): MessageKey => `rcAdvice_${s}`;
export const adviceShortKey = (s: RecoveryStatus): MessageKey => `rcAdviceShort_${s}`;
export const decisionKey = (d: RecoveryDecision): MessageKey => `rcDecision_${d}`;

export const statusTone = (s: RecoveryStatus): Tone => (s === 'normal' ? 'accent' : s === 'caution' ? 'warning' : 'error');

/** Reasons the server returned that this client has a message for (unknown future codes are skipped). */
export function knownReasons(dto: Pick<RecoveryCheckinDto, 'assessmentReasons'>): RecoveryReason[] {
  return dto.assessmentReasons.filter((r) => ALL_REASONS.includes(r));
}

export const LOCATION_CHIPS: { value: string; key: MessageKey }[] = [
  { value: 'rodilla', key: 'rcLocationKnee' },
  { value: 'cadera', key: 'rcLocationHip' },
  { value: 'hombro', key: 'rcLocationShoulder' },
  { value: 'espalda baja', key: 'rcLocationLowBack' },
  { value: 'tobillo', key: 'rcLocationAnkle' },
  { value: 'codo', key: 'rcLocationElbow' },
  { value: 'muñeca', key: 'rcLocationWrist' },
];
