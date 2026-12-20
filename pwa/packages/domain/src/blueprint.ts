import type {
  BodyRegion,
  CardioModality,
  ExerciseCategory,
  LoadType,
  MobilityLevel,
  SessionType,
} from './enums.ts';
import type { PrescriptionTemplate, WeekRule } from './periodization.ts';

/**
 * Declarative description of a program, used to seed the database. Once
 * imported, the program lives in Postgres and is fully editable.
 */
export interface ProgramBlueprint {
  key: string;
  name: string;
  description: string;
  goals: string[];
  durationWeeks: number;
  phases: PhaseBlueprint[];
  weeks: WeekRule[];
  templates: TemplateBlueprint[];
}

export interface PhaseBlueprint {
  number: number;
  name: string;
  goals: string[];
  startWeek: number;
  endWeek: number;
}

export interface TemplateBlueprint {
  key: string;
  name: string;
  focus?: string;
  type: SessionType;
  weekday: number;
  isLegDemanding?: boolean;
  exercises?: TemplateExerciseBlueprint[];
  cardio?: CardioBlueprint[];
  notes?: string;
}

/** Exactly one of [exerciseKey] or [mobilityKey] is set. */
export interface TemplateExerciseBlueprint {
  exerciseKey?: string;
  mobilityKey?: string;
  prescription: PrescriptionTemplate;
  notes?: string;
}

export interface CardioBlueprint {
  fromWeek: number;
  toWeek: number;
  modality: CardioModality;
  description: string;
  targetMinutes?: number;
  warmupMinutes?: number;
  cooldownMinutes?: number;
  repeats?: number;
  workSeconds?: number;
  recoverySeconds?: number;
}

export interface ExerciseSeed {
  key: string;
  name: string;
  category: ExerciseCategory;
  region: BodyRegion;
  primaryMuscles: string[];
  secondaryMuscles?: string[];
  loadType: LoadType;
  isUnilateral?: boolean;
  allowsOneRepMaxEstimate?: boolean;
  /** Landing stress of plyometric exercises. */
  impact?: 'low' | 'moderate' | 'high';
  instructions: string;
  alternatives?: string[];
}

export interface MobilitySeed {
  key: string;
  name: string;
  zone: string;
  description: string;
  instructions: string;
  initialDosage: string;
  commonErrors: string;
  variants: string;
  level: MobilityLevel;
  sourceReference?: string;
}
