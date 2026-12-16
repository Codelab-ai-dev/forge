import type { CardioBlueprint, ProgramBlueprint, TemplateExerciseBlueprint } from '../blueprint.ts';
import { splitCardioRemainder } from '../cardioDistribution.ts';
import type { PrescriptionTemplate, WeekRule } from '../periodization.ts';
import {
  FULL_BODY_3D_KEY,
  UPPER_LOWER_4D_KEY,
  buildFullBody3Program,
  buildUpperLower4Program,
} from './templates.ts';

export const ATHLETIC_PREP_KEY = 'athletic_prep_16w';

const ex = (exerciseKey: string, prescription: PrescriptionTemplate, notes?: string): TemplateExerciseBlueprint => ({
  exerciseKey,
  prescription,
  notes,
});
const mob = (mobilityKey: string, prescription: PrescriptionTemplate): TemplateExerciseBlueprint => ({
  mobilityKey,
  prescription,
});

const W = (
  weekNumber: number,
  phaseNumber: number,
  [mainSetsMin, mainSetsMax]: [number, number],
  [mainRepsMin, mainRepsMax]: [number, number],
  [rirMin, rirMax]: [number, number],
  accessorySetsCap: number,
  extra: Partial<WeekRule> = {},
): WeekRule => ({
  weekNumber,
  phaseNumber,
  mainSetsMin,
  mainSetsMax,
  mainRepsMin,
  mainRepsMax,
  rirMin,
  rirMax,
  accessorySetsCap,
  isDeload: false,
  cardioTargetMinutes: null,
  notes: null,
  ...extra,
});

/**
 * "Preparación Atlética — Fuerza y Fútbol", 16 weeks.
 *
 * Values follow the source program. Where it is silent, FORGE fills the gap
 * conservatively and says so in `notes`:
 * - weeks without explicit reps inherit them from the previous week;
 * - accessory sets are capped at the week's minimum main sets;
 * - warm-up and cool-down walks are 5 min each from week 5;
 * - the assisted Nordic dose (1 set weeks 5–8, 2 sets from week 9) and the
 *   share it takes from leg curls.
 */
