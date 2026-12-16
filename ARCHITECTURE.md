# FORGE — Arquitectura

## 1. Arquitectura resumida

App Flutter Android offline-first, un solo proceso, sin servidor.

```
┌──────────── presentation (Flutter widgets, GoRouter, Riverpod providers) ───────────┐
│  pantallas por feature  ·  shared/widgets  ·  app/theme (tokens)  ·  l10n (es, en)  │
└───────────────┬─────────────────────────────────────────────────────────────────────┘
                │ ref.watch / ref.read
┌───────────────▼─────────────── domain (Dart puro, sin Flutter) ─────────────────────┐
│  PeriodizationEngine · ScheduleGenerator · LegSpacingValidator · ProgressionEngine  │
│  RecoveryAssessmentService · AdherenceCalculator · OneRepMax (Epley) · WeightRounding│
│  modelos inmutables y enums compartidos (shared/models)                              │
└───────────────┬─────────────────────────────────────────────────────────────────────┘
                │ repositorios (clases concretas; interfaz sólo donde hay 2+ impls)
┌───────────────▼─────────────── data (Drift + SQLite) ───────────────────────────────┐
│  AppDatabase (esquema versionado, migraciones, FKs activas) · DAOs/repositorios     │
│  semillas: biblioteca de ejercicios, movilidad, programa de 16 semanas              │
└─────────────────────────────────────────────────────────────────────────────────────┘
```

- **Riverpod 3** para DI y estado. `appDatabaseProvider` se sobreescribe en tests con una base en memoria.
- **GoRouter 18** con `StatefulShellRoute.indexedStack` para las 5 pestañas; `redirect` a onboarding si no hay atleta.
- **Drift 2.35** sobre `sqlite3` 3.x (binarios nativos vía build hooks; `sqlite3_flutter_libs` ya es obsoleto y no se usa).
- Las reglas de entrenamiento viven en `features/*/domain` sin importar Flutter ni Drift → se prueban con `dart test`/`flutter test` puros.

## 2. Entidades y relaciones

```
Athlete 1─* AthleteMeasurement
Athlete 1─* TrainingProgram 1─* TrainingPhase 1─* TrainingWeek
                         1─* WorkoutTemplate 1─* WorkoutTemplateExercise *─1 Exercise
                         1─* ScheduledWorkout *─1 WorkoutTemplate (SET NULL)
ScheduledWorkout 0..1─* WorkoutSession 1─* WorkoutSessionExercise 1─* WorkoutSet
Exercise *─* Exercise (ExerciseAlternatives)
Athlete 1─* CardioSession 1─* CardioInterval
Athlete 1─* SoccerPerformanceSession 1─* SprintRecord
Athlete 1─* MobilitySession 1─* MobilitySessionEntry *─1 MobilityExercise
Athlete 1─* RecoveryCheckin (único por fecha)
Athlete 1─* PersonalRecord *─1 Exercise ; *─1 WorkoutSet (SET NULL)
Athlete 1─* ProgressionRecommendation *─1 Exercise
AppSettings (clave/valor)
```

Reglas de integridad:

- **IDs**: UUID v7 en texto (ordenables por tiempo, sin colisiones en una futura sincronización).
- **Fechas de calendario** (`scheduledDate`, `performedOn`, `measuredOn`, check-in) se guardan como `TEXT 'yyyy-MM-dd'` (tipo `LocalDate`): una sesión del lunes sigue siendo del lunes aunque cambie el huso horario.
- **Instantes** (`startedAt`, `completedAt`, `createdAt`…) se guardan como texto ISO-8601 en UTC (`store_date_time_values_as_text`).
- **Historial inmutable**: las sesiones copian (snapshot) nombre, prescripción, tipo de carga y unilateralidad. Las FKs de historial hacia plantillas son `SET NULL`; hacia ejercicios/atleta son `RESTRICT`. Borrar una plantilla nunca borra historial. Sólo hay `CASCADE` dentro de un agregado (sesión → ejercicios → series; programa → fases/semanas/plantillas).
- Los ejercicios y programas se **archivan** (`archivedAt`/`status`), no se eliminan.
- Correcciones del historial actualizan `updatedAt` y `editedAt`.

## 3. Motor de periodización

Tres capas de datos, todas editables:

