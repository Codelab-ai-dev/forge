import type { ExerciseSeed } from '../blueprint.ts';

/** Initial strength library. Muscle groups are stable keys localized by the UI. */
export const exerciseSeeds: ExerciseSeed[] = [
  // Lower body A
  {
    key: 'back_squat',
    name: 'Sentadilla con barra',
    category: 'strength',
    region: 'lower',
    primaryMuscles: ['quads', 'glutes'],
    secondaryMuscles: ['adductors', 'lower_back'],
    loadType: 'barbellTotal',
    allowsOneRepMaxEstimate: true,
    instructions: 'Barra sobre trapecios, pies a la anchura de hombros. ' +
      'Baja controlando con el tronco firme hasta la profundidad que ' +
      'permita mantener la espalda neutra y sube empujando el suelo.',
    alternatives: ['leg_press'],
  },
  {
    key: 'romanian_deadlift',
    name: 'Peso muerto rumano',
    category: 'strength',
    region: 'lower',
    primaryMuscles: ['hamstrings', 'glutes'],
    secondaryMuscles: ['lower_back'],
    loadType: 'barbellTotal',
    allowsOneRepMaxEstimate: true,
    instructions: 'Rodillas ligeramente flexionadas, lleva la cadera atrás ' +
      'con la barra pegada a las piernas hasta notar tensión en ' +
      'isquiotibiales, sin redondear la espalda.',
  },
  {
    key: 'bulgarian_split_squat',
    name: 'Sentadilla búlgara',
    category: 'strength',
    region: 'lower',
    primaryMuscles: ['quads', 'glutes'],
    secondaryMuscles: ['adductors'],
    loadType: 'dumbbellEach',
    isUnilateral: true,
    instructions: 'Pie trasero apoyado en un banco. Baja en vertical hasta ' +
      'que la rodilla trasera se acerque al suelo; mantén la rodilla ' +
      'delantera alineada con el pie.',
    alternatives: ['step_up'],
  },
  {
    key: 'leg_curl',
    name: 'Curl femoral',
    category: 'strength',
    region: 'lower',
    primaryMuscles: ['hamstrings'],
    loadType: 'machine',
    instructions: 'Ajusta el eje de la máquina a la rodilla. Flexiona sin ' +
      'despegar la cadera y baja en 2–3 segundos.',
    alternatives: ['nordic_assisted'],
  },
  {
    key: 'standing_calf_raise',
    name: 'Elevación de gemelos de pie',
    category: 'strength',
    region: 'lower',
    primaryMuscles: ['calves'],
    loadType: 'machine',
    instructions: 'Rodillas extendidas, sube a puntillas completamente, ' +
      'pausa arriba y baja hasta estirar el tobillo.',
  },
  {
    key: 'pallof_press',
    name: 'Pallof press',
    category: 'core',
    region: 'core',
    primaryMuscles: ['core'],
    loadType: 'band',
    isUnilateral: true,
    instructions: 'De lado a la polea o banda, empuja las manos al frente y ' +
      'resiste la rotación sin mover la pelvis.',
  },
  // Upper body A
  {
    key: 'bench_press',
    name: 'Press banca',
    category: 'strength',
    region: 'upper',
    primaryMuscles: ['chest'],
    secondaryMuscles: ['triceps', 'shoulders'],
    loadType: 'barbellTotal',
    allowsOneRepMaxEstimate: true,
    instructions: 'Escápulas retraídas, pies firmes. Baja la barra al pecho ' +
      'con control y empuja sin perder la posición de los hombros.',
  },
  {
    key: 'chest_supported_row',
    name: 'Remo con apoyo de pecho',
    category: 'strength',
    region: 'upper',
    primaryMuscles: ['lats', 'upper_back'],
    secondaryMuscles: ['biceps', 'rear_delts'],
    loadType: 'dumbbellEach',
    instructions: 'Pecho apoyado en banco inclinado. Tira de los codos hacia ' +
      'la cadera y junta escápulas sin despegar el pecho.',
    alternatives: ['seated_cable_row'],
  },
  {
    key: 'db_shoulder_press',
    name: 'Press militar con mancuernas',
    category: 'strength',
    region: 'upper',
    primaryMuscles: ['shoulders'],
    secondaryMuscles: ['triceps'],
    loadType: 'dumbbellEach',
    instructions: 'Sentado o de pie con el abdomen firme. Empuja las ' +
      'mancuernas por encima de la cabeza sin arquear la zona lumbar.',
  },
  {
    key: 'lat_pulldown',
    name: 'Jalón al pecho',
    category: 'strength',
    region: 'upper',
    primaryMuscles: ['lats'],
    secondaryMuscles: ['biceps'],
    loadType: 'machine',
    instructions: 'Agarre algo más ancho que los hombros. Lleva la barra a la ' +
      'parte alta del pecho bajando los codos, sin balancear el tronco.',
    alternatives: ['assisted_pull_up'],
  },
  {
    key: 'face_pull',
    name: 'Face pulls',
    category: 'strength',
    region: 'upper',
    primaryMuscles: ['rear_delts'],
    secondaryMuscles: ['upper_back'],
    loadType: 'machine',
    instructions: 'Cuerda en polea alta. Tira hacia la cara separando las ' +
      'manos y rotando los hombros hacia fuera.',
  },
  {
    key: 'biceps_curl',
    name: 'Curl de bíceps',
    category: 'strength',
    region: 'upper',
    primaryMuscles: ['biceps'],
    loadType: 'dumbbellEach',
    instructions: 'Codos pegados al tronco; sube sin balanceo y baja ' +
      'controlando.',
  },
  {
    key: 'triceps_extension',
    name: 'Extensión de tríceps',
    category: 'strength',
    region: 'upper',
    primaryMuscles: ['triceps'],
    loadType: 'machine',
    instructions: 'En polea, codos fijos junto al cuerpo; extiende por ' +
      'completo y vuelve con control.',
  },
  // Lower body B
  {
    key: 'trap_bar_deadlift',
    name: 'Peso muerto con trap bar',
    category: 'strength',
    region: 'lower',
    primaryMuscles: ['glutes', 'quads', 'hamstrings'],
    secondaryMuscles: ['lower_back', 'traps'],
    loadType: 'barbellTotal',
    allowsOneRepMaxEstimate: true,
    instructions: 'Dentro de la barra, espalda neutra y brazos largos. ' +
      'Empuja el suelo y extiende cadera y rodillas a la vez.',
  },
  {
    key: 'leg_press',
    name: 'Prensa de piernas',
    category: 'strength',
    region: 'lower',
    primaryMuscles: ['quads', 'glutes'],
    loadType: 'machine',
    instructions: 'Baja hasta donde la pelvis siga apoyada en el respaldo y ' +
      'empuja sin bloquear las rodillas de golpe.',
  },
  {
    key: 'step_up',
    name: 'Step-up',
    category: 'strength',
    region: 'lower',
    primaryMuscles: ['quads', 'glutes'],
    loadType: 'dumbbellEach',
    isUnilateral: true,
    instructions: 'Sube al cajón empujando con la pierna de arriba, sin ' +
      'impulsarte con la de abajo; baja controlando.',
    alternatives: ['bulgarian_split_squat'],
  },
  {
    key: 'seated_soleus_raise',
    name: 'Elevación de sóleo sentado',
    category: 'strength',
    region: 'lower',
    primaryMuscles: ['calves'],
    loadType: 'machine',
    instructions: 'Rodillas a 90°, carga sobre los muslos. Recorrido ' +
      'completo del tobillo con pausa arriba.',
  },
  {
    key: 'copenhagen_short',
    name: 'Copenhagen corto asistido',
    category: 'core',
    region: 'lower',
    primaryMuscles: ['adductors'],
    secondaryMuscles: ['core'],
    loadType: 'bodyweight',
    isUnilateral: true,
    instructions: 'Plancha lateral con la rodilla de la pierna de arriba ' +
      'apoyada en un banco (palanca corta). Eleva la cadera y mantén la ' +
      'línea del cuerpo.',
  },
  {
    key: 'nordic_assisted',
    name: 'Nordic Hamstring Curl asistido',
    category: 'strength',
    region: 'lower',
    primaryMuscles: ['hamstrings'],
    loadType: 'bodyweightAssisted',
    instructions: 'Tobillos sujetos, cuerpo recto de rodillas a cabeza. ' +
      'Desciende lo más lento posible con ayuda de banda o de las manos y ' +
      'vuelve apoyándote.',
    alternatives: ['leg_curl'],
  },
  // Upper body B
  {
    key: 'incline_db_press',
    name: 'Press inclinado con mancuernas',
    category: 'strength',
    region: 'upper',
    primaryMuscles: ['chest'],
    secondaryMuscles: ['shoulders', 'triceps'],
    loadType: 'dumbbellEach',
    instructions: 'Banco a 30–45°. Baja las mancuernas a los lados del pecho ' +
      'y empuja manteniendo las escápulas apoyadas.',
  },
  {
    key: 'assisted_pull_up',
    name: 'Dominadas asistidas',
    category: 'strength',
    region: 'upper',
    primaryMuscles: ['lats'],
    secondaryMuscles: ['biceps', 'upper_back'],
    loadType: 'bodyweightAssisted',
    instructions: 'Con máquina o banda. Registra la asistencia: menos ' +
      'asistencia significa más carga real.',
    alternatives: ['lat_pulldown'],
  },
  {
    key: 'seated_cable_row',
    name: 'Remo sentado',
    category: 'strength',
    region: 'upper',
    primaryMuscles: ['lats', 'upper_back'],
    secondaryMuscles: ['biceps'],
    loadType: 'machine',
    instructions: 'Tronco estable, tira hacia el abdomen llevando los codos ' +
      'atrás; no compenses con la espalda baja.',
    alternatives: ['chest_supported_row'],
  },
  {
    key: 'lateral_raise',
    name: 'Elevaciones laterales',
    category: 'strength',
    region: 'upper',
    primaryMuscles: ['shoulders'],
    loadType: 'dumbbellEach',
    instructions: 'Codos ligeramente flexionados; sube hasta la altura de ' +
      'los hombros sin encoger el trapecio.',
  },
  {
    key: 'push_up',
    name: 'Flexiones',
    category: 'strength',
    region: 'upper',
    primaryMuscles: ['chest'],
    secondaryMuscles: ['triceps', 'shoulders', 'core'],
    loadType: 'bodyweight',
    instructions: 'Cuerpo en línea, manos algo más anchas que los hombros. ' +
      'Baja el pecho cerca del suelo y empuja.',
    alternatives: ['machine_chest_press'],
  },
  {
    key: 'machine_chest_press',
    name: 'Press en máquina',
    category: 'strength',
    region: 'upper',
    primaryMuscles: ['chest'],
    secondaryMuscles: ['triceps', 'shoulders'],
    loadType: 'machine',
    instructions: 'Ajusta el asiento para que las asas queden a la altura ' +
      'del pecho medio; empuja sin despegar la espalda.',
    alternatives: ['push_up'],
  },
  {
    key: 'farmers_carry',
    name: "Farmer's Carry",
    category: 'carry',
    region: 'fullBody',
    primaryMuscles: ['forearms', 'traps', 'core'],
    loadType: 'dumbbellEach',
    instructions: 'Una carga en cada mano, camina erguido con pasos cortos ' +
      'y hombros abajo.',
  },
];
