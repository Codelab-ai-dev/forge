import '../../../features/cardio/domain/cardio_distribution.dart';
import '../../../features/training_programs/domain/periodization.dart';
import '../../../features/training_programs/domain/program_blueprint.dart';
import '../../../shared/models/enums.dart';

const athleticPrepKey = 'athletic_prep_16w';

/// "Preparación Atlética — Fuerza y Fútbol", 16 weeks.
///
/// Values follow the source program. Where it is silent, FORGE fills the gap
/// conservatively and says so in `notes`:
/// - weeks without explicit reps inherit them from the previous week;
/// - accessory sets are capped at the week's minimum main sets;
/// - warm-up and cool-down walks are 5 min each from week 5;
/// - the assisted Nordic dose (1 set weeks 5–8, 2 sets from week 9) and the
///   share it takes from leg curls.
ProgramBlueprint buildAthleticPrepProgram() {
  const weeks = <WeekRule>[
    // Phase 1 — readaptation
    WeekRule(weekNumber: 1, phaseNumber: 1, mainSetsMin: 2, mainSetsMax: 2, mainRepsMin: 10, mainRepsMax: 12, rirMin: 4, rirMax: 5, accessorySetsCap: 2, cardioTargetMinutes: 35),
    WeekRule(weekNumber: 2, phaseNumber: 1, mainSetsMin: 2, mainSetsMax: 2, mainRepsMin: 8, mainRepsMax: 12, rirMin: 3, rirMax: 4, accessorySetsCap: 2, cardioTargetMinutes: 50),
    WeekRule(weekNumber: 3, phaseNumber: 1, mainSetsMin: 2, mainSetsMax: 3, mainRepsMin: 8, mainRepsMax: 10, rirMin: 3, rirMax: 3, accessorySetsCap: 2, cardioTargetMinutes: 65),
    WeekRule(weekNumber: 4, phaseNumber: 1, mainSetsMin: 2, mainSetsMax: 2, mainRepsMin: 8, mainRepsMax: 10, rirMin: 4, rirMax: 4, accessorySetsCap: 2, isDeload: true, cardioTargetMinutes: 55, notes: 'Menor volumen.'),
    // Phase 2 — hypertrophy and strength
    WeekRule(weekNumber: 5, phaseNumber: 2, mainSetsMin: 3, mainSetsMax: 3, mainRepsMin: 6, mainRepsMax: 10, rirMin: 3, rirMax: 3, accessorySetsCap: 3, cardioTargetMinutes: 75),
    WeekRule(weekNumber: 6, phaseNumber: 2, mainSetsMin: 3, mainSetsMax: 3, mainRepsMin: 6, mainRepsMax: 10, rirMin: 2, rirMax: 3, accessorySetsCap: 3, cardioTargetMinutes: 90),
    WeekRule(weekNumber: 7, phaseNumber: 2, mainSetsMin: 3, mainSetsMax: 4, mainRepsMin: 6, mainRepsMax: 10, rirMin: 2, rirMax: 2, accessorySetsCap: 3, cardioTargetMinutes: 105, notes: '4 series sólo si el volumen se tolera. Reps heredadas de la semana 6.'),
    WeekRule(weekNumber: 8, phaseNumber: 2, mainSetsMin: 2, mainSetsMax: 2, mainRepsMin: 6, mainRepsMax: 10, rirMin: 4, rirMax: 4, accessorySetsCap: 2, isDeload: true, cardioTargetMinutes: 85, notes: 'Descarga relativa. Reps heredadas de la semana 7.'),
    // Phase 3 — intensity and power
    WeekRule(weekNumber: 9, phaseNumber: 3, mainSetsMin: 3, mainSetsMax: 3, mainRepsMin: 4, mainRepsMax: 6, rirMin: 3, rirMax: 3, accessorySetsCap: 3),
    WeekRule(weekNumber: 10, phaseNumber: 3, mainSetsMin: 3, mainSetsMax: 4, mainRepsMin: 4, mainRepsMax: 6, rirMin: 2, rirMax: 3, accessorySetsCap: 3, notes: 'Reps heredadas de la semana 9.'),
    WeekRule(weekNumber: 11, phaseNumber: 3, mainSetsMin: 3, mainSetsMax: 4, mainRepsMin: 4, mainRepsMax: 6, rirMin: 2, rirMax: 2, accessorySetsCap: 3, notes: 'Reps heredadas de la semana 10.'),
    WeekRule(weekNumber: 12, phaseNumber: 3, mainSetsMin: 2, mainSetsMax: 2, mainRepsMin: 4, mainRepsMax: 6, rirMin: 4, rirMax: 4, accessorySetsCap: 2, isDeload: true, notes: 'Descarga. Reps heredadas de la semana 11.'),
    // Phase 4 — maintenance and specificity
    WeekRule(weekNumber: 13, phaseNumber: 4, mainSetsMin: 2, mainSetsMax: 3, mainRepsMin: 4, mainRepsMax: 6, rirMin: 2, rirMax: 3, accessorySetsCap: 2),
    WeekRule(weekNumber: 14, phaseNumber: 4, mainSetsMin: 2, mainSetsMax: 3, mainRepsMin: 4, mainRepsMax: 6, rirMin: 2, rirMax: 3, accessorySetsCap: 2),
    WeekRule(weekNumber: 15, phaseNumber: 4, mainSetsMin: 2, mainSetsMax: 3, mainRepsMin: 4, mainRepsMax: 6, rirMin: 2, rirMax: 3, accessorySetsCap: 2),
    WeekRule(weekNumber: 16, phaseNumber: 4, mainSetsMin: 2, mainSetsMax: 2, mainRepsMin: 4, mainRepsMax: 6, rirMin: 3, rirMax: 4, accessorySetsCap: 2, isDeload: true, notes: 'Reducción de fatiga. Reps heredadas de la semana 15.'),
  ];

  final saturday = _saturdayCardio();
  final split = _weekdayCardio(weeks, saturday);

  return ProgramBlueprint(
    key: athleticPrepKey,
    name: 'Preparación Atlética — Fuerza y Fútbol',
    description: 'Programa de 16 semanas para volver al entrenamiento: '
        'fuerza, hipertrofia, base cardiovascular y preparación progresiva '
        'para el fútbol. Las prescripciones son orientativas y se ajustan a '
        'la recuperación real.',
    goals: const ['Fuerza', 'Hipertrofia', 'Rendimiento', 'Preparación para fútbol'],
    durationWeeks: 16,
    phases: const [
      PhaseBlueprint(number: 1, name: 'Readaptación', startWeek: 1, endWeek: 4, goals: ['Readaptación', 'Técnica de ejercicios', 'Base cardiovascular', 'Tolerancia al entrenamiento']),
      PhaseBlueprint(number: 2, name: 'Hipertrofia y fuerza', startWeek: 5, endWeek: 8, goals: ['Desarrollo de hipertrofia', 'Aumento de fuerza', 'Mejora cardiovascular']),
      PhaseBlueprint(number: 3, name: 'Intensidad y potencia', startWeek: 9, endWeek: 12, goals: ['Fuerza de mayor intensidad', 'Potencia', 'Saltos de baja intensidad', 'Carrera progresiva']),
      PhaseBlueprint(number: 4, name: 'Especificidad fútbol', startWeek: 13, endWeek: 16, goals: ['Mantener fuerza y masa muscular', 'Aceleración y desaceleración', 'Capacidad de repetir esfuerzos', 'Recuperación adecuada']),
    ],
    weeks: weeks,
    templates: [
      const TemplateBlueprint(
        key: 'lower_a',
        name: 'Lower Body A',
        focus: 'Fuerza',
        type: SessionType.strength,
        weekday: DateTime.monday,
        isLegDemanding: true,
        exercises: [
          TemplateExerciseBlueprint.exercise('back_squat', PrescriptionTemplate(role: PrescriptionRole.primary, baseSets: 3, baseRepsMin: 6, baseRepsMax: 8, restSeconds: 150)),
          TemplateExerciseBlueprint.exercise('romanian_deadlift', PrescriptionTemplate(role: PrescriptionRole.secondary, baseSets: 3, baseRepsMin: 8, baseRepsMax: 8, restSeconds: 120)),
          TemplateExerciseBlueprint.exercise('bulgarian_split_squat', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 2, baseRepsMin: 8, baseRepsMax: 8, restSeconds: 90, perSide: true)),
          TemplateExerciseBlueprint.exercise('leg_curl', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 2, baseRepsMin: 10, baseRepsMax: 12, restSeconds: 75)),
          TemplateExerciseBlueprint.exercise('standing_calf_raise', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 3, baseRepsMin: 12, baseRepsMax: 15, restSeconds: 60)),
          TemplateExerciseBlueprint.exercise('pallof_press', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 2, baseRepsMin: 12, baseRepsMax: 12, restSeconds: 60, perSide: true)),
        ],
      ),
      TemplateBlueprint(
        key: 'upper_a',
        name: 'Upper Body A',
        focus: 'Fuerza + cardio suave',
        type: SessionType.strength,
        weekday: DateTime.tuesday,
        exercises: const [
          TemplateExerciseBlueprint.exercise('bench_press', PrescriptionTemplate(role: PrescriptionRole.primary, baseSets: 3, baseRepsMin: 6, baseRepsMax: 8, restSeconds: 150)),
          TemplateExerciseBlueprint.exercise('chest_supported_row', PrescriptionTemplate(role: PrescriptionRole.secondary, baseSets: 3, baseRepsMin: 8, baseRepsMax: 10, restSeconds: 120)),
          TemplateExerciseBlueprint.exercise('db_shoulder_press', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 2, baseRepsMin: 8, baseRepsMax: 10, restSeconds: 90)),
          TemplateExerciseBlueprint.exercise('lat_pulldown', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 3, baseRepsMin: 10, baseRepsMax: 10, restSeconds: 90)),
          TemplateExerciseBlueprint.exercise('face_pull', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 2, baseRepsMin: 15, baseRepsMax: 15, restSeconds: 60)),
          TemplateExerciseBlueprint.exercise('biceps_curl', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 2, baseRepsMin: 12, baseRepsMax: 12)),
          TemplateExerciseBlueprint.exercise('triceps_extension', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 2, baseRepsMin: 12, baseRepsMax: 12)),
        ],
        cardio: split.tuesday,
      ),
      const TemplateBlueprint(
        key: 'mobility',
        name: 'Movilidad y recuperación',
        type: SessionType.mobility,
        weekday: DateTime.wednesday,
        exercises: [
          TemplateExerciseBlueprint.mobility('ankle_wall', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 2, baseRepsMin: 10, baseRepsMax: 10, perSide: true)),
          TemplateExerciseBlueprint.mobility('hip_90_90', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 2, baseRepsMin: 8, baseRepsMax: 8, perSide: true)),
          TemplateExerciseBlueprint.mobility('hip_flexor_stretch', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 2, durationSeconds: 30, perSide: true)),
          TemplateExerciseBlueprint.mobility('thoracic_rotation', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 2, baseRepsMin: 8, baseRepsMax: 8, perSide: true)),
          TemplateExerciseBlueprint.mobility('assisted_deep_squat', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 2, durationSeconds: 30)),
          TemplateExerciseBlueprint.mobility('single_leg_balance', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 2, durationSeconds: 30, perSide: true)),
        ],
      ),
      const TemplateBlueprint(
        key: 'lower_b',
        name: 'Lower Body B',
        focus: 'Cadena posterior',
        type: SessionType.strength,
        weekday: DateTime.thursday,
        isLegDemanding: true,
        exercises: [
          TemplateExerciseBlueprint.exercise('trap_bar_deadlift', PrescriptionTemplate(role: PrescriptionRole.primary, baseSets: 3, baseRepsMin: 5, baseRepsMax: 6, restSeconds: 150)),
          TemplateExerciseBlueprint.exercise('leg_press', PrescriptionTemplate(role: PrescriptionRole.secondary, baseSets: 3, baseRepsMin: 10, baseRepsMax: 10, restSeconds: 120)),
          TemplateExerciseBlueprint.exercise('step_up', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 2, baseRepsMin: 8, baseRepsMax: 8, restSeconds: 90, perSide: true)),
          TemplateExerciseBlueprint.exercise('leg_curl', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 2, baseRepsMin: 10, baseRepsMax: 10, restSeconds: 75, toWeek: 4)),
          TemplateExerciseBlueprint.exercise('leg_curl', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 1, baseRepsMin: 10, baseRepsMax: 10, restSeconds: 75, fromWeek: 5), notes: 'Parte del volumen de curl femoral pasa al Nordic asistido.'),
          TemplateExerciseBlueprint.exercise('nordic_assisted', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 1, baseRepsMin: 3, baseRepsMax: 5, restSeconds: 90, fromWeek: 5, toWeek: 8), notes: 'Dosis inicial propuesta por FORGE (no fijada en el programa original); ajústala.'),
          TemplateExerciseBlueprint.exercise('nordic_assisted', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 2, baseRepsMin: 3, baseRepsMax: 5, restSeconds: 90, fromWeek: 9), notes: 'Progresión propuesta por FORGE; sujeta a tolerancia.'),
          TemplateExerciseBlueprint.exercise('seated_soleus_raise', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 3, baseRepsMin: 12, baseRepsMax: 15, restSeconds: 60)),
          TemplateExerciseBlueprint.exercise('copenhagen_short', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 2, baseRepsMin: 6, baseRepsMax: 6, perSide: true)),
        ],
      ),
      TemplateBlueprint(
        key: 'upper_b',
        name: 'Upper Body B',
        focus: 'Hipertrofia + cardio',
        type: SessionType.strength,
        weekday: DateTime.friday,
        exercises: const [
          TemplateExerciseBlueprint.exercise('incline_db_press', PrescriptionTemplate(role: PrescriptionRole.secondary, baseSets: 3, baseRepsMin: 8, baseRepsMax: 10, restSeconds: 120)),
          TemplateExerciseBlueprint.exercise('assisted_pull_up', PrescriptionTemplate(role: PrescriptionRole.secondary, baseSets: 3, baseRepsMin: 8, baseRepsMax: 10, restSeconds: 120)),
          TemplateExerciseBlueprint.exercise('seated_cable_row', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 3, baseRepsMin: 10, baseRepsMax: 12, restSeconds: 90)),
          TemplateExerciseBlueprint.exercise('lateral_raise', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 2, baseRepsMin: 12, baseRepsMax: 15, restSeconds: 60)),
          TemplateExerciseBlueprint.exercise('push_up', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 2, baseRepsMin: 10, baseRepsMax: 12, restSeconds: 60), notes: 'Alternativa: press en máquina.'),
          TemplateExerciseBlueprint.exercise('farmers_carry', PrescriptionTemplate(role: PrescriptionRole.accessory, baseSets: 3, distanceMeters: 30, restSeconds: 60)),
        ],
        cardio: split.friday,
      ),
      TemplateBlueprint(
        key: 'conditioning',
        name: 'Acondicionamiento / fútbol',
        type: SessionType.conditioning,
        weekday: DateTime.saturday,
        cardio: saturday,
        notes: 'Las progresiones dependen de la tolerancia. El trabajo de '
            'velocidad casi máxima no se habilita antes de completar el '
            'bloque de adaptación.',
      ),
    ],
  );
}

