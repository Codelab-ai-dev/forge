import '../../../features/training_programs/domain/program_blueprint.dart';
import '../../../shared/models/enums.dart';

/// Initial strength library. Muscle groups are stable keys localized by the
/// UI (see `muscleGroupLabel`).
const exerciseSeeds = <ExerciseSeed>[
  // Lower body A
  ExerciseSeed(
    key: 'back_squat',
    name: 'Sentadilla con barra',
    category: ExerciseCategory.strength,
    region: BodyRegion.lower,
    primaryMuscles: ['quads', 'glutes'],
    secondaryMuscles: ['adductors', 'lower_back'],
    loadType: LoadType.barbellTotal,
    allowsOneRepMaxEstimate: true,
    instructions: 'Barra sobre trapecios, pies a la anchura de hombros. '
        'Baja controlando con el tronco firme hasta la profundidad que '
        'permita mantener la espalda neutra y sube empujando el suelo.',
    alternatives: ['leg_press'],
  ),
  ExerciseSeed(
    key: 'romanian_deadlift',
    name: 'Peso muerto rumano',
    category: ExerciseCategory.strength,
    region: BodyRegion.lower,
    primaryMuscles: ['hamstrings', 'glutes'],
    secondaryMuscles: ['lower_back'],
    loadType: LoadType.barbellTotal,
    allowsOneRepMaxEstimate: true,
    instructions: 'Rodillas ligeramente flexionadas, lleva la cadera atrás '
        'con la barra pegada a las piernas hasta notar tensión en '
        'isquiotibiales, sin redondear la espalda.',
  ),
  ExerciseSeed(
    key: 'bulgarian_split_squat',
    name: 'Sentadilla búlgara',
    category: ExerciseCategory.strength,
    region: BodyRegion.lower,
    primaryMuscles: ['quads', 'glutes'],
    secondaryMuscles: ['adductors'],
    loadType: LoadType.dumbbellEach,
    isUnilateral: true,
    instructions: 'Pie trasero apoyado en un banco. Baja en vertical hasta '
        'que la rodilla trasera se acerque al suelo; mantén la rodilla '
        'delantera alineada con el pie.',
    alternatives: ['step_up'],
  ),
  ExerciseSeed(
    key: 'leg_curl',
    name: 'Curl femoral',
    category: ExerciseCategory.strength,
    region: BodyRegion.lower,
    primaryMuscles: ['hamstrings'],
    loadType: LoadType.machine,
    instructions: 'Ajusta el eje de la máquina a la rodilla. Flexiona sin '
        'despegar la cadera y baja en 2–3 segundos.',
    alternatives: ['nordic_assisted'],
  ),
  ExerciseSeed(
    key: 'standing_calf_raise',
    name: 'Elevación de gemelos de pie',
    category: ExerciseCategory.strength,
    region: BodyRegion.lower,
    primaryMuscles: ['calves'],
    loadType: LoadType.machine,
    instructions: 'Rodillas extendidas, sube a puntillas completamente, '
        'pausa arriba y baja hasta estirar el tobillo.',
  ),
  ExerciseSeed(
    key: 'pallof_press',
    name: 'Pallof press',
    category: ExerciseCategory.core,
    region: BodyRegion.core,
    primaryMuscles: ['core'],
    loadType: LoadType.band,
    isUnilateral: true,
    instructions: 'De lado a la polea o banda, empuja las manos al frente y '
        'resiste la rotación sin mover la pelvis.',
  ),
  // Upper body A
  ExerciseSeed(
    key: 'bench_press',
    name: 'Press banca',
    category: ExerciseCategory.strength,
    region: BodyRegion.upper,
    primaryMuscles: ['chest'],
    secondaryMuscles: ['triceps', 'shoulders'],
    loadType: LoadType.barbellTotal,
    allowsOneRepMaxEstimate: true,
    instructions: 'Escápulas retraídas, pies firmes. Baja la barra al pecho '
        'con control y empuja sin perder la posición de los hombros.',
  ),
  ExerciseSeed(
    key: 'chest_supported_row',
    name: 'Remo con apoyo de pecho',
    category: ExerciseCategory.strength,
    region: BodyRegion.upper,
    primaryMuscles: ['lats', 'upper_back'],
    secondaryMuscles: ['biceps', 'rear_delts'],
    loadType: LoadType.dumbbellEach,
    instructions: 'Pecho apoyado en banco inclinado. Tira de los codos hacia '
        'la cadera y junta escápulas sin despegar el pecho.',
    alternatives: ['seated_cable_row'],
  ),
  ExerciseSeed(
    key: 'db_shoulder_press',
    name: 'Press militar con mancuernas',
    category: ExerciseCategory.strength,
    region: BodyRegion.upper,
    primaryMuscles: ['shoulders'],
    secondaryMuscles: ['triceps'],
    loadType: LoadType.dumbbellEach,
    instructions: 'Sentado o de pie con el abdomen firme. Empuja las '
        'mancuernas por encima de la cabeza sin arquear la zona lumbar.',
  ),
  ExerciseSeed(
    key: 'lat_pulldown',
    name: 'Jalón al pecho',
    category: ExerciseCategory.strength,
    region: BodyRegion.upper,
    primaryMuscles: ['lats'],
    secondaryMuscles: ['biceps'],
    loadType: LoadType.machine,
    instructions: 'Agarre algo más ancho que los hombros. Lleva la barra a la '
        'parte alta del pecho bajando los codos, sin balancear el tronco.',
    alternatives: ['assisted_pull_up'],
  ),
  ExerciseSeed(
    key: 'face_pull',
    name: 'Face pulls',
    category: ExerciseCategory.strength,
    region: BodyRegion.upper,
    primaryMuscles: ['rear_delts'],
    secondaryMuscles: ['upper_back'],
    loadType: LoadType.machine,
    instructions: 'Cuerda en polea alta. Tira hacia la cara separando las '
        'manos y rotando los hombros hacia fuera.',
  ),
  ExerciseSeed(
    key: 'biceps_curl',
    name: 'Curl de bíceps',
    category: ExerciseCategory.strength,
    region: BodyRegion.upper,
    primaryMuscles: ['biceps'],
    loadType: LoadType.dumbbellEach,
    instructions: 'Codos pegados al tronco; sube sin balanceo y baja '
        'controlando.',
  ),
  ExerciseSeed(
    key: 'triceps_extension',
    name: 'Extensión de tríceps',
    category: ExerciseCategory.strength,
    region: BodyRegion.upper,
    primaryMuscles: ['triceps'],
    loadType: LoadType.machine,
    instructions: 'En polea, codos fijos junto al cuerpo; extiende por '
        'completo y vuelve con control.',
  ),
  // Lower body B
  ExerciseSeed(
    key: 'trap_bar_deadlift',
    name: 'Peso muerto con trap bar',
    category: ExerciseCategory.strength,
    region: BodyRegion.lower,
    primaryMuscles: ['glutes', 'quads', 'hamstrings'],
    secondaryMuscles: ['lower_back', 'traps'],
    loadType: LoadType.barbellTotal,
    allowsOneRepMaxEstimate: true,
    instructions: 'Dentro de la barra, espalda neutra y brazos largos. '
        'Empuja el suelo y extiende cadera y rodillas a la vez.',
  ),
  ExerciseSeed(
    key: 'leg_press',
    name: 'Prensa de piernas',
    category: ExerciseCategory.strength,
    region: BodyRegion.lower,
    primaryMuscles: ['quads', 'glutes'],
    loadType: LoadType.machine,
    instructions: 'Baja hasta donde la pelvis siga apoyada en el respaldo y '
        'empuja sin bloquear las rodillas de golpe.',
  ),
  ExerciseSeed(
    key: 'step_up',
    name: 'Step-up',
    category: ExerciseCategory.strength,
    region: BodyRegion.lower,
    primaryMuscles: ['quads', 'glutes'],
    loadType: LoadType.dumbbellEach,
    isUnilateral: true,
    instructions: 'Sube al cajón empujando con la pierna de arriba, sin '
        'impulsarte con la de abajo; baja controlando.',
    alternatives: ['bulgarian_split_squat'],
  ),
  ExerciseSeed(
    key: 'seated_soleus_raise',
    name: 'Elevación de sóleo sentado',
    category: ExerciseCategory.strength,
    region: BodyRegion.lower,
    primaryMuscles: ['calves'],
    loadType: LoadType.machine,
    instructions: 'Rodillas a 90°, carga sobre los muslos. Recorrido '
        'completo del tobillo con pausa arriba.',
  ),
  ExerciseSeed(
    key: 'copenhagen_short',
    name: 'Copenhagen corto asistido',
    category: ExerciseCategory.core,
    region: BodyRegion.lower,
    primaryMuscles: ['adductors'],
    secondaryMuscles: ['core'],
    loadType: LoadType.bodyweight,
    isUnilateral: true,
    instructions: 'Plancha lateral con la rodilla de la pierna de arriba '
        'apoyada en un banco (palanca corta). Eleva la cadera y mantén la '
        'línea del cuerpo.',
  ),
  ExerciseSeed(
    key: 'nordic_assisted',
    name: 'Nordic Hamstring Curl asistido',
    category: ExerciseCategory.strength,
    region: BodyRegion.lower,
    primaryMuscles: ['hamstrings'],
    loadType: LoadType.bodyweightAssisted,
    instructions: 'Tobillos sujetos, cuerpo recto de rodillas a cabeza. '
        'Desciende lo más lento posible con ayuda de banda o de las manos y '
        'vuelve apoyándote.',
    alternatives: ['leg_curl'],
  ),
  // Upper body B
  ExerciseSeed(
    key: 'incline_db_press',
    name: 'Press inclinado con mancuernas',
    category: ExerciseCategory.strength,
    region: BodyRegion.upper,
    primaryMuscles: ['chest'],
    secondaryMuscles: ['shoulders', 'triceps'],
    loadType: LoadType.dumbbellEach,
    instructions: 'Banco a 30–45°. Baja las mancuernas a los lados del pecho '
        'y empuja manteniendo las escápulas apoyadas.',
  ),
  ExerciseSeed(
    key: 'assisted_pull_up',
    name: 'Dominadas asistidas',
    category: ExerciseCategory.strength,
    region: BodyRegion.upper,
    primaryMuscles: ['lats'],
    secondaryMuscles: ['biceps', 'upper_back'],
    loadType: LoadType.bodyweightAssisted,
    instructions: 'Con máquina o banda. Registra la asistencia: menos '
        'asistencia significa más carga real.',
    alternatives: ['lat_pulldown'],
  ),
  ExerciseSeed(
    key: 'seated_cable_row',
    name: 'Remo sentado',
    category: ExerciseCategory.strength,
    region: BodyRegion.upper,
    primaryMuscles: ['lats', 'upper_back'],
    secondaryMuscles: ['biceps'],
    loadType: LoadType.machine,
    instructions: 'Tronco estable, tira hacia el abdomen llevando los codos '
        'atrás; no compenses con la espalda baja.',
    alternatives: ['chest_supported_row'],
  ),
  ExerciseSeed(
    key: 'lateral_raise',
    name: 'Elevaciones laterales',
    category: ExerciseCategory.strength,
    region: BodyRegion.upper,
    primaryMuscles: ['shoulders'],
    loadType: LoadType.dumbbellEach,
    instructions: 'Codos ligeramente flexionados; sube hasta la altura de '
        'los hombros sin encoger el trapecio.',
  ),
  ExerciseSeed(
    key: 'push_up',
    name: 'Flexiones',
    category: ExerciseCategory.strength,
    region: BodyRegion.upper,
    primaryMuscles: ['chest'],
    secondaryMuscles: ['triceps', 'shoulders', 'core'],
    loadType: LoadType.bodyweight,
    instructions: 'Cuerpo en línea, manos algo más anchas que los hombros. '
        'Baja el pecho cerca del suelo y empuja.',
    alternatives: ['machine_chest_press'],
  ),
  ExerciseSeed(
    key: 'machine_chest_press',
    name: 'Press en máquina',
    category: ExerciseCategory.strength,
    region: BodyRegion.upper,
    primaryMuscles: ['chest'],
    secondaryMuscles: ['triceps', 'shoulders'],
    loadType: LoadType.machine,
    instructions: 'Ajusta el asiento para que las asas queden a la altura '
        'del pecho medio; empuja sin despegar la espalda.',
    alternatives: ['push_up'],
  ),
  ExerciseSeed(
    key: 'farmers_carry',
    name: "Farmer's Carry",
    category: ExerciseCategory.carry,
    region: BodyRegion.fullBody,
    primaryMuscles: ['forearms', 'traps', 'core'],
    loadType: LoadType.dumbbellEach,
    instructions: 'Una carga en cada mano, camina erguido con pasos cortos '
        'y hombros abajo.',
  ),
];
