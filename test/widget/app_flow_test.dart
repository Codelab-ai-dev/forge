import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forge/core/database/app_database.dart';
import 'package:forge/core/database/seed/athletic_prep_program.dart';
import 'package:forge/core/utils/local_date.dart';
import 'package:forge/features/athlete_profile/data/athlete_repository.dart';
import 'package:forge/features/onboarding/data/onboarding_service.dart';
import 'package:forge/features/settings/data/settings_repository.dart';
import 'package:forge/features/training_programs/data/program_repository.dart';
import 'package:forge/shared/models/enums.dart';

import 'test_harness.dart';

Future<void> _seedAthleteWithProgram(AppDatabase db, LocalDate start) async {
  final athletes = AthleteRepository(db, SettingsRepository(db));
  await OnboardingService(db, athletes, ProgramRepository(db)).complete(
    profile: const AthleteProfileInput(
      displayName: 'Gustavo',
      birthYear: 1984,
      heightCm: 174,
      experienceLevel: ExperienceLevel.returning,
      gymDaysPerWeek: 4,
      cardioBaseline: CardioBaseline.low,
      goals: ['strength'],
    ),
    initialWeightKg: 84,
    program: buildAthleticPrepProgram(),
    start: start,
  );
}

void main() {
  testWidgets('onboarding creates the profile and opens the dashboard',
      (tester) async {
    final db = memoryDatabase();
    addTearDown(db.close);
    await pumpForge(tester, db);

    expect(find.text('FORGE'), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboarding-next')));
    await settle(tester);

    await tester.enterText(find.byKey(const Key('profile-name')), 'Gustavo');
    expect(find.text('84'), findsOneWidget, reason: 'seeded editable weight');
    await tester.tap(find.byKey(const Key('onboarding-next')));
    await settle(tester);

    expect(find.text('Preparación Atlética — Fuerza y Fútbol'), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboarding-finish')));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await settle(tester, frames: 40);

    expect(find.text('Hola, Gustavo'), findsOneWidget);
    expect(find.text('PROGRAMA'), findsOneWidget);

    final schedule = await tester.runAsync(
        () => db.select(db.scheduledWorkouts).get());
    expect(schedule, hasLength(96));
    await unmount(tester);
  });

  testWidgets('onboarding blocks an empty name', (tester) async {
    final db = memoryDatabase();
    addTearDown(db.close);
    await pumpForge(tester, db);
    await tester.tap(find.byKey(const Key('onboarding-next')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('onboarding-next')));
    await settle(tester);
    expect(find.text('Obligatorio'), findsOneWidget);
    expect(find.byKey(const Key('onboarding-finish')), findsNothing);
    await unmount(tester);
  });

  testWidgets('dashboard shows week, phase and today from SQLite',
      (tester) async {
    final db = memoryDatabase();
    addTearDown(db.close);
    final today = LocalDate.today();
    await tester.runAsync(() => _seedAthleteWithProgram(db, today));
    await pumpForge(tester, db);

    expect(find.text('Semana 1 de 16'), findsOneWidget);
    expect(find.text('Fase 1 · Readaptación'), findsOneWidget);
    expect(find.text('0/96'), findsOneWidget);
    // The program starts today, so today's session is the first template
    // matching today's weekday (every day but Sunday has one).
    if (today.weekday != DateTime.sunday) {
      expect(find.text('Pendiente'), findsWidgets);
    } else {
      expect(find.text('Hoy no hay sesión programada'), findsOneWidget);
    }
    await tester.scrollUntilVisible(find.text('84 kg'), 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('84 kg'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('session plan shows the week 1 prescription', (tester) async {
    final db = memoryDatabase();
    addTearDown(db.close);
    // Start on a Monday so the first session is Lower Body A.
    final today = LocalDate.today();
    final monday = today.addDays((8 - today.weekday) % 7);
    await tester.runAsync(() => _seedAthleteWithProgram(db, monday));
    await pumpForge(tester, db);

    await tester.tap(find.text('Entrenar'));
    await settle(tester);
    await tester.tap(find.text('Lower Body A'));
    await settle(tester);

    expect(find.text('Sentadilla con barra'), findsOneWidget);
    expect(find.text('2 × 10–12'), findsOneWidget);
    expect(find.textContaining('RIR 4–5'), findsWidgets);
    await unmount(tester);
  });

  testWidgets('logging a set starts the rest countdown', (tester) async {
    final db = memoryDatabase();
    addTearDown(db.close);
    final today = LocalDate.today();
    final monday = today.addDays((8 - today.weekday) % 7);
    await tester.runAsync(() => _seedAthleteWithProgram(db, monday));
    await pumpForge(tester, db);

    await tester.tap(find.text('Entrenar'));
    await settle(tester);
    await tester.tap(find.text('Lower Body A'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('live-start')));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)));
    await settle(tester);

    expect(find.text('0/2 series'), findsWidgets);
    await tester.tap(find.byKey(const Key('log-set')));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)));
    await settle(tester);

    expect(find.text('1/2 series'), findsOneWidget);
    expect(find.byKey(const Key('rest-clock')), findsOneWidget);
    expect(find.text('Descanso'), findsOneWidget);
    final set = await tester.runAsync(() => (db.select(db.workoutSets)
          ..where((s) => s.status.equalsValue(SetStatus.completed)))
        .getSingle());
    expect(set!.reps, 12, reason: 'prefilled with the top of the range');

    await tester.tap(find.byKey(const Key('rest-skip')));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
    await settle(tester);
    expect(find.byKey(const Key('rest-clock')), findsNothing);
    await unmount(tester);
  });

  testWidgets('switching a lift to lb converts the load and saves the unit',
      (tester) async {
    final db = memoryDatabase();
    addTearDown(db.close);
    final today = LocalDate.today();
    final monday = today.addDays((8 - today.weekday) % 7);
    await tester.runAsync(() => _seedAthleteWithProgram(db, monday));
    await pumpForge(tester, db);

    await tester.tap(find.text('Entrenar'));
    await settle(tester);
    await tester.tap(find.text('Lower Body A'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('live-start')));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)));
    await settle(tester);

    // 4 × +2.5 kg = 10 kg ≈ 22 lb.
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byTooltip('+ 2,5'));
      await tester.pump();
    }
    expect(find.text('= 22 lb'), findsOneWidget);
    await tester.tap(find.text('lb').first);
    await settle(tester);
    expect(find.text('22,5'), findsOneWidget);
    expect(find.text('= 10,2 kg'), findsOneWidget);

    await tester.tap(find.byKey(const Key('log-set')));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)));
    await settle(tester);
    final set = await tester.runAsync(() => (db.select(db.workoutSets)
          ..where((s) => s.status.equalsValue(SetStatus.completed)))
        .getSingle());
    expect(set!.weight, 22.5);
    expect(set.unit, WeightUnit.lb);
    await unmount(tester);
  });
}