List<CardioBlueprint> _saturdayCardio() {
  const walk = CardioModality.walk;
  const run = CardioModality.run;
  return const [
    CardioBlueprint(fromWeek: 1, toWeek: 1, modality: walk, targetMinutes: 20, description: 'Caminata 20 min'),
    CardioBlueprint(fromWeek: 2, toWeek: 2, modality: walk, targetMinutes: 25, description: 'Caminata 25 min'),
    CardioBlueprint(fromWeek: 3, toWeek: 3, modality: walk, targetMinutes: 30, description: 'Caminata rápida 30 min'),
    CardioBlueprint(fromWeek: 4, toWeek: 4, modality: walk, targetMinutes: 20, description: 'Caminata suave 20–25 min'),
    CardioBlueprint(fromWeek: 5, toWeek: 5, modality: run, warmupMinutes: 5, cooldownMinutes: 5, repeats: 6, workSeconds: 60, recoverySeconds: 120, targetMinutes: 28, description: '6 × (1 min trote + 2 min caminata)'),
    CardioBlueprint(fromWeek: 6, toWeek: 6, modality: run, warmupMinutes: 5, cooldownMinutes: 5, repeats: 8, workSeconds: 60, recoverySeconds: 120, targetMinutes: 34, description: '8 × (1 min trote + 2 min caminata)'),
    CardioBlueprint(fromWeek: 7, toWeek: 7, modality: run, warmupMinutes: 5, cooldownMinutes: 5, repeats: 6, workSeconds: 120, recoverySeconds: 120, targetMinutes: 34, description: '6 × (2 min trote + 2 min caminata)'),
    CardioBlueprint(fromWeek: 8, toWeek: 8, modality: run, warmupMinutes: 5, cooldownMinutes: 5, repeats: 4, workSeconds: 120, recoverySeconds: 120, targetMinutes: 26, description: '4 × (2 min trote + 2 min caminata)'),
    CardioBlueprint(fromWeek: 9, toWeek: 12, modality: run, description: 'Aceleraciones 10–20 m, desaceleración, cambios de dirección, saltos de baja amplitud y técnica de carrera. Carrera progresiva según tolerancia.'),
    CardioBlueprint(fromWeek: 13, toWeek: 16, modality: run, description: 'Sprints cortos, carrera intermitente, cambios de dirección y trabajo con balón o juegos reducidos según tolerancia.'),
  ];
}

