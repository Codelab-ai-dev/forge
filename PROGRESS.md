# PROGRESS

## Phase 1 — Foundation ✅ (2026-10-21)

**Verification:** `flutter analyze` with no issues · `flutter test` passes 43 of 43 · `flutter build apk --debug` builds `build/app/outputs/flutter-apk/app-debug.apk`.

Android note: `flutter_local_notifications` 22 requires *core library desugaring* (`desugar_jdk_libs 2.1.4`), and it is already enabled in `android/app/build.gradle.kts`.

### Implemented

- Flutter 3.47.5 project (Android) with the structure `app/ core/ features/<f>/{presentation,domain,data} shared/`.
- **Theme:** dark mode with tokens (`ForgeTokens`, `ForgeColors`), the requested palette and Material 3. Touch targets are at least 48 dp, and tabular figures are used for metrics.
- **Localization:** `gen-l10n` with Spanish (default) and English, 174 keys. Values stored in the database (muscles, enums) are translated from stable keys.
- **Navigation:** GoRouter + `StatefulShellRoute` with 5 tabs. A redirect sends the user to onboarding when no athlete exists.
- **Database:** Drift, **complete v1 schema** with 26 tables:
  - UUID v7 identifiers.
  - Calendar dates stored as `yyyy-MM-dd` (`LocalDate`), instants as UTC ISO-8601.
  - Foreign keys enabled. History tables use RESTRICT or SET NULL, and CASCADE is used only within an aggregate.
  - CHECK constraints on ranges and indexes on date queries.
  - Snapshot of names and prescriptions in history.
  - Exported schema in `drift_schemas/` and a test that checks it.
- **Seeds:**
  - 26 strength exercises with load type, unilaterality and e1RM eligibility.
  - 10 mobility exercises.
  - The "Preparación Atlética — Fuerza y Fútbol" program: 4 phases, 16 weekly rules, 6 templates, and weekly cardio for weeks 1–8. The Tuesday/Friday split is calculated, and a test confirms it adds up to the weekly target.
- **Domain (pure Dart, tested):**
  - `PeriodizationEngine`, with primary, secondary and accessory roles and explanatory notes.
  - `ScheduleGenerator`, using 7-day blocks counted from the chosen date; a mid-week start works correctly.
  - `LegSpacingValidator`, `AdherenceCalculator`, `ProgramProgressCalculator`, `CardioDistribution`, `DurationEstimator` and `SessionPlanner`.
- **Onboarding:**
  - Profile with editable initial values; the business rules do not depend on them.
  - Choice of program and start date, with a preview of the first session and the end date.
  - Everything is saved in a single transaction.
- **Dashboard (real data):**
  - Program: week, phase, weeks remaining, progress, and completed vs scheduled sessions.
  - Next session.
  - Today: type, name, estimated duration, number of exercises, target RIR and status.
  - Weekly adherence and latest body weight.
- **Train:** weekly calendar navigation and a session view with the prescription resolved for that week.
- **Profile:** view and edit the profile, programs (list and detail of phases and weeks), and the exercise library (strength and mobility, with search and detail views).

### Content decisions FORGE made where the source program is silent (editable)

- Weeks 7, 8, 10–12 and 16 inherit their reps from the previous week.
- Roles:
  - *Primary* lifts take sets, reps and RIR from the week: squat, bench press and trap bar deadlift.
  - *Secondary* lifts keep their template reps: RDL, supported row, leg press, incline press and assisted pull-ups. Upper B is a hypertrophy day, so it is not lowered to 4–6 reps.
  - Accessories are capped at the minimum number of main sets for the week.
- When a week allows "3–4 sets", 3 are prescribed and the 4th is shown as optional.
- Assisted Nordic: 1 set of 3–5 in weeks 5–8 and 2 sets from week 9. Leg curl on Lower B drops from 2 to 1 set from week 5.
- Warm-up and cool-down walks of 5 minutes each from week 5. For week 4, the "20–25 min" walk counts as 20.
- Tuesday/Friday cardio has no assigned modality. Weeks 9–16 have no minute target, because the source program gives none.
- Duration estimate: 40 s per set plus the prescribed rest (60 s if none is given). It is an approximation and is labeled as one.

### Known limitations

- The Progress and Recovery tabs show honest empty states. Nothing is simulated.
- Programs cannot be created or edited yet, and days cannot be moved.
- Content stored in the database (names, instructions) is in Spanish only.
- Android release signing is not configured; the release build uses the debug key.

## Phase 2 — Training engine (in progress)

### Done (2026-10-22)

- **Live strength session** (`features/workout_session`), started from the session plan:
  - Prescribed sets are snapshotted as `planned` rows.
  - Logging a set completes the next one, with load (±2.5 kg / 5 lb) and reps, seconds or meters. The values are prefilled from the target and the last load used.
  - Extra sets can be added past the target, and any set can be undone.
  - Finishing marks pending sets as skipped and the session as completed or partial, and the scheduled day follows.
- **Rest timer:**
  - It starts automatically after each set with the prescribed rest (90 s if none is given), using `restEndsAt`.
  - Controls: ±15 s, pause, skip, and manual presets for resting between exercises.
  - It vibrates in the app and schedules a local notification. The notification is exact only if the user grants exact alarms.
- **Cardio stopwatch** for each cardio block:
  - Activity choice: walk, run, bike, elliptical, rower or other.
  - It can pause, and paused time is excluded.
  - Modes: open, a minutes goal with a countdown, or guided intervals (warm-up / work / recovery / cool-down) when the block prescribes repeats.
  - Saving creates a `CardioSession` with optional distance and RPE.
  - Cardio on a strength day links to that day's session without completing the day.
- No schema change: the v1 tables already had everything needed.

### Pending

- Active session:
  - Set type (warm-up, back-off…), RIR, RPE and actual rest per set.
  - Open the interrupted session automatically on startup. Today it is resumed from the session plan.
  - Substitute, add and reorder exercises.
  - Log mobility sessions.
- Program management:
  - Editor: weekdays with `LegSpacingValidator`, prescriptions.
  - Duplicate, pause, resume, restart (with `cycle`) and archive.
  - Reschedule sessions and record off-calendar sessions.
- Monthly calendar, history, and editing of records with `editedAt`.

## Phases 3–6 (pending)

See the plan in ARCHITECTURE.md §5.
