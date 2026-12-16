import type { ProgramBlueprint, TemplateExerciseBlueprint } from '../blueprint.ts';
import type { PrescriptionTemplate, WeekRule } from '../periodization.ts';

export const FULL_BODY_3D_KEY = 'full-body-3d';
export const UPPER_LOWER_4D_KEY = 'upper-lower-4d';

const ex = (exerciseKey: string, prescription: PrescriptionTemplate, notes?: string): TemplateExerciseBlueprint => ({
  exerciseKey,
  prescription,
  notes,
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

/** Three 4-week blocks, each ending in a deload week: base, hypertrophy and strength, intensity. */
function blockWeeks(): WeekRule[] {
  return [
    W(1, 1, [2, 3], [8, 12], [3, 4], 2),
    W(2, 1, [2, 3], [8, 12], [3, 3], 2),
    W(3, 1, [3, 3], [8, 10], [2, 3], 2),
    W(4, 1, [2, 2], [8, 10], [4, 4], 2, { isDeload: true, notes: 'Descarga: menor volumen para asimilar el bloque.' }),
    W(5, 2, [3, 3], [6, 10], [3, 3], 3),
    W(6, 2, [3, 3], [6, 10], [2, 3], 3),
    W(7, 2, [3, 4], [6, 10], [2, 2], 3, { notes: '4 series sólo si el volumen se tolera.' }),
    W(8, 2, [2, 2], [6, 10], [4, 4], 2, { isDeload: true, notes: 'Descarga: menor volumen para asimilar el bloque.' }),
    W(9, 3, [3, 3], [4, 6], [3, 3], 3),
    W(10, 3, [3, 4], [4, 6], [2, 3], 3),
    W(11, 3, [3, 4], [4, 6], [1, 2], 3),
    W(12, 3, [2, 2], [4, 6], [4, 4], 2, { isDeload: true, notes: 'Descarga final antes de cambiar de programa.' }),
  ];
}

const blockPhases: ProgramBlueprint['phases'] = [
  { number: 1, name: 'Base y técnica', startWeek: 1, endWeek: 4, goals: ['Técnica de ejercicios', 'Tolerancia al entrenamiento', 'Base de fuerza'] },
  { number: 2, name: 'Hipertrofia y fuerza', startWeek: 5, endWeek: 8, goals: ['Desarrollo de hipertrofia', 'Aumento de fuerza'] },
  { number: 3, name: 'Intensidad', startWeek: 9, endWeek: 12, goals: ['Fuerza de mayor intensidad', 'Progresión de cargas'] },
];

/** "Full body 3 días", 12 weeks: Monday, Wednesday and Friday. */
export function buildFullBody3Program(): ProgramBlueprint {
  return {
    key: FULL_BODY_3D_KEY,
    name: 'Full body 3 días',
    description:
      'Programa de 12 semanas con tres sesiones de cuerpo completo (lunes, miércoles y viernes). Ideal para ' +
      'empezar o retomar el gimnasio con poco tiempo: cada sesión trabaja pierna, empuje y tirón, con una ' +
      'semana de descarga al final de cada bloque de cuatro semanas.',
    goals: ['Fuerza', 'Hipertrofia', 'Salud general'],
    durationWeeks: 12,
    phases: blockPhases,
    weeks: blockWeeks(),
    templates: [
      {
        key: 'full_a',
        name: 'Full body A',
        focus: 'Sentadilla y press',
        type: 'strength',
        weekday: 1,
        isLegDemanding: true,
        exercises: [
          ex('back_squat', { role: 'primary', baseSets: 3, baseRepsMin: 6, baseRepsMax: 8, restSeconds: 150 }),
          ex('bench_press', { role: 'primary', baseSets: 3, baseRepsMin: 6, baseRepsMax: 8, restSeconds: 150 }),
          ex('chest_supported_row', { role: 'secondary', baseSets: 3, baseRepsMin: 8, baseRepsMax: 10, restSeconds: 120 }),
          ex('leg_curl', { role: 'accessory', baseSets: 2, baseRepsMin: 10, baseRepsMax: 12, restSeconds: 75 }),
          ex('face_pull', { role: 'accessory', baseSets: 2, baseRepsMin: 15, baseRepsMax: 15, restSeconds: 60 }),
          ex('pallof_press', { role: 'accessory', baseSets: 2, baseRepsMin: 12, baseRepsMax: 12, restSeconds: 60, perSide: true }),
        ],
      },
      {
        key: 'full_b',
        name: 'Full body B',
        focus: 'Peso muerto y tirón',
        type: 'strength',
        weekday: 3,
        isLegDemanding: true,
        exercises: [
          ex('trap_bar_deadlift', { role: 'primary', baseSets: 3, baseRepsMin: 5, baseRepsMax: 6, restSeconds: 150 }),
          ex('db_shoulder_press', { role: 'secondary', baseSets: 3, baseRepsMin: 8, baseRepsMax: 10, restSeconds: 120 }),
          ex('lat_pulldown', { role: 'secondary', baseSets: 3, baseRepsMin: 8, baseRepsMax: 10, restSeconds: 120 }),
          ex('step_up', { role: 'accessory', baseSets: 2, baseRepsMin: 8, baseRepsMax: 10, restSeconds: 90, perSide: true }),
          ex('standing_calf_raise', { role: 'accessory', baseSets: 3, baseRepsMin: 12, baseRepsMax: 15, restSeconds: 60 }),
          ex('biceps_curl', { role: 'accessory', baseSets: 2, baseRepsMin: 12, baseRepsMax: 12, restSeconds: 60 }),
        ],
      },
      {
        key: 'full_c',
        name: 'Full body C',
        focus: 'Unilateral y volumen',
        type: 'strength',
        weekday: 5,
        exercises: [
          ex('bulgarian_split_squat', { role: 'secondary', baseSets: 3, baseRepsMin: 8, baseRepsMax: 10, restSeconds: 120, perSide: true }),
          ex('incline_db_press', { role: 'secondary', baseSets: 3, baseRepsMin: 8, baseRepsMax: 10, restSeconds: 120 }),
          ex('seated_cable_row', { role: 'secondary', baseSets: 3, baseRepsMin: 10, baseRepsMax: 12, restSeconds: 90 }),
          ex('romanian_deadlift', { role: 'accessory', baseSets: 2, baseRepsMin: 8, baseRepsMax: 10, restSeconds: 120 }),
          ex('lateral_raise', { role: 'accessory', baseSets: 2, baseRepsMin: 12, baseRepsMax: 15, restSeconds: 60 }),
          ex('triceps_extension', { role: 'accessory', baseSets: 2, baseRepsMin: 12, baseRepsMax: 12, restSeconds: 60 }),
          ex('farmers_carry', { role: 'accessory', baseSets: 3, distanceMeters: 30, restSeconds: 60 }),
        ],
      },
    ],
  };
}

/** "Torso / Pierna 4 días", 12 weeks: Monday, Tuesday, Thursday and Friday. */
export function buildUpperLower4Program(): ProgramBlueprint {
  return {
    key: UPPER_LOWER_4D_KEY,
    name: 'Torso / Pierna 4 días',
    description:
      'Programa de 12 semanas con división torso / pierna en cuatro sesiones (lunes, martes, jueves y viernes). ' +
      'Más volumen por grupo muscular que el full body, con descanso el miércoles y el fin de semana y una ' +
      'semana de descarga al final de cada bloque de cuatro semanas.',
    goals: ['Fuerza', 'Hipertrofia', 'Estética'],
    durationWeeks: 12,
    phases: blockPhases,
    weeks: blockWeeks(),
    templates: [
      {
        key: 'upper_1',
        name: 'Torso A',
        focus: 'Empuje horizontal',
        type: 'strength',
        weekday: 1,
        exercises: [
          ex('bench_press', { role: 'primary', baseSets: 3, baseRepsMin: 6, baseRepsMax: 8, restSeconds: 150 }),
          ex('chest_supported_row', { role: 'secondary', baseSets: 3, baseRepsMin: 8, baseRepsMax: 10, restSeconds: 120 }),
          ex('db_shoulder_press', { role: 'accessory', baseSets: 2, baseRepsMin: 8, baseRepsMax: 10, restSeconds: 90 }),
          ex('lat_pulldown', { role: 'accessory', baseSets: 3, baseRepsMin: 10, baseRepsMax: 10, restSeconds: 90 }),
          ex('biceps_curl', { role: 'accessory', baseSets: 2, baseRepsMin: 12, baseRepsMax: 12, restSeconds: 60 }),
          ex('triceps_extension', { role: 'accessory', baseSets: 2, baseRepsMin: 12, baseRepsMax: 12, restSeconds: 60 }),
        ],
      },
      {
        key: 'lower_1',
        name: 'Pierna A',
        focus: 'Sentadilla',
        type: 'strength',
        weekday: 2,
        isLegDemanding: true,
        exercises: [
          ex('back_squat', { role: 'primary', baseSets: 3, baseRepsMin: 6, baseRepsMax: 8, restSeconds: 150 }),
          ex('romanian_deadlift', { role: 'secondary', baseSets: 3, baseRepsMin: 8, baseRepsMax: 8, restSeconds: 120 }),
          ex('leg_curl', { role: 'accessory', baseSets: 2, baseRepsMin: 10, baseRepsMax: 12, restSeconds: 75 }),
          ex('standing_calf_raise', { role: 'accessory', baseSets: 3, baseRepsMin: 12, baseRepsMax: 15, restSeconds: 60 }),
          ex('pallof_press', { role: 'accessory', baseSets: 2, baseRepsMin: 12, baseRepsMax: 12, restSeconds: 60, perSide: true }),
        ],
      },
      {
        key: 'upper_2',
        name: 'Torso B',
        focus: 'Empuje inclinado y tirón vertical',
        type: 'strength',
        weekday: 4,
        exercises: [
          ex('incline_db_press', { role: 'primary', baseSets: 3, baseRepsMin: 8, baseRepsMax: 10, restSeconds: 120 }),
          ex('assisted_pull_up', { role: 'secondary', baseSets: 3, baseRepsMin: 8, baseRepsMax: 10, restSeconds: 120 }),
          ex('seated_cable_row', { role: 'accessory', baseSets: 3, baseRepsMin: 10, baseRepsMax: 12, restSeconds: 90 }),
          ex('lateral_raise', { role: 'accessory', baseSets: 2, baseRepsMin: 12, baseRepsMax: 15, restSeconds: 60 }),
          ex('face_pull', { role: 'accessory', baseSets: 2, baseRepsMin: 15, baseRepsMax: 15, restSeconds: 60 }),
          ex('push_up', { role: 'accessory', baseSets: 2, baseRepsMin: 10, baseRepsMax: 12, restSeconds: 60 }),
        ],
      },
      {
        key: 'lower_2',
        name: 'Pierna B',
        focus: 'Peso muerto y unilateral',
        type: 'strength',
        weekday: 5,
        isLegDemanding: true,
        exercises: [
          ex('trap_bar_deadlift', { role: 'primary', baseSets: 3, baseRepsMin: 5, baseRepsMax: 6, restSeconds: 150 }),
          ex('leg_press', { role: 'secondary', baseSets: 3, baseRepsMin: 10, baseRepsMax: 10, restSeconds: 120 }),
          ex('bulgarian_split_squat', { role: 'accessory', baseSets: 2, baseRepsMin: 8, baseRepsMax: 8, restSeconds: 90, perSide: true }),
          ex('seated_soleus_raise', { role: 'accessory', baseSets: 3, baseRepsMin: 12, baseRepsMax: 15, restSeconds: 60 }),
          ex('copenhagen_short', { role: 'accessory', baseSets: 2, baseRepsMin: 6, baseRepsMax: 6, perSide: true }),
        ],
      },
    ],
  };
}