export function buildAthleticPrepProgram(): ProgramBlueprint {
  const weeks: WeekRule[] = [
    // Phase 1 — readaptation
    W(1, 1, [2, 2], [10, 12], [4, 5], 2, { cardioTargetMinutes: 35 }),
    W(2, 1, [2, 2], [8, 12], [3, 4], 2, { cardioTargetMinutes: 50 }),
    W(3, 1, [2, 3], [8, 10], [3, 3], 2, { cardioTargetMinutes: 65 }),
    W(4, 1, [2, 2], [8, 10], [4, 4], 2, { isDeload: true, cardioTargetMinutes: 55, notes: 'Menor volumen.' }),
    // Phase 2 — hypertrophy and strength
    W(5, 2, [3, 3], [6, 10], [3, 3], 3, { cardioTargetMinutes: 75 }),
    W(6, 2, [3, 3], [6, 10], [2, 3], 3, { cardioTargetMinutes: 90 }),
    W(7, 2, [3, 4], [6, 10], [2, 2], 3, {
      cardioTargetMinutes: 105,
      notes: '4 series sólo si el volumen se tolera. Reps heredadas de la semana 6.',
    }),
    W(8, 2, [2, 2], [6, 10], [4, 4], 2, {
      isDeload: true,
      cardioTargetMinutes: 85,
      notes: 'Descarga relativa. Reps heredadas de la semana 7.',
    }),
    // Phase 3 — intensity and power
    W(9, 3, [3, 3], [4, 6], [3, 3], 3),
    W(10, 3, [3, 4], [4, 6], [2, 3], 3, { notes: 'Reps heredadas de la semana 9.' }),
    W(11, 3, [3, 4], [4, 6], [2, 2], 3, { notes: 'Reps heredadas de la semana 10.' }),
    W(12, 3, [2, 2], [4, 6], [4, 4], 2, { isDeload: true, notes: 'Descarga. Reps heredadas de la semana 11.' }),
    // Phase 4 — maintenance and specificity
    W(13, 4, [2, 3], [4, 6], [2, 3], 2),
    W(14, 4, [2, 3], [4, 6], [2, 3], 2),
    W(15, 4, [2, 3], [4, 6], [2, 3], 2),
    W(16, 4, [2, 2], [4, 6], [3, 4], 2, { isDeload: true, notes: 'Reducción de fatiga. Reps heredadas de la semana 15.' }),
  ];

  const saturday = saturdayCardio();
  const split = weekdayCardio(weeks, saturday);

  return {
    key: ATHLETIC_PREP_KEY,
    name: 'Preparación Atlética — Fuerza y Fútbol',
    description:
      'Programa de 16 semanas para volver al entrenamiento: fuerza, hipertrofia, base cardiovascular y ' +
      'preparación progresiva para el fútbol. Las prescripciones son orientativas y se ajustan a la recuperación real.',
    goals: ['Fuerza', 'Hipertrofia', 'Rendimiento', 'Preparación para fútbol'],
    durationWeeks: 16,
    phases: [
      { number: 1, name: 'Readaptación', startWeek: 1, endWeek: 4, goals: ['Readaptación', 'Técnica de ejercicios', 'Base cardiovascular', 'Tolerancia al entrenamiento'] },
      { number: 2, name: 'Hipertrofia y fuerza', startWeek: 5, endWeek: 8, goals: ['Desarrollo de hipertrofia', 'Aumento de fuerza', 'Mejora cardiovascular'] },
      { number: 3, name: 'Intensidad y potencia', startWeek: 9, endWeek: 12, goals: ['Fuerza de mayor intensidad', 'Potencia', 'Saltos de baja intensidad', 'Carrera progresiva'] },
      { number: 4, name: 'Especificidad fútbol', startWeek: 13, endWeek: 16, goals: ['Mantener fuerza y masa muscular', 'Aceleración y desaceleración', 'Capacidad de repetir esfuerzos', 'Recuperación adecuada'] },
    ],
    weeks,
    templates: [
      {
        key: 'lower_a',
        name: 'Lower Body A',
        focus: 'Fuerza',
        type: 'strength',
        weekday: 1,
        isLegDemanding: true,
        exercises: [
          ex('back_squat', { role: 'primary', baseSets: 3, baseRepsMin: 6, baseRepsMax: 8, restSeconds: 150 }),
          ex('romanian_deadlift', { role: 'secondary', baseSets: 3, baseRepsMin: 8, baseRepsMax: 8, restSeconds: 120 }),
          ex('bulgarian_split_squat', { role: 'accessory', baseSets: 2, baseRepsMin: 8, baseRepsMax: 8, restSeconds: 90, perSide: true }),
          ex('leg_curl', { role: 'accessory', baseSets: 2, baseRepsMin: 10, baseRepsMax: 12, restSeconds: 75 }),
          ex('standing_calf_raise', { role: 'accessory', baseSets: 3, baseRepsMin: 12, baseRepsMax: 15, restSeconds: 60 }),
          ex('pallof_press', { role: 'accessory', baseSets: 2, baseRepsMin: 12, baseRepsMax: 12, restSeconds: 60, perSide: true }),
        ],
      },
      {
        key: 'upper_a',
        name: 'Upper Body A',
        focus: 'Fuerza + cardio suave',
        type: 'strength',
        weekday: 2,
        exercises: [
          ex('bench_press', { role: 'primary', baseSets: 3, baseRepsMin: 6, baseRepsMax: 8, restSeconds: 150 }),
          ex('chest_supported_row', { role: 'secondary', baseSets: 3, baseRepsMin: 8, baseRepsMax: 10, restSeconds: 120 }),
          ex('db_shoulder_press', { role: 'accessory', baseSets: 2, baseRepsMin: 8, baseRepsMax: 10, restSeconds: 90 }),
          ex('lat_pulldown', { role: 'accessory', baseSets: 3, baseRepsMin: 10, baseRepsMax: 10, restSeconds: 90 }),
          ex('face_pull', { role: 'accessory', baseSets: 2, baseRepsMin: 15, baseRepsMax: 15, restSeconds: 60 }),
          ex('biceps_curl', { role: 'accessory', baseSets: 2, baseRepsMin: 12, baseRepsMax: 12 }),
          ex('triceps_extension', { role: 'accessory', baseSets: 2, baseRepsMin: 12, baseRepsMax: 12 }),
        ],
        cardio: split.tuesday,
      },
      {
        key: 'mobility',
        name: 'Movilidad y recuperación',
        type: 'mobility',
        weekday: 3,
        exercises: [
          mob('ankle_wall', { role: 'accessory', baseSets: 2, baseRepsMin: 10, baseRepsMax: 10, perSide: true }),
          mob('hip_90_90', { role: 'accessory', baseSets: 2, baseRepsMin: 8, baseRepsMax: 8, perSide: true }),
          mob('hip_flexor_stretch', { role: 'accessory', baseSets: 2, durationSeconds: 30, perSide: true }),
          mob('thoracic_rotation', { role: 'accessory', baseSets: 2, baseRepsMin: 8, baseRepsMax: 8, perSide: true }),
          mob('assisted_deep_squat', { role: 'accessory', baseSets: 2, durationSeconds: 30 }),
          mob('single_leg_balance', { role: 'accessory', baseSets: 2, durationSeconds: 30, perSide: true }),
        ],
      },
      {
        key: 'lower_b',
        name: 'Lower Body B',
        focus: 'Cadena posterior',
        type: 'strength',
        weekday: 4,
        isLegDemanding: true,
        exercises: [
          ex('trap_bar_deadlift', { role: 'primary', baseSets: 3, baseRepsMin: 5, baseRepsMax: 6, restSeconds: 150 }),
          ex('leg_press', { role: 'secondary', baseSets: 3, baseRepsMin: 10, baseRepsMax: 10, restSeconds: 120 }),
          ex('step_up', { role: 'accessory', baseSets: 2, baseRepsMin: 8, baseRepsMax: 8, restSeconds: 90, perSide: true }),
          ex('leg_curl', { role: 'accessory', baseSets: 2, baseRepsMin: 10, baseRepsMax: 10, restSeconds: 75, toWeek: 4 }),
          ex(
            'leg_curl',
            { role: 'accessory', baseSets: 1, baseRepsMin: 10, baseRepsMax: 10, restSeconds: 75, fromWeek: 5 },
            'Parte del volumen de curl femoral pasa al Nordic asistido.',
          ),
          ex(
            'nordic_assisted',
            { role: 'accessory', baseSets: 1, baseRepsMin: 3, baseRepsMax: 5, restSeconds: 90, fromWeek: 5, toWeek: 8 },
            'Dosis inicial propuesta por FORGE (no fijada en el programa original); ajústala.',
          ),
          ex(
            'nordic_assisted',
            { role: 'accessory', baseSets: 2, baseRepsMin: 3, baseRepsMax: 5, restSeconds: 90, fromWeek: 9 },
            'Progresión propuesta por FORGE; sujeta a tolerancia.',
          ),
          ex('seated_soleus_raise', { role: 'accessory', baseSets: 3, baseRepsMin: 12, baseRepsMax: 15, restSeconds: 60 }),
          ex('copenhagen_short', { role: 'accessory', baseSets: 2, baseRepsMin: 6, baseRepsMax: 6, perSide: true }),
        ],
      },
      {
        key: 'upper_b',
        name: 'Upper Body B',
        focus: 'Hipertrofia + cardio',
        type: 'strength',
        weekday: 5,
        exercises: [
          ex('incline_db_press', { role: 'secondary', baseSets: 3, baseRepsMin: 8, baseRepsMax: 10, restSeconds: 120 }),
          ex('assisted_pull_up', { role: 'secondary', baseSets: 3, baseRepsMin: 8, baseRepsMax: 10, restSeconds: 120 }),
          ex('seated_cable_row', { role: 'accessory', baseSets: 3, baseRepsMin: 10, baseRepsMax: 12, restSeconds: 90 }),
          ex('lateral_raise', { role: 'accessory', baseSets: 2, baseRepsMin: 12, baseRepsMax: 15, restSeconds: 60 }),
          ex('push_up', { role: 'accessory', baseSets: 2, baseRepsMin: 10, baseRepsMax: 12, restSeconds: 60 }, 'Alternativa: press en máquina.'),
          ex('farmers_carry', { role: 'accessory', baseSets: 3, distanceMeters: 30, restSeconds: 60 }),
        ],
        cardio: split.friday,
      },
      {
        key: 'conditioning',
        name: 'Acondicionamiento / fútbol',
        type: 'conditioning',
        weekday: 6,
        cardio: saturday,
        notes:
          'Las progresiones dependen de la tolerancia. El trabajo de velocidad casi máxima no se habilita antes ' +
          'de completar el bloque de adaptación.',
      },
    ],
  };
}

