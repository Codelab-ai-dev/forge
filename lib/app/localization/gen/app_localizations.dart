import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'FORGE'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In es, this message translates to:
  /// **'Fuerza, rendimiento y recuperación'**
  String get appTagline;

  /// No description provided for @actionBack.
  ///
  /// In es, this message translates to:
  /// **'Atrás'**
  String get actionBack;

  /// No description provided for @actionContinue.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get actionContinue;

  /// No description provided for @actionEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get actionEdit;

  /// No description provided for @actionSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get actionSave;

  /// No description provided for @navHome.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navHome;

  /// No description provided for @navTrain.
  ///
  /// In es, this message translates to:
  /// **'Entrenar'**
  String get navTrain;

  /// No description provided for @navProgress.
  ///
  /// In es, this message translates to:
  /// **'Progreso'**
  String get navProgress;

  /// No description provided for @navRecovery.
  ///
  /// In es, this message translates to:
  /// **'Recuperación'**
  String get navRecovery;

  /// No description provided for @navProfile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get navProfile;

  /// No description provided for @errorTitle.
  ///
  /// In es, this message translates to:
  /// **'Algo salió mal'**
  String get errorTitle;

  /// No description provided for @saveFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar: {error}'**
  String saveFailed(String error);

  /// No description provided for @notFound.
  ///
  /// In es, this message translates to:
  /// **'No encontrado'**
  String get notFound;

  /// No description provided for @noDataYet.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay datos'**
  String get noDataYet;

  /// No description provided for @search.
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get search;

  /// No description provided for @disclaimer.
  ///
  /// In es, this message translates to:
  /// **'FORGE ofrece orientación práctica de entrenamiento. No es un dispositivo médico ni sustituye la valoración de un profesional de la salud.'**
  String get disclaimer;

  /// No description provided for @onboardingStart.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get onboardingStart;

  /// No description provided for @onboardingWelcomeBody.
  ///
  /// In es, this message translates to:
  /// **'Todo se guarda en este teléfono. Sin cuentas, sin servidor y sin conexión a internet.'**
  String get onboardingWelcomeBody;

  /// No description provided for @onboardingProfileTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu perfil'**
  String get onboardingProfileTitle;

  /// No description provided for @onboardingProfileBody.
  ///
  /// In es, this message translates to:
  /// **'Valores iniciales sugeridos. Puedes cambiarlos ahora o más tarde.'**
  String get onboardingProfileBody;

  /// No description provided for @onboardingProgramTitle.
  ///
  /// In es, this message translates to:
  /// **'Programa inicial'**
  String get onboardingProgramTitle;

  /// No description provided for @onboardingProgramBody.
  ///
  /// In es, this message translates to:
  /// **'El calendario empieza en la fecha que elijas, no al instalar la app.'**
  String get onboardingProgramBody;

  /// No description provided for @onboardingNoProgram.
  ///
  /// In es, this message translates to:
  /// **'Empezar sin programa'**
  String get onboardingNoProgram;

  /// No description provided for @onboardingNoProgramHint.
  ///
  /// In es, this message translates to:
  /// **'Podrás activar uno más tarde.'**
  String get onboardingNoProgramHint;

  /// No description provided for @onboardingStartDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha de inicio'**
  String get onboardingStartDate;

  /// No description provided for @onboardingFirstSession.
  ///
  /// In es, this message translates to:
  /// **'Primera sesión'**
  String get onboardingFirstSession;

  /// No description provided for @onboardingEndsOn.
  ///
  /// In es, this message translates to:
  /// **'Termina'**
  String get onboardingEndsOn;

  /// No description provided for @onboardingFinish.
  ///
  /// In es, this message translates to:
  /// **'Crear perfil'**
  String get onboardingFinish;

  /// No description provided for @defaultExperienceNotes.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento deportivo previo; regresando tras una pausa.'**
  String get defaultExperienceNotes;

  /// No description provided for @programSummary.
  ///
  /// In es, this message translates to:
  /// **'{weeks} semanas · {phases} fases · {sessions} sesiones por semana'**
  String programSummary(int weeks, int phases, int sessions);

  /// No description provided for @fieldName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get fieldName;

  /// No description provided for @fieldBirthYear.
  ///
  /// In es, this message translates to:
  /// **'Año de nacimiento'**
  String get fieldBirthYear;

  /// No description provided for @fieldHeightCm.
  ///
  /// In es, this message translates to:
  /// **'Estatura (cm)'**
  String get fieldHeightCm;

  /// No description provided for @fieldWeightKg.
  ///
  /// In es, this message translates to:
  /// **'Peso actual (kg)'**
  String get fieldWeightKg;

  /// No description provided for @fieldWeightHelper.
  ///
  /// In es, this message translates to:
  /// **'Se guarda como primera medición corporal.'**
  String get fieldWeightHelper;

  /// No description provided for @fieldExperience.
  ///
  /// In es, this message translates to:
  /// **'Experiencia'**
  String get fieldExperience;

  /// No description provided for @fieldExperienceNotes.
  ///
  /// In es, this message translates to:
  /// **'Notas sobre tu experiencia'**
  String get fieldExperienceNotes;

  /// No description provided for @fieldGymDays.
  ///
  /// In es, this message translates to:
  /// **'Días de gimnasio por semana'**
  String get fieldGymDays;

  /// No description provided for @fieldCardioBaseline.
  ///
  /// In es, this message translates to:
  /// **'Condición cardiovascular'**
  String get fieldCardioBaseline;

  /// No description provided for @fieldCurrentSport.
  ///
  /// In es, this message translates to:
  /// **'Actividad deportiva actual'**
  String get fieldCurrentSport;

  /// No description provided for @fieldInjuries.
  ///
  /// In es, this message translates to:
  /// **'Lesiones o molestias'**
  String get fieldInjuries;

  /// No description provided for @fieldNoneHint.
  ///
  /// In es, this message translates to:
  /// **'Ninguna'**
  String get fieldNoneHint;

  /// No description provided for @fieldGoals.
  ///
  /// In es, this message translates to:
  /// **'Objetivos'**
  String get fieldGoals;

  /// No description provided for @validationRequired.
  ///
  /// In es, this message translates to:
  /// **'Obligatorio'**
  String get validationRequired;

  /// No description provided for @validationRange.
  ///
  /// In es, this message translates to:
  /// **'Entre {min} y {max}'**
  String validationRange(int min, int max);

  /// No description provided for @daysPerWeek.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 día por semana} other{{count} días por semana}}'**
  String daysPerWeek(int count);

  /// No description provided for @goalStrength.
  ///
  /// In es, this message translates to:
  /// **'Fuerza'**
  String get goalStrength;

  /// No description provided for @goalHypertrophy.
  ///
  /// In es, this message translates to:
  /// **'Hipertrofia'**
  String get goalHypertrophy;

  /// No description provided for @goalPerformance.
  ///
  /// In es, this message translates to:
  /// **'Rendimiento'**
  String get goalPerformance;

  /// No description provided for @goalSoccer.
  ///
  /// In es, this message translates to:
  /// **'Preparación para fútbol'**
  String get goalSoccer;

  /// No description provided for @experienceBeginner.
  ///
  /// In es, this message translates to:
  /// **'Principiante'**
  String get experienceBeginner;

  /// No description provided for @experienceReturning.
  ///
  /// In es, this message translates to:
  /// **'Regresando tras una pausa'**
  String get experienceReturning;

  /// No description provided for @experienceIntermediate.
  ///
  /// In es, this message translates to:
  /// **'Intermedio'**
  String get experienceIntermediate;

  /// No description provided for @experienceAdvanced.
  ///
  /// In es, this message translates to:
  /// **'Avanzado'**
  String get experienceAdvanced;

  /// No description provided for @cardioLow.
  ///
  /// In es, this message translates to:
  /// **'Baja'**
  String get cardioLow;

  /// No description provided for @cardioModerate.
  ///
  /// In es, this message translates to:
  /// **'Moderada'**
  String get cardioModerate;

  /// No description provided for @cardioHigh.
  ///
  /// In es, this message translates to:
  /// **'Alta'**
  String get cardioHigh;

  /// No description provided for @greeting.
  ///
  /// In es, this message translates to:
  /// **'Hola, {name}'**
  String greeting(String name);

  /// No description provided for @dashboardProgram.
  ///
  /// In es, this message translates to:
  /// **'Programa'**
  String get dashboardProgram;

  /// No description provided for @dashboardNoProgram.
  ///
  /// In es, this message translates to:
  /// **'Sin programa activo'**
  String get dashboardNoProgram;

  /// No description provided for @dashboardWeekOf.
  ///
  /// In es, this message translates to:
  /// **'Semana {week} de {total}'**
  String dashboardWeekOf(int week, int total);

  /// No description provided for @dashboardStartsIn.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, =0{Empieza hoy} =1{Empieza mañana} other{Empieza en {days} días}}'**
  String dashboardStartsIn(int days);

  /// No description provided for @dashboardProgramFinished.
  ///
  /// In es, this message translates to:
  /// **'Programa completado'**
  String get dashboardProgramFinished;

  /// No description provided for @dashboardElapsed.
  ///
  /// In es, this message translates to:
  /// **'{percent} % del programa transcurrido'**
  String dashboardElapsed(int percent);

  /// No description provided for @dashboardSessionsDone.
  ///
  /// In es, this message translates to:
  /// **'sesiones completadas'**
  String get dashboardSessionsDone;

  /// No description provided for @dashboardWeeksLeft.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{semana restante} other{semanas restantes}}'**
  String dashboardWeeksLeft(int count);

  /// No description provided for @dashboardNextSession.
  ///
  /// In es, this message translates to:
  /// **'Próxima: {name} · {date}'**
  String dashboardNextSession(String name, String date);

  /// No description provided for @dashboardToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get dashboardToday;

  /// No description provided for @dashboardRestDay.
  ///
  /// In es, this message translates to:
  /// **'Hoy no hay sesión programada'**
  String get dashboardRestDay;

  /// No description provided for @dashboardExercises.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{ejercicio} other{ejercicios}}'**
  String dashboardExercises(int count);

  /// No description provided for @dashboardThisWeek.
  ///
  /// In es, this message translates to:
  /// **'Esta semana'**
  String get dashboardThisWeek;

  /// No description provided for @adherence.
  ///
  /// In es, this message translates to:
  /// **'adherencia'**
  String get adherence;

  /// No description provided for @bodyWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso corporal'**
  String get bodyWeight;

  /// No description provided for @targetRir.
  ///
  /// In es, this message translates to:
  /// **'RIR objetivo'**
  String get targetRir;

  /// No description provided for @unitMinutes.
  ///
  /// In es, this message translates to:
  /// **'min'**
  String get unitMinutes;

  /// No description provided for @phaseLabel.
  ///
  /// In es, this message translates to:
  /// **'Fase {number} · {name}'**
  String phaseLabel(int number, String name);

  /// No description provided for @sessionTypeStrength.
  ///
  /// In es, this message translates to:
  /// **'Fuerza'**
  String get sessionTypeStrength;

  /// No description provided for @sessionTypeMobility.
  ///
  /// In es, this message translates to:
  /// **'Movilidad'**
  String get sessionTypeMobility;

  /// No description provided for @sessionTypeConditioning.
  ///
  /// In es, this message translates to:
  /// **'Acondicionamiento'**
  String get sessionTypeConditioning;

  /// No description provided for @sessionTypeSoccer.
  ///
  /// In es, this message translates to:
  /// **'Fútbol'**
  String get sessionTypeSoccer;

  /// No description provided for @sessionTypeRest.
  ///
  /// In es, this message translates to:
  /// **'Descanso'**
  String get sessionTypeRest;

  /// No description provided for @statusScheduled.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get statusScheduled;

  /// No description provided for @statusInProgress.
  ///
  /// In es, this message translates to:
  /// **'En curso'**
  String get statusInProgress;

  /// No description provided for @statusCompleted.
  ///
  /// In es, this message translates to:
  /// **'Completada'**
  String get statusCompleted;

  /// No description provided for @statusPartial.
  ///
  /// In es, this message translates to:
  /// **'Parcial'**
  String get statusPartial;

  /// No description provided for @statusSkipped.
  ///
  /// In es, this message translates to:
  /// **'Omitida'**
  String get statusSkipped;

  /// No description provided for @programStatusDraft.
  ///
  /// In es, this message translates to:
  /// **'Borrador'**
  String get programStatusDraft;

  /// No description provided for @programStatusActive.
  ///
  /// In es, this message translates to:
  /// **'Activo'**
  String get programStatusActive;

  /// No description provided for @programStatusPaused.
  ///
  /// In es, this message translates to:
  /// **'En pausa'**
  String get programStatusPaused;

  /// No description provided for @programStatusCompleted.
  ///
  /// In es, this message translates to:
  /// **'Completado'**
  String get programStatusCompleted;

  /// No description provided for @programStatusArchived.
  ///
  /// In es, this message translates to:
  /// **'Archivado'**
  String get programStatusArchived;

  /// No description provided for @rolePrimary.
  ///
  /// In es, this message translates to:
  /// **'BÁSICO'**
  String get rolePrimary;

  /// No description provided for @roleSecondary.
  ///
  /// In es, this message translates to:
  /// **'SECUNDARIO'**
  String get roleSecondary;

  /// No description provided for @roleAccessory.
  ///
  /// In es, this message translates to:
  /// **'ACCESORIO'**
  String get roleAccessory;

  /// No description provided for @trainNoProgramHint.
  ///
  /// In es, this message translates to:
  /// **'Activa un programa para ver tu calendario.'**
  String get trainNoProgramHint;

  /// No description provided for @previousWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana anterior'**
  String get previousWeek;

  /// No description provided for @nextWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana siguiente'**
  String get nextWeek;

  /// No description provided for @sessionPlanTitle.
  ///
  /// In es, this message translates to:
  /// **'Sesión'**
  String get sessionPlanTitle;

  /// No description provided for @sessionPlanMissing.
  ///
  /// In es, this message translates to:
  /// **'Plantilla no disponible'**
  String get sessionPlanMissing;

  /// No description provided for @sessionPlanMissingHint.
  ///
  /// In es, this message translates to:
  /// **'La plantilla de esta sesión se eliminó. El historial registrado se conserva.'**
  String get sessionPlanMissingHint;

  /// No description provided for @weekNumber.
  ///
  /// In es, this message translates to:
  /// **'Semana {week}'**
  String weekNumber(int week);

  /// No description provided for @deloadWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana de descarga'**
  String get deloadWeek;

  /// No description provided for @cardio.
  ///
  /// In es, this message translates to:
  /// **'Cardio'**
  String get cardio;

  /// No description provided for @cardioTolerance.
  ///
  /// In es, this message translates to:
  /// **'Volúmenes orientativos, sujetos a tolerancia.'**
  String get cardioTolerance;

  /// No description provided for @prescriptionDisclaimer.
  ///
  /// In es, this message translates to:
  /// **'Las prescripciones son reglas prácticas orientativas, no un algoritmo validado clínicamente. Reduce series, carga o volumen según tu recuperación real.'**
  String get prescriptionDisclaimer;

  /// No description provided for @perSide.
  ///
  /// In es, this message translates to:
  /// **'por lado'**
  String get perSide;

  /// No description provided for @rir.
  ///
  /// In es, this message translates to:
  /// **'RIR'**
  String get rir;

  /// No description provided for @restSeconds.
  ///
  /// In es, this message translates to:
  /// **'descanso {time}'**
  String restSeconds(String time);

  /// No description provided for @optionalExtraSets.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{+1 serie opcional si toleras el volumen} other{+{count} series opcionales si toleras el volumen}}'**
  String optionalExtraSets(int count);

  /// No description provided for @noteWeekRuleApplied.
  ///
  /// In es, this message translates to:
  /// **'Series, repeticiones y RIR según la semana del programa'**
  String get noteWeekRuleApplied;

  /// No description provided for @noteSetsCapped.
  ///
  /// In es, this message translates to:
  /// **'Series reducidas al tope de esta semana'**
  String get noteSetsCapped;

  /// No description provided for @noteTemplateReps.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones de la plantilla; series y RIR según la semana'**
  String get noteTemplateReps;

  /// No description provided for @programsTitle.
  ///
  /// In es, this message translates to:
  /// **'Programas'**
  String get programsTitle;

  /// No description provided for @programTitle.
  ///
  /// In es, this message translates to:
  /// **'Programa'**
  String get programTitle;

  /// No description provided for @programsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin programas'**
  String get programsEmpty;

  /// No description provided for @programsEmptyHint.
  ///
  /// In es, this message translates to:
  /// **'La creación y edición de programas llega en la siguiente fase de desarrollo.'**
  String get programsEmptyHint;

  /// No description provided for @weeksCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 semana} other{{count} semanas}}'**
  String weeksCount(int count);

  /// No description provided for @weeksRange.
  ///
  /// In es, this message translates to:
  /// **'Semanas {from}–{to}'**
  String weeksRange(int from, int to);

  /// No description provided for @startsOn.
  ///
  /// In es, this message translates to:
  /// **'Inicio: {date}'**
  String startsOn(String date);

  /// No description provided for @libraryTitle.
  ///
  /// In es, this message translates to:
  /// **'Biblioteca de ejercicios'**
  String get libraryTitle;

  /// No description provided for @libraryStrength.
  ///
  /// In es, this message translates to:
  /// **'Fuerza'**
  String get libraryStrength;

  /// No description provided for @libraryMobility.
  ///
  /// In es, this message translates to:
  /// **'Movilidad'**
  String get libraryMobility;

  /// No description provided for @libraryDetails.
  ///
  /// In es, this message translates to:
  /// **'Detalles'**
  String get libraryDetails;

  /// No description provided for @primaryMuscles.
  ///
  /// In es, this message translates to:
  /// **'Músculos principales'**
  String get primaryMuscles;

  /// No description provided for @secondaryMuscles.
  ///
  /// In es, this message translates to:
  /// **'Músculos secundarios'**
  String get secondaryMuscles;

  /// No description provided for @loadRecording.
  ///
  /// In es, this message translates to:
  /// **'Registro de carga'**
  String get loadRecording;

  /// No description provided for @unilateral.
  ///
  /// In es, this message translates to:
  /// **'Unilateral'**
  String get unilateral;

  /// No description provided for @unilateralHint.
  ///
  /// In es, this message translates to:
  /// **'Carga y repeticiones se registran por lado.'**
  String get unilateralHint;

  /// No description provided for @oneRepMaxEstimate.
  ///
  /// In es, this message translates to:
  /// **'1RM estimada'**
  String get oneRepMaxEstimate;

  /// No description provided for @oneRepMaxAllowed.
  ///
  /// In es, this message translates to:
  /// **'Se calcula (Epley) en series apropiadas; es una estimación.'**
  String get oneRepMaxAllowed;

  /// No description provided for @oneRepMaxNotAllowed.
  ///
  /// In es, this message translates to:
  /// **'No se calcula: la carga no es comparable.'**
  String get oneRepMaxNotAllowed;

  /// No description provided for @instructions.
  ///
  /// In es, this message translates to:
  /// **'Instrucciones'**
  String get instructions;

  /// No description provided for @initialDosage.
  ///
  /// In es, this message translates to:
  /// **'Dosificación inicial'**
  String get initialDosage;

  /// No description provided for @commonErrors.
  ///
  /// In es, this message translates to:
  /// **'Errores frecuentes'**
  String get commonErrors;

  /// No description provided for @variants.
  ///
  /// In es, this message translates to:
  /// **'Variantes'**
  String get variants;

  /// No description provided for @reference.
  ///
  /// In es, this message translates to:
  /// **'Referencia'**
  String get reference;

  /// No description provided for @zone.
  ///
  /// In es, this message translates to:
  /// **'Zona'**
  String get zone;

  /// No description provided for @level.
  ///
  /// In es, this message translates to:
  /// **'Nivel'**
  String get level;

  /// No description provided for @levelBasic.
  ///
  /// In es, this message translates to:
  /// **'Básico'**
  String get levelBasic;

  /// No description provided for @levelIntermediate.
  ///
  /// In es, this message translates to:
  /// **'Intermedio'**
  String get levelIntermediate;

  /// No description provided for @levelAdvanced.
  ///
  /// In es, this message translates to:
  /// **'Avanzado'**
  String get levelAdvanced;

  /// No description provided for @loadBarbellTotal.
  ///
  /// In es, this message translates to:
  /// **'Carga total (barra incluida)'**
  String get loadBarbellTotal;

  /// No description provided for @loadDumbbellEach.
  ///
  /// In es, this message translates to:
  /// **'Por mancuerna'**
  String get loadDumbbellEach;

  /// No description provided for @loadMachine.
  ///
  /// In es, this message translates to:
  /// **'Máquina / polea'**
  String get loadMachine;

  /// No description provided for @loadBodyweight.
  ///
  /// In es, this message translates to:
  /// **'Peso corporal'**
  String get loadBodyweight;

  /// No description provided for @loadBodyweightAssisted.
  ///
  /// In es, this message translates to:
  /// **'Asistencia (menos es más difícil)'**
  String get loadBodyweightAssisted;

  /// No description provided for @loadBodyweightPlusLoad.
  ///
  /// In es, this message translates to:
  /// **'Peso corporal + lastre'**
  String get loadBodyweightPlusLoad;

  /// No description provided for @loadBand.
  ///
  /// In es, this message translates to:
  /// **'Banda / sin escala comparable'**
  String get loadBand;

  /// No description provided for @regionUpper.
  ///
  /// In es, this message translates to:
  /// **'Tren superior'**
  String get regionUpper;

  /// No description provided for @regionLower.
  ///
  /// In es, this message translates to:
  /// **'Tren inferior'**
  String get regionLower;

  /// No description provided for @regionCore.
  ///
  /// In es, this message translates to:
  /// **'Core'**
  String get regionCore;

  /// No description provided for @regionFullBody.
  ///
  /// In es, this message translates to:
  /// **'Cuerpo completo'**
  String get regionFullBody;

  /// No description provided for @muscleQuads.
  ///
  /// In es, this message translates to:
  /// **'cuádriceps'**
  String get muscleQuads;

  /// No description provided for @muscleGlutes.
  ///
  /// In es, this message translates to:
  /// **'glúteos'**
  String get muscleGlutes;

  /// No description provided for @muscleHamstrings.
  ///
  /// In es, this message translates to:
  /// **'isquiotibiales'**
  String get muscleHamstrings;

  /// No description provided for @muscleAdductors.
  ///
  /// In es, this message translates to:
  /// **'aductores'**
  String get muscleAdductors;

  /// No description provided for @muscleCalves.
  ///
  /// In es, this message translates to:
  /// **'pantorrillas'**
  String get muscleCalves;

  /// No description provided for @muscleLowerBack.
  ///
  /// In es, this message translates to:
  /// **'zona lumbar'**
  String get muscleLowerBack;

  /// No description provided for @muscleChest.
  ///
  /// In es, this message translates to:
  /// **'pectoral'**
  String get muscleChest;

  /// No description provided for @muscleLats.
  ///
  /// In es, this message translates to:
  /// **'dorsal ancho'**
  String get muscleLats;

  /// No description provided for @muscleUpperBack.
  ///
  /// In es, this message translates to:
  /// **'espalda alta'**
  String get muscleUpperBack;

  /// No description provided for @muscleShoulders.
  ///
  /// In es, this message translates to:
  /// **'hombros'**
  String get muscleShoulders;

  /// No description provided for @muscleRearDelts.
  ///
  /// In es, this message translates to:
  /// **'deltoides posterior'**
  String get muscleRearDelts;

  /// No description provided for @muscleBiceps.
  ///
  /// In es, this message translates to:
  /// **'bíceps'**
  String get muscleBiceps;

  /// No description provided for @muscleTriceps.
  ///
  /// In es, this message translates to:
  /// **'tríceps'**
  String get muscleTriceps;

  /// No description provided for @muscleCore.
  ///
  /// In es, this message translates to:
  /// **'core'**
  String get muscleCore;

  /// No description provided for @muscleForearms.
  ///
  /// In es, this message translates to:
  /// **'antebrazos'**
  String get muscleForearms;

  /// No description provided for @muscleTraps.
  ///
  /// In es, this message translates to:
  /// **'trapecio'**
  String get muscleTraps;

  /// No description provided for @profileAthlete.
  ///
  /// In es, this message translates to:
  /// **'Atleta'**
  String get profileAthlete;

  /// No description provided for @profileAge.
  ///
  /// In es, this message translates to:
  /// **'años'**
  String get profileAge;

  /// No description provided for @profileEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar perfil'**
  String get profileEdit;

  /// No description provided for @progressEmpty.
  ///
  /// In es, this message translates to:
  /// **'Las gráficas mostrarán sólo registros reales en cuanto registres entrenamientos. El registro de sesiones llega en la siguiente fase de desarrollo.'**
  String get progressEmpty;

  /// No description provided for @recoveryEmpty.
  ///
  /// In es, this message translates to:
  /// **'El check-in diario de sueño, energía y fatiga llega en una próxima fase de desarrollo.'**
  String get recoveryEmpty;

  /// No description provided for @actionCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get actionCancel;

  /// No description provided for @actionPause.
  ///
  /// In es, this message translates to:
  /// **'Pausar'**
  String get actionPause;

  /// No description provided for @actionResume.
  ///
  /// In es, this message translates to:
  /// **'Reanudar'**
  String get actionResume;

  /// No description provided for @liveStart.
  ///
  /// In es, this message translates to:
  /// **'Empezar entrenamiento'**
  String get liveStart;

  /// No description provided for @liveResume.
  ///
  /// In es, this message translates to:
  /// **'Continuar entrenamiento'**
  String get liveResume;

  /// No description provided for @liveFinish.
  ///
  /// In es, this message translates to:
  /// **'Terminar'**
  String get liveFinish;

  /// No description provided for @liveFinishTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Terminar la sesión?'**
  String get liveFinishTitle;

  /// No description provided for @liveFinishBody.
  ///
  /// In es, this message translates to:
  /// **'{done} de {target} series registradas. Las pendientes se marcarán como omitidas.'**
  String liveFinishBody(int done, int target);

  /// No description provided for @liveDiscard.
  ///
  /// In es, this message translates to:
  /// **'Descartar sesión'**
  String get liveDiscard;

  /// No description provided for @liveDiscardBody.
  ///
  /// In es, this message translates to:
  /// **'La sesión queda cancelada y el día vuelve a estar pendiente. Las series registradas se conservan en el historial.'**
  String get liveDiscardBody;

  /// No description provided for @liveEmpty.
  ///
  /// In es, this message translates to:
  /// **'Esta sesión no tiene ejercicios de fuerza para registrar.'**
  String get liveEmpty;

  /// No description provided for @liveCompleted.
  ///
  /// In es, this message translates to:
  /// **'Sesión completada'**
  String get liveCompleted;

  /// No description provided for @livePartial.
  ///
  /// In es, this message translates to:
  /// **'Sesión guardada como parcial'**
  String get livePartial;

  /// No description provided for @setsProgress.
  ///
  /// In es, this message translates to:
  /// **'{done}/{total} series'**
  String setsProgress(int done, int total);

  /// No description provided for @logSet.
  ///
  /// In es, this message translates to:
  /// **'Registrar serie {n}'**
  String logSet(int n);

  /// No description provided for @logExtraSet.
  ///
  /// In es, this message translates to:
  /// **'Registrar serie extra'**
  String get logExtraSet;

  /// No description provided for @fieldWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso ({unit})'**
  String fieldWeight(String unit);

  /// No description provided for @fieldReps.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones'**
  String get fieldReps;

  /// No description provided for @fieldSeconds.
  ///
  /// In es, this message translates to:
  /// **'Segundos'**
  String get fieldSeconds;

  /// No description provided for @fieldMeters.
  ///
  /// In es, this message translates to:
  /// **'Metros'**
  String get fieldMeters;

  /// No description provided for @lastTime.
  ///
  /// In es, this message translates to:
  /// **'Última vez: {weight}'**
  String lastTime(String weight);

  /// No description provided for @undoSet.
  ///
  /// In es, this message translates to:
  /// **'Deshacer serie {n}'**
  String undoSet(int n);

  /// No description provided for @restTitle.
  ///
  /// In es, this message translates to:
  /// **'Descanso'**
  String get restTitle;

  /// No description provided for @restOver.
  ///
  /// In es, this message translates to:
  /// **'¡Descanso terminado!'**
  String get restOver;

  /// No description provided for @restSkip.
  ///
  /// In es, this message translates to:
  /// **'Saltar'**
  String get restSkip;

  /// No description provided for @restStart.
  ///
  /// In es, this message translates to:
  /// **'Descanso {time}'**
  String restStart(String time);

  /// No description provided for @restAlertBody.
  ///
  /// In es, this message translates to:
  /// **'Vuelve a {name}'**
  String restAlertBody(String name);

  /// No description provided for @timerPaused.
  ///
  /// In es, this message translates to:
  /// **'En pausa'**
  String get timerPaused;

  /// No description provided for @cardioStart.
  ///
  /// In es, this message translates to:
  /// **'Iniciar cronómetro'**
  String get cardioStart;

  /// No description provided for @cardioResume.
  ///
  /// In es, this message translates to:
  /// **'Continuar cardio'**
  String get cardioResume;

  /// No description provided for @cardioActivity.
  ///
  /// In es, this message translates to:
  /// **'Actividad'**
  String get cardioActivity;

  /// No description provided for @modalityWalk.
  ///
  /// In es, this message translates to:
  /// **'Caminata'**
  String get modalityWalk;

  /// No description provided for @modalityRun.
  ///
  /// In es, this message translates to:
  /// **'Carrera'**
  String get modalityRun;

  /// No description provided for @modalityBike.
  ///
  /// In es, this message translates to:
  /// **'Bicicleta'**
  String get modalityBike;

  /// No description provided for @modalityElliptical.
  ///
  /// In es, this message translates to:
  /// **'Elíptica'**
  String get modalityElliptical;

  /// No description provided for @modalityRower.
  ///
  /// In es, this message translates to:
  /// **'Remo'**
  String get modalityRower;

  /// No description provided for @modalityOther.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get modalityOther;

  /// No description provided for @cardioGoal.
  ///
  /// In es, this message translates to:
  /// **'Objetivo'**
  String get cardioGoal;

  /// No description provided for @cardioGoalFree.
  ///
  /// In es, this message translates to:
  /// **'Libre'**
  String get cardioGoalFree;

  /// No description provided for @cardioRemaining.
  ///
  /// In es, this message translates to:
  /// **'Faltan {time}'**
  String cardioRemaining(String time);

  /// No description provided for @cardioGoalReached.
  ///
  /// In es, this message translates to:
  /// **'Objetivo cumplido'**
  String get cardioGoalReached;

  /// No description provided for @cardioGoalAlert.
  ///
  /// In es, this message translates to:
  /// **'Objetivo de {minutes} min cumplido'**
  String cardioGoalAlert(int minutes);

  /// No description provided for @cardioFinish.
  ///
  /// In es, this message translates to:
  /// **'Terminar y guardar'**
  String get cardioFinish;

  /// No description provided for @cardioDistance.
  ///
  /// In es, this message translates to:
  /// **'Distancia en km (opcional)'**
  String get cardioDistance;

  /// No description provided for @cardioRpe.
  ///
  /// In es, this message translates to:
  /// **'Esfuerzo percibido (1–10)'**
  String get cardioRpe;

  /// No description provided for @cardioTooShort.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay tiempo registrado.'**
  String get cardioTooShort;

  /// No description provided for @cardioSaved.
  ///
  /// In es, this message translates to:
  /// **'Cardio guardado: {time}'**
  String cardioSaved(String time);

  /// No description provided for @cardioLogged.
  ///
  /// In es, this message translates to:
  /// **'Registrado: {time} · {activity}'**
  String cardioLogged(String time, String activity);

  /// No description provided for @intervalWarmup.
  ///
  /// In es, this message translates to:
  /// **'Calentamiento'**
  String get intervalWarmup;

  /// No description provided for @intervalWork.
  ///
  /// In es, this message translates to:
  /// **'Trabajo'**
  String get intervalWork;

  /// No description provided for @intervalRecovery.
  ///
  /// In es, this message translates to:
  /// **'Recuperación'**
  String get intervalRecovery;

  /// No description provided for @intervalCooldown.
  ///
  /// In es, this message translates to:
  /// **'Vuelta a la calma'**
  String get intervalCooldown;

  /// No description provided for @intervalRound.
  ///
  /// In es, this message translates to:
  /// **'Ronda {n} de {total}'**
  String intervalRound(int n, int total);

  /// No description provided for @intervalNext.
  ///
  /// In es, this message translates to:
  /// **'Después: {step}'**
  String intervalNext(String step);

  /// No description provided for @intervalsDone.
  ///
  /// In es, this message translates to:
  /// **'Intervalos completados. Puedes seguir o guardar.'**
  String get intervalsDone;

  /// No description provided for @fieldWeightUnit.
  ///
  /// In es, this message translates to:
  /// **'Unidad de peso del gimnasio'**
  String get fieldWeightUnit;

  /// No description provided for @converterTitle.
  ///
  /// In es, this message translates to:
  /// **'Conversor kg ↔ lb'**
  String get converterTitle;

  /// No description provided for @converterInput.
  ///
  /// In es, this message translates to:
  /// **'Peso'**
  String get converterInput;

  /// No description provided for @converterLoadable.
  ///
  /// In es, this message translates to:
  /// **'Redondeado a discos: {value}'**
  String converterLoadable(String value);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
