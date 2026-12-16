import '../../../features/training_programs/domain/program_blueprint.dart';
import '../../../shared/models/enums.dart';

const _fifa11 = 'Este tipo de ejercicio forma parte del calentamiento FIFA 11+ '
    '(FIFA Medical). Consulta el material oficial para el protocolo completo.';

/// Initial mobility and prevention library. Text written for FORGE; no
/// third-party material is reproduced.
const mobilitySeeds = <MobilitySeed>[
  MobilitySeed(
    key: 'ankle_wall',
    name: 'Tobillo hacia pared',
    zone: 'Tobillo',
    description: 'Movilidad de dorsiflexión del tobillo en carga.',
    instructions: 'De pie frente a una pared, un pie adelantado. Lleva la '
        'rodilla hacia la pared sin despegar el talón y vuelve. Aleja el pie '
        'cuando la rodilla toque con facilidad.',
    initialDosage: '2 × 10 por lado',
    commonErrors: 'Levantar el talón; dejar que el arco del pie colapse; '
        'llevar la rodilla hacia dentro.',
    variants: 'Con banda tirando del tobillo hacia atrás; con carga ligera '
        'sobre la rodilla.',
    level: MobilityLevel.basic,
  ),
  MobilitySeed(
    key: 'hip_90_90',
    name: 'Cadera 90/90',
    zone: 'Cadera',
    description: 'Rotación interna y externa de cadera sentado.',
    instructions: 'Sentado con ambas rodillas a 90°, una delante y otra al '
        'lado. Gira las piernas al lado contrario manteniendo el tronco '
        'erguido; usa las manos de apoyo si hace falta.',
    initialDosage: '2 × 8 por lado',
    commonErrors: 'Redondear la espalda; forzar el rango con rebotes.',
    variants: 'Sin apoyo de manos; con inclinación del tronco sobre la '
        'pierna delantera.',
    level: MobilityLevel.basic,
  ),
  MobilitySeed(
    key: 'thoracic_rotation',
    name: 'Rotaciones torácicas',
    zone: 'Columna torácica',
    description: 'Rotación de la parte media de la espalda.',
    instructions: 'Tumbado de lado con las rodillas flexionadas y juntas, '
        'brazos al frente. Abre el brazo de arriba hacia el otro lado '
        'siguiéndolo con la mirada y vuelve.',
    initialDosage: '2 × 8 por lado',
    commonErrors: 'Separar las rodillas; girar desde la zona lumbar.',
    variants: 'En cuadrupedia con la mano detrás de la cabeza.',
    level: MobilityLevel.basic,
  ),
  MobilitySeed(
    key: 'hip_flexor_stretch',
    name: 'Flexores de cadera',
    zone: 'Cadera',
    description: 'Estiramiento de la parte anterior de la cadera.',
    instructions: 'En posición de caballero (una rodilla en el suelo). '
        'Aprieta el glúteo de la pierna de atrás y lleva la pelvis '
        'ligeramente adelante sin arquear la espalda.',
    initialDosage: '2 × 30 s por lado',
    commonErrors: 'Arquear la zona lumbar; adelantar el tronco en lugar de '
        'la pelvis.',
    variants: 'Con el brazo del mismo lado elevado; con el pie trasero '
        'apoyado en un banco.',
    level: MobilityLevel.basic,
  ),
  MobilitySeed(
    key: 'assisted_deep_squat',
    name: 'Sentadilla profunda asistida',
    zone: 'Cadera y tobillo',
    description: 'Mantener la posición baja de sentadilla con apoyo.',
    instructions: 'Sujétate a un poste o marco y baja a sentadilla profunda '
        'con los talones apoyados. Respira y usa los codos para abrir las '
        'rodillas.',
    initialDosage: '2 × 30 s',
    commonErrors: 'Levantar los talones; colapsar las rodillas hacia dentro.',
    variants: 'Con talones elevados en un disco; sin apoyo.',
    level: MobilityLevel.basic,
  ),
  MobilitySeed(
    key: 'single_leg_balance',
    name: 'Equilibrio unipodal',
    zone: 'Tobillo y rodilla',
    description: 'Control postural sobre una pierna.',
    instructions: 'Sobre una pierna con la rodilla ligeramente flexionada y '
        'la pelvis nivelada. Mantén la posición sin apoyarte.',
    initialDosage: '2 × 30 s por lado',
    commonErrors: 'Dejar caer la cadera del lado libre; bloquear la rodilla.',
    variants: 'Ojos cerrados; superficie inestable; pasando un balón.',
    level: MobilityLevel.basic,
    sourceReference: _fifa11,
  ),
  MobilitySeed(
    key: 'nordic_hamstring',
    name: 'Nordic Hamstring Curl',
    zone: 'Isquiotibiales',
    description: 'Trabajo excéntrico de isquiotibiales.',
    instructions: 'De rodillas con los tobillos sujetos. Desciende hacia '
        'delante lo más lento posible con el cuerpo recto y amortigua con '
        'las manos.',
    initialDosage: 'Según el programa (registro en la sesión de fuerza)',
    commonErrors: 'Doblar la cadera; dejarse caer en la parte final sin '
        'control.',
    variants: 'Asistido con banda; rango parcial.',
    level: MobilityLevel.intermediate,
    sourceReference: _fifa11,
  ),
  MobilitySeed(
    key: 'copenhagen_adduction',
    name: 'Copenhagen Adduction',
    zone: 'Aductores',
    description: 'Fortalecimiento de aductores en plancha lateral.',
    instructions: 'Plancha lateral con la pierna de arriba apoyada en un '
        'banco. Empieza con palanca corta (rodilla apoyada) y progresa a '
        'palanca larga (tobillo apoyado).',
    initialDosage: 'Según el programa (registro en la sesión de fuerza)',
    commonErrors: 'Dejar caer la cadera; rotar el tronco.',
    variants: 'Palanca corta; palanca larga; con movimiento de la pierna '
        'libre.',
    level: MobilityLevel.intermediate,
  ),
  MobilitySeed(
    key: 'soleus_raise',
    name: 'Elevación de sóleo',
    zone: 'Pantorrilla',
    description: 'Fortalecimiento del sóleo con rodilla flexionada.',
    instructions: 'Sentado o de pie con la rodilla flexionada, sube a '
        'puntillas y baja lentamente.',
    initialDosage: 'Según el programa (registro en la sesión de fuerza)',
    commonErrors: 'Rango corto; rebotar abajo.',
    variants: 'A una pierna; con carga sobre las rodillas.',
    level: MobilityLevel.basic,
  ),
  MobilitySeed(
    key: 'landing_balance',
    name: 'Equilibrio y aterrizajes',
    zone: 'Rodilla y tobillo',
    description: 'Aprender a aterrizar estable antes de añadir saltos.',
    instructions: 'Saltos pequeños con aterrizaje suave: rodillas alineadas '
        'con los pies, cadera atrás y estabilización de 2 s antes del '
        'siguiente.',
    initialDosage: '2 × 5 aterrizajes',
    commonErrors: 'Rodillas hacia dentro; aterrizar rígido y ruidoso.',
    variants: 'A dos piernas; a una pierna; con cambio de dirección.',
    level: MobilityLevel.intermediate,
    sourceReference: _fifa11,
  ),
];