function saturdayCardio(): CardioBlueprint[] {
  return [
    { fromWeek: 1, toWeek: 1, modality: 'walk', targetMinutes: 20, description: 'Caminata 20 min' },
    { fromWeek: 2, toWeek: 2, modality: 'walk', targetMinutes: 25, description: 'Caminata 25 min' },
    { fromWeek: 3, toWeek: 3, modality: 'walk', targetMinutes: 30, description: 'Caminata rápida 30 min' },
    { fromWeek: 4, toWeek: 4, modality: 'walk', targetMinutes: 20, description: 'Caminata suave 20–25 min' },
    { fromWeek: 5, toWeek: 5, modality: 'run', warmupMinutes: 5, cooldownMinutes: 5, repeats: 6, workSeconds: 60, recoverySeconds: 120, targetMinutes: 28, description: '6 × (1 min trote + 2 min caminata)' },
    { fromWeek: 6, toWeek: 6, modality: 'run', warmupMinutes: 5, cooldownMinutes: 5, repeats: 8, workSeconds: 60, recoverySeconds: 120, targetMinutes: 34, description: '8 × (1 min trote + 2 min caminata)' },
    { fromWeek: 7, toWeek: 7, modality: 'run', warmupMinutes: 5, cooldownMinutes: 5, repeats: 6, workSeconds: 120, recoverySeconds: 120, targetMinutes: 34, description: '6 × (2 min trote + 2 min caminata)' },
    { fromWeek: 8, toWeek: 8, modality: 'run', warmupMinutes: 5, cooldownMinutes: 5, repeats: 4, workSeconds: 120, recoverySeconds: 120, targetMinutes: 26, description: '4 × (2 min trote + 2 min caminata)' },
    { fromWeek: 9, toWeek: 12, modality: 'run', description: 'Aceleraciones 10–20 m, desaceleración, cambios de dirección, saltos de baja amplitud y técnica de carrera. Carrera progresiva según tolerancia.' },
    { fromWeek: 13, toWeek: 16, modality: 'run', description: 'Sprints cortos, carrera intermitente, cambios de dirección y trabajo con balón o juegos reducidos según tolerancia.' },
  ];
}

