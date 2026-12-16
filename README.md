# FORGE — Strength, Performance & Recovery

Offline Android app (Flutter) for tracking strength, cardio, soccer preparation, mobility and recovery. All data lives in local SQLite: there is no server and no account.

- Architecture and design decisions: [ARCHITECTURE.md](ARCHITECTURE.md)
- Status by phase and pending work: [PROGRESS.md](PROGRESS.md)

## Requirements

- Flutter stable (verified with **3.47.5 / Dart 3.13.4**)
- Android SDK (API 36 toolchain) and Android Studio's JDK

Main dependencies (versions resolved from pub.dev when the project was created): `flutter_riverpod 3.4`, `go_router 18.1`, `drift 2.35` + `drift_flutter 0.3` (`sqlite3` 3.x with build hooks; `sqlite3_flutter_libs` is no longer needed), `intl 0.20`, `uuid 4.6`, `fl_chart 1.2`, `flutter_local_notifications 22.3`, `shared_preferences 2.5`, `timezone`, `flutter_timezone`.

## Run

```bash
flutter pub get
dart run build_runner build      # generates app_database.g.dart
flutter gen-l10n                 # generates lib/app/localization/gen
flutter run                      # with a device or emulator connected
```

## Tests

```bash
flutter analyze
flutter test                     # unit, database and widget tests
```

- `test/unit/`: pure domain (periodization, calendar, adherence, cardio distribution, progress, LocalDate).
- `test/database/`: in-memory SQLite. Validates the schema against `drift_schemas/forge/drift_schema_v1.json`, plus foreign keys, CHECK constraints, seeding, program import and activation, and preservation of history.
- `test/widget/`: full app on an isolated in-memory database (onboarding, dashboard, session plan).

## Build Android

```bash
flutter build apk --debug
flutter build apk --release      # needs your own signing config (see PROGRESS.md)
```

## Schema migrations

1. Change the tables in `lib/core/database/tables/` and bump `schemaVersion`.
2. `dart run drift_dev make-migrations` exports the new version to `drift_schemas/` and generates the migration tests in `test/database/`.
3. Implement the step in `AppDatabase.migration` and run `flutter test`.
