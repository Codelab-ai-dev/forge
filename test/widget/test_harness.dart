import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forge/app/app.dart';
import 'package:forge/app/providers.dart';
import 'package:forge/core/database/app_database.dart';
import 'package:forge/features/workout_session/data/timer_alerts.dart';

AppDatabase memoryDatabase() => AppDatabase(
      DatabaseConnection(NativeDatabase.memory(),
          closeStreamsSynchronously: true),
    );

/// Pumps the full app on an isolated in-memory database.
Future<void> pumpForge(WidgetTester tester, AppDatabase db) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      timerAlertsProvider.overrideWithValue(const NoTimerAlerts()),
    ],
    child: const ForgeApp(),
  ));
  await settle(tester);
}

/// pumpAndSettle can't be used while a progress indicator animates, so pump
/// a bounded number of frames instead.
Future<void> settle(WidgetTester tester, {int frames = 20}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Unmounts the app so drift stream timers are cancelled before teardown.
Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 10));
}