/** Tuesday/Friday low-intensity cardio = weekly target − Saturday minutes. */
function weekdayCardio(weeks: WeekRule[], saturday: CardioBlueprint[]) {
  const tuesday: CardioBlueprint[] = [];
  const friday: CardioBlueprint[] = [];
  for (const week of weeks) {
    const target = week.cardioTargetMinutes;
    const n = week.weekNumber;
    if (target == null) {
      const description = 'Cardio de baja intensidad según tolerancia';
      tuesday.push({ fromWeek: n, toWeek: n, modality: 'other', description });
      friday.push({ fromWeek: n, toWeek: n, modality: 'other', description });
      continue;
    }
    const sat = saturday.find((c) => c.fromWeek <= n && n <= c.toWeek)!;
    const [tue, fri] = splitCardioRemainder({
      weeklyTargetMinutes: target,
      fixedSessionMinutes: sat.targetMinutes ?? 0,
      flexibleSessions: 2,
    });
    tuesday.push({ fromWeek: n, toWeek: n, modality: 'other', targetMinutes: tue, description: `Cardio de baja intensidad ${tue} min` });
    friday.push({ fromWeek: n, toWeek: n, modality: 'other', targetMinutes: fri, description: `Cardio de baja intensidad ${fri} min` });
  }
  return { tuesday, friday };
}

/** Programs that can be imported by key (onboarding, program catalog). */
export const programBlueprints: Record<string, () => ProgramBlueprint> = {
  [ATHLETIC_PREP_KEY]: buildAthleticPrepProgram,
  [FULL_BODY_3D_KEY]: buildFullBody3Program,
  [UPPER_LOWER_4D_KEY]: buildUpperLower4Program,
};