1. **Plantilla objetivo** (`WorkoutTemplateExercise`): series/reps/descanso de la sección 9 del documento, más un **rol**:
   - `primary` — básico principal del día: toma series, reps y RIR de la semana.
   - `secondary` — compuesto secundario: toma series y RIR de la semana, conserva sus reps de plantilla.
   - `accessory` — conserva reps (8–15), series = `min(series de plantilla, tope de accesorios de la semana)`, RIR de la semana.
   - Ventana opcional `fromWeek`/`toWeek` (p. ej. Nordic asistido desde la semana 5).
2. **Regla semanal** (`TrainingWeek`): `mainSets min–max`, `mainReps min–max`, `RIR min–max`, `accessorySetsCap`, `isDeload`, minutos de cardio objetivo.
3. **`PeriodizationEngine.resolve(template, week)`** → `ResolvedPrescription` (series, rango de reps, RIR, descanso, y una lista de *notas explicativas*). Cuando la semana da un rango de series (p. ej. "3–4 si se tolera"), se prescribe el **mínimo** y el máximo queda como opcional sujeto a la recuperación del día. Nunca se prescriben más series que las de la plantilla objetivo para `secondary`/`accessory`, y la semana 1 está acotada por sus propios topes (2 series), así que nunca usa el volumen máximo.

Huecos del documento original (semanas sin reps explícitas: 7, 8, 10–12, 16) heredan las reps de la semana anterior de la misma fase; está documentado en la semilla y es editable.

`ScheduleGenerator`: la semana *n* del programa es el bloque de 7 días `[inicio + 7(n−1), inicio + 7n)`. Cada plantilla cae en el primer día de ese bloque con su día de la semana. Así, empezar un jueves produce semanas completas de 6 sesiones y la adherencia no cuenta sesiones anteriores al inicio. `LegSpacingValidator` impide que dos sesiones marcadas como exigentes de piernas queden en días consecutivos.

## 4. Estructura de carpetas

```
lib/
  main.dart
  app/            app.dart · router/ · theme/ · localization/ (ARB + generado)
  core/           database/ (tablas, conversores, AppDatabase, semillas) · utils/ (LocalDate, ids) · errors/
  features/<f>/   presentation/ · domain/ · data/
  shared/         widgets/ · models/ (enums compartidos)
test/             unit/ · widget/ · database/ (migraciones)
integration_test/
drift_schemas/    volcados JSON de cada versión del esquema
```

## 5. Plan por fases

| Fase | Contenido | Estado |
|---|---|---|
| 1 Foundation | proyecto, tema, navegación, Drift con esquema completo v1, perfil, onboarding, semillas, motor de periodización + calendario, dashboard de progreso, tests | ver PROGRESS.md |
| 2 Training engine | biblioteca, editor de programa, calendario, sesión activa, series, temporizador persistente, historial | |
| 3 Progression | ProgressionEngine, RIR/RPE, PRs, e1RM, gráficas de fuerza | |
| 4 Conditioning | cardio, intervalos, fútbol, sprints | |
| 5 Recovery | check-in, RecoveryAssessmentService, movilidad, notificaciones | |
| 6 Analytics & polish | dashboard completo, CSV/JSON, backup/restore, a11y, l10n en, integración, release | |

## 6. Riesgos técnicos

- **Temporizadores en segundo plano**: Android puede matar el proceso. Se persiste la marca de fin (`restEndsAt`) y se recalcula al reanudar; la notificación se programa con `flutter_local_notifications` (alarma inexacta por defecto; exacta sólo si el usuario concede `SCHEDULE_EXACT_ALARM`). No se promete ejecución continua.
- **Pérdida de datos**: cada serie se escribe en SQLite al confirmarse (sin buffers en memoria); la sesión activa se reconstruye desde la base al arrancar.
- **Zonas horarias**: fechas de calendario como `LocalDate`, instantes en UTC.
- **Migraciones**: volcados de esquema con `drift_dev schema dump` y tests de migración generados.
- **Fotos privadas**: se guardan en el directorio privado de la app (no MediaStore); no aparecen en la galería.
- **Restauración de respaldos**: validación de versión de esquema y transacción única; si falla, no se toca la base actual.
- **Cifras deportivas**: las reglas son heurísticas prácticas editables, no algoritmos validados clínicamente; la UI lo dice.
