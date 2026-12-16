// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'FORGE';

  @override
  String get appTagline => 'Fuerza, rendimiento y recuperación';

  @override
  String get actionBack => 'Atrás';

  @override
  String get actionContinue => 'Continuar';

  @override
  String get actionEdit => 'Editar';

  @override
  String get actionSave => 'Guardar';

  @override
  String get navHome => 'Inicio';

  @override
  String get navTrain => 'Entrenar';

  @override
  String get navProgress => 'Progreso';

  @override
  String get navRecovery => 'Recuperación';

  @override
  String get navProfile => 'Perfil';

  @override
  String get errorTitle => 'Algo salió mal';

  @override
  String saveFailed(String error) {
    return 'No se pudo guardar: $error';
  }

  @override
  String get notFound => 'No encontrado';

  @override
  String get noDataYet => 'Aún no hay datos';

  @override
  String get search => 'Buscar';

  @override
  String get disclaimer =>
      'FORGE ofrece orientación práctica de entrenamiento. No es un dispositivo médico ni sustituye la valoración de un profesional de la salud.';

  @override
  String get onboardingStart => 'Empezar';

  @override
  String get onboardingWelcomeBody =>
      'Todo se guarda en este teléfono. Sin cuentas, sin servidor y sin conexión a internet.';

  @override
  String get onboardingProfileTitle => 'Tu perfil';

  @override
  String get onboardingProfileBody =>
      'Valores iniciales sugeridos. Puedes cambiarlos ahora o más tarde.';

  @override
  String get onboardingProgramTitle => 'Programa inicial';

  @override
  String get onboardingProgramBody =>
      'El calendario empieza en la fecha que elijas, no al instalar la app.';

  @override
  String get onboardingNoProgram => 'Empezar sin programa';

  @override
  String get onboardingNoProgramHint => 'Podrás activar uno más tarde.';

  @override
  String get onboardingStartDate => 'Fecha de inicio';

  @override
  String get onboardingFirstSession => 'Primera sesión';

  @override
  String get onboardingEndsOn => 'Termina';

  @override
  String get onboardingFinish => 'Crear perfil';

  @override
  String get defaultExperienceNotes =>
      'Entrenamiento deportivo previo; regresando tras una pausa.';

  @override
  String programSummary(int weeks, int phases, int sessions) {
    return '$weeks semanas · $phases fases · $sessions sesiones por semana';
  }

  @override
  String get fieldName => 'Nombre';

  @override
  String get fieldBirthYear => 'Año de nacimiento';

  @override
  String get fieldHeightCm => 'Estatura (cm)';

  @override
  String get fieldWeightKg => 'Peso actual (kg)';

  @override
  String get fieldWeightHelper => 'Se guarda como primera medición corporal.';

  @override
  String get fieldExperience => 'Experiencia';

  @override
  String get fieldExperienceNotes => 'Notas sobre tu experiencia';

  @override
  String get fieldGymDays => 'Días de gimnasio por semana';

  @override
  String get fieldCardioBaseline => 'Condición cardiovascular';

  @override
  String get fieldCurrentSport => 'Actividad deportiva actual';

  @override
  String get fieldInjuries => 'Lesiones o molestias';

  @override
  String get fieldNoneHint => 'Ninguna';

  @override
  String get fieldGoals => 'Objetivos';

  @override
  String get validationRequired => 'Obligatorio';

  @override
  String validationRange(int min, int max) {
    return 'Entre $min y $max';
  }

  @override
  String daysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días por semana',
      one: '1 día por semana',
    );
    return '$_temp0';
  }

  @override
  String get goalStrength => 'Fuerza';

  @override
  String get goalHypertrophy => 'Hipertrofia';

  @override
  String get goalPerformance => 'Rendimiento';

  @override
  String get goalSoccer => 'Preparación para fútbol';

  @override
  String get experienceBeginner => 'Principiante';

  @override
  String get experienceReturning => 'Regresando tras una pausa';

  @override
  String get experienceIntermediate => 'Intermedio';

  @override
  String get experienceAdvanced => 'Avanzado';

  @override
  String get cardioLow => 'Baja';

  @override
  String get cardioModerate => 'Moderada';

  @override
  String get cardioHigh => 'Alta';

  @override
  String greeting(String name) {
    return 'Hola, $name';
  }

  @override
  String get dashboardProgram => 'Programa';

  @override
  String get dashboardNoProgram => 'Sin programa activo';

  @override
  String dashboardWeekOf(int week, int total) {
    return 'Semana $week de $total';
  }

  @override
  String dashboardStartsIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Empieza en $days días',
      one: 'Empieza mañana',
      zero: 'Empieza hoy',
    );
    return '$_temp0';
  }

  @override
  String get dashboardProgramFinished => 'Programa completado';

  @override
  String dashboardElapsed(int percent) {
    return '$percent % del programa transcurrido';
  }

  @override
  String get dashboardSessionsDone => 'sesiones completadas';

  @override
  String dashboardWeeksLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'semanas restantes',
      one: 'semana restante',
    );
    return '$_temp0';
  }

  @override
  String dashboardNextSession(String name, String date) {
    return 'Próxima: $name · $date';
  }

  @override
  String get dashboardToday => 'Hoy';

  @override
  String get dashboardRestDay => 'Hoy no hay sesión programada';

  @override
  String dashboardExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ejercicios',
      one: 'ejercicio',
    );
    return '$_temp0';
  }

  @override
  String get dashboardThisWeek => 'Esta semana';

  @override
  String get adherence => 'adherencia';

  @override
  String get bodyWeight => 'Peso corporal';

  @override
  String get targetRir => 'RIR objetivo';

  @override
  String get unitMinutes => 'min';

  @override
  String phaseLabel(int number, String name) {
    return 'Fase $number · $name';
  }

  @override
  String get sessionTypeStrength => 'Fuerza';

  @override
  String get sessionTypeMobility => 'Movilidad';

  @override
  String get sessionTypeConditioning => 'Acondicionamiento';

  @override
  String get sessionTypeSoccer => 'Fútbol';

  @override
  String get sessionTypeRest => 'Descanso';

  @override
  String get statusScheduled => 'Pendiente';

  @override
  String get statusInProgress => 'En curso';

  @override
  String get statusCompleted => 'Completada';

  @override
  String get statusPartial => 'Parcial';

  @override
  String get statusSkipped => 'Omitida';

  @override
  String get programStatusDraft => 'Borrador';

  @override
  String get programStatusActive => 'Activo';

  @override
  String get programStatusPaused => 'En pausa';

  @override
  String get programStatusCompleted => 'Completado';

  @override
  String get programStatusArchived => 'Archivado';

  @override
  String get rolePrimary => 'BÁSICO';

  @override
  String get roleSecondary => 'SECUNDARIO';

  @override
  String get roleAccessory => 'ACCESORIO';

  @override
  String get trainNoProgramHint => 'Activa un programa para ver tu calendario.';

  @override
  String get previousWeek => 'Semana anterior';

  @override
  String get nextWeek => 'Semana siguiente';

  @override
  String get sessionPlanTitle => 'Sesión';

  @override
  String get sessionPlanMissing => 'Plantilla no disponible';

  @override
  String get sessionPlanMissingHint =>
      'La plantilla de esta sesión se eliminó. El historial registrado se conserva.';

  @override
  String weekNumber(int week) {
    return 'Semana $week';
  }

  @override
  String get deloadWeek => 'Semana de descarga';

  @override
  String get cardio => 'Cardio';

  @override
  String get cardioTolerance => 'Volúmenes orientativos, sujetos a tolerancia.';

  @override
  String get prescriptionDisclaimer =>
      'Las prescripciones son reglas prácticas orientativas, no un algoritmo validado clínicamente. Reduce series, carga o volumen según tu recuperación real.';

  @override
  String get perSide => 'por lado';

  @override
  String get rir => 'RIR';

  @override
  String restSeconds(String time) {
    return 'descanso $time';
  }

  @override
  String optionalExtraSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count series opcionales si toleras el volumen',
      one: '+1 serie opcional si toleras el volumen',
    );
    return '$_temp0';
  }

  @override
  String get noteWeekRuleApplied =>
      'Series, repeticiones y RIR según la semana del programa';

  @override
  String get noteSetsCapped => 'Series reducidas al tope de esta semana';

  @override
  String get noteTemplateReps =>
      'Repeticiones de la plantilla; series y RIR según la semana';

  @override
  String get programsTitle => 'Programas';

  @override
  String get programTitle => 'Programa';

  @override
  String get programsEmpty => 'Sin programas';

  @override
  String get programsEmptyHint =>
      'La creación y edición de programas llega en la siguiente fase de desarrollo.';

  @override
  String weeksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas',
      one: '1 semana',
    );
    return '$_temp0';
  }

  @override
  String weeksRange(int from, int to) {
    return 'Semanas $from–$to';
  }

  @override
  String startsOn(String date) {
    return 'Inicio: $date';
  }

  @override
  String get libraryTitle => 'Biblioteca de ejercicios';

  @override
  String get libraryStrength => 'Fuerza';

  @override
  String get libraryMobility => 'Movilidad';

  @override
  String get libraryDetails => 'Detalles';

  @override
  String get primaryMuscles => 'Músculos principales';

  @override
  String get secondaryMuscles => 'Músculos secundarios';

  @override
  String get loadRecording => 'Registro de carga';

  @override
  String get unilateral => 'Unilateral';

  @override
  String get unilateralHint => 'Carga y repeticiones se registran por lado.';

  @override
  String get oneRepMaxEstimate => '1RM estimada';

  @override
  String get oneRepMaxAllowed =>
      'Se calcula (Epley) en series apropiadas; es una estimación.';

  @override
  String get oneRepMaxNotAllowed => 'No se calcula: la carga no es comparable.';

  @override
  String get instructions => 'Instrucciones';

  @override
  String get initialDosage => 'Dosificación inicial';

  @override
  String get commonErrors => 'Errores frecuentes';

  @override
  String get variants => 'Variantes';

  @override
  String get reference => 'Referencia';

  @override
  String get zone => 'Zona';

  @override
  String get level => 'Nivel';

  @override
  String get levelBasic => 'Básico';

  @override
  String get levelIntermediate => 'Intermedio';

  @override
  String get levelAdvanced => 'Avanzado';

  @override
  String get loadBarbellTotal => 'Carga total (barra incluida)';

  @override
  String get loadDumbbellEach => 'Por mancuerna';

  @override
  String get loadMachine => 'Máquina / polea';

  @override
  String get loadBodyweight => 'Peso corporal';

  @override
  String get loadBodyweightAssisted => 'Asistencia (menos es más difícil)';

  @override
  String get loadBodyweightPlusLoad => 'Peso corporal + lastre';

  @override
  String get loadBand => 'Banda / sin escala comparable';

  @override
  String get regionUpper => 'Tren superior';

  @override
  String get regionLower => 'Tren inferior';

  @override
  String get regionCore => 'Core';

  @override
  String get regionFullBody => 'Cuerpo completo';

  @override
  String get muscleQuads => 'cuádriceps';

  @override
  String get muscleGlutes => 'glúteos';

  @override
  String get muscleHamstrings => 'isquiotibiales';

  @override
  String get muscleAdductors => 'aductores';

  @override
  String get muscleCalves => 'pantorrillas';

  @override
  String get muscleLowerBack => 'zona lumbar';

  @override
  String get muscleChest => 'pectoral';

  @override
  String get muscleLats => 'dorsal ancho';

  @override
  String get muscleUpperBack => 'espalda alta';

  @override
  String get muscleShoulders => 'hombros';

  @override
  String get muscleRearDelts => 'deltoides posterior';

  @override
  String get muscleBiceps => 'bíceps';

  @override
  String get muscleTriceps => 'tríceps';

  @override
  String get muscleCore => 'core';

  @override
  String get muscleForearms => 'antebrazos';

  @override
  String get muscleTraps => 'trapecio';

  @override
  String get profileAthlete => 'Atleta';

  @override
  String get profileAge => 'años';

  @override
  String get profileEdit => 'Editar perfil';

  @override
  String get progressEmpty =>
      'Las gráficas mostrarán sólo registros reales en cuanto registres entrenamientos. El registro de sesiones llega en la siguiente fase de desarrollo.';

  @override
  String get recoveryEmpty =>
      'El check-in diario de sueño, energía y fatiga llega en una próxima fase de desarrollo.';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionPause => 'Pausar';

  @override
  String get actionResume => 'Reanudar';

  @override
  String get liveStart => 'Empezar entrenamiento';

  @override
  String get liveResume => 'Continuar entrenamiento';

  @override
  String get liveFinish => 'Terminar';

  @override
  String get liveFinishTitle => '¿Terminar la sesión?';

  @override
  String liveFinishBody(int done, int target) {
    return '$done de $target series registradas. Las pendientes se marcarán como omitidas.';
  }

  @override
  String get liveDiscard => 'Descartar sesión';

  @override
  String get liveDiscardBody =>
      'La sesión queda cancelada y el día vuelve a estar pendiente. Las series registradas se conservan en el historial.';

  @override
  String get liveEmpty =>
      'Esta sesión no tiene ejercicios de fuerza para registrar.';

  @override
  String get liveCompleted => 'Sesión completada';

  @override
  String get livePartial => 'Sesión guardada como parcial';

  @override
  String setsProgress(int done, int total) {
    return '$done/$total series';
  }

  @override
  String logSet(int n) {
    return 'Registrar serie $n';
  }

  @override
  String get logExtraSet => 'Registrar serie extra';

  @override
  String fieldWeight(String unit) {
    return 'Peso ($unit)';
  }

  @override
  String get fieldReps => 'Repeticiones';

  @override
  String get fieldSeconds => 'Segundos';

  @override
  String get fieldMeters => 'Metros';

  @override
  String lastTime(String weight) {
    return 'Última vez: $weight';
  }

  @override
  String undoSet(int n) {
    return 'Deshacer serie $n';
  }

  @override
  String get restTitle => 'Descanso';

  @override
  String get restOver => '¡Descanso terminado!';

  @override
  String get restSkip => 'Saltar';

  @override
  String restStart(String time) {
    return 'Descanso $time';
  }

  @override
  String restAlertBody(String name) {
    return 'Vuelve a $name';
  }

  @override
  String get timerPaused => 'En pausa';

  @override
  String get cardioStart => 'Iniciar cronómetro';

  @override
  String get cardioResume => 'Continuar cardio';

  @override
  String get cardioActivity => 'Actividad';

  @override
  String get modalityWalk => 'Caminata';

  @override
  String get modalityRun => 'Carrera';

  @override
  String get modalityBike => 'Bicicleta';

  @override
  String get modalityElliptical => 'Elíptica';

  @override
  String get modalityRower => 'Remo';

  @override
  String get modalityOther => 'Otro';

  @override
  String get cardioGoal => 'Objetivo';

  @override
  String get cardioGoalFree => 'Libre';

  @override
  String cardioRemaining(String time) {
    return 'Faltan $time';
  }

  @override
  String get cardioGoalReached => 'Objetivo cumplido';

  @override
  String cardioGoalAlert(int minutes) {
    return 'Objetivo de $minutes min cumplido';
  }

  @override
  String get cardioFinish => 'Terminar y guardar';

  @override
  String get cardioDistance => 'Distancia en km (opcional)';

  @override
  String get cardioRpe => 'Esfuerzo percibido (1–10)';

  @override
  String get cardioTooShort => 'Aún no hay tiempo registrado.';

  @override
  String cardioSaved(String time) {
    return 'Cardio guardado: $time';
  }

  @override
  String cardioLogged(String time, String activity) {
    return 'Registrado: $time · $activity';
  }

  @override
  String get intervalWarmup => 'Calentamiento';

  @override
  String get intervalWork => 'Trabajo';

  @override
  String get intervalRecovery => 'Recuperación';

  @override
  String get intervalCooldown => 'Vuelta a la calma';

  @override
  String intervalRound(int n, int total) {
    return 'Ronda $n de $total';
  }

  @override
  String intervalNext(String step) {
    return 'Después: $step';
  }

  @override
  String get intervalsDone =>
      'Intervalos completados. Puedes seguir o guardar.';

  @override
  String get fieldWeightUnit => 'Unidad de peso del gimnasio';

  @override
  String get converterTitle => 'Conversor kg ↔ lb';

  @override
  String get converterInput => 'Peso';

  @override
  String converterLoadable(String value) {
    return 'Redondeado a discos: $value';
  }
}