class _WeekdayCardio {
  _WeekdayCardio(this.tuesday, this.friday);
  final List<CardioBlueprint> tuesday;
  final List<CardioBlueprint> friday;
}

/// Tuesday/Friday low-intensity cardio = weekly target − Saturday minutes.
_WeekdayCardio _weekdayCardio(
    List<WeekRule> weeks, List<CardioBlueprint> saturday) {
  const distribution = CardioDistribution();
  final tuesday = <CardioBlueprint>[];
  final friday = <CardioBlueprint>[];
  for (final week in weeks) {
    final target = week.cardioTargetMinutes;
    final n = week.weekNumber;
    if (target == null) {
      const text = 'Cardio de baja intensidad según tolerancia';
      tuesday.add(CardioBlueprint(fromWeek: n, toWeek: n, modality: CardioModality.other, description: text));
      friday.add(CardioBlueprint(fromWeek: n, toWeek: n, modality: CardioModality.other, description: text));
      continue;
    }
    final sat = saturday.firstWhere((c) => c.fromWeek <= n && n <= c.toWeek);
    final parts = distribution.splitRemainder(
      weeklyTargetMinutes: target,
      fixedSessionMinutes: sat.targetMinutes ?? 0,
      flexibleSessions: 2,
    );
    tuesday.add(CardioBlueprint(fromWeek: n, toWeek: n, modality: CardioModality.other, targetMinutes: parts[0], description: 'Cardio de baja intensidad ${parts[0]} min'));
    friday.add(CardioBlueprint(fromWeek: n, toWeek: n, modality: CardioModality.other, targetMinutes: parts[1], description: 'Cardio de baja intensidad ${parts[1]} min'));
  }
  return _WeekdayCardio(tuesday, friday);
}
