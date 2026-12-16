import 'package:flutter_test/flutter_test.dart';
import 'package:forge/core/database/seed/athletic_prep_program.dart';
import 'package:forge/core/utils/local_date.dart';
import 'package:forge/features/cardio/domain/cardio_distribution.dart';
import 'package:forge/features/training_programs/domain/adherence.dart';
import 'package:forge/features/training_programs/domain/program_progress.dart';
import 'package:forge/shared/models/enums.dart';

void main() {
  group('AdherenceCalculator', () {
    const calc = AdherenceCalculator();
    final d = LocalDate(2026, 11, 2);

    test('only counts sessions due by the reference date', () {
      final s = calc.summarize([
        AdherenceEntry(date: d, status: ScheduledStatus.completed),
        AdherenceEntry(date: d.addDays(1), status: ScheduledStatus.partial),
        AdherenceEntry(date: d.addDays(2), status: ScheduledStatus.skipped),
        AdherenceEntry(
            date: d.addDays(3),
            status: ScheduledStatus.completed,
            rescheduled: true),
        AdherenceEntry(date: d.addDays(4), status: ScheduledStatus.scheduled),
        AdherenceEntry(date: d.addDays(9), status: ScheduledStatus.scheduled),
      ], d.addDays(4));
      expect(s.due, 5);
      expect(s.completed, 2);
      expect(s.partial, 1);
      expect(s.skipped, 1);
      expect(s.rescheduled, 1);
      expect(s.pending, 1);
      expect(s.percent, closeTo(40, 1e-9));
    });

    test('is undefined before anything is due', () {
      final s = calc.summarize(
          [AdherenceEntry(date: d, status: ScheduledStatus.scheduled)],
          d.addDays(-1));
      expect(s.due, 0);
      expect(s.percent, isNull);
    });
  });

  group('CardioDistribution', () {
    const dist = CardioDistribution();

    test('splits the remainder, extra minute first', () {
      expect(
        dist.splitRemainder(
            weeklyTargetMinutes: 35,
            fixedSessionMinutes: 20,
            flexibleSessions: 2),
        [8, 7],
      );
      expect(
        dist.splitRemainder(
            weeklyTargetMinutes: 10,
            fixedSessionMinutes: 20,
            flexibleSessions: 2),
        [0, 0],
      );
    });

    test('interval block minutes include warm-up and cool-down', () {
      expect(
        dist.intervalBlockMinutes(
            repeats: 6,
            workSeconds: 60,
            recoverySeconds: 120,
            warmupMinutes: 5,
            cooldownMinutes: 5),
        28,
      );
    });

    test('seeded weeks 1–8 add up to the weekly targets', () {
      final program = buildAthleticPrepProgram();
      for (final week in program.weeks.where((w) => w.weekNumber <= 8)) {
        var total = 0;
        for (final t in program.templates) {
          for (final c in t.cardio) {
            if (c.fromWeek <= week.weekNumber && week.weekNumber <= c.toWeek) {
              total += c.targetMinutes ?? 0;
            }
          }
        }
        expect(total, week.cardioTargetMinutes, reason: 'week ${week.weekNumber}');
      }
    });

    test('seeded interval targets match their structure', () {
      final saturday = buildAthleticPrepProgram()
          .templates
          .firstWhere((t) => t.key == 'conditioning');
      for (final c in saturday.cardio.where((c) => c.repeats != null)) {
        expect(
          dist.intervalBlockMinutes(
            repeats: c.repeats!,
            workSeconds: c.workSeconds!,
            recoverySeconds: c.recoverySeconds!,
            warmupMinutes: c.warmupMinutes ?? 0,
            cooldownMinutes: c.cooldownMinutes ?? 0,
          ),
          c.targetMinutes,
        );
      }
    });
  });

  group('ProgramProgressCalculator', () {
    const calc = ProgramProgressCalculator();
    final start = LocalDate(2026, 11, 2);
    const phases = [
      PhaseSpan(number: 1, name: 'A', startWeek: 1, endWeek: 4),
      PhaseSpan(number: 2, name: 'B', startWeek: 5, endWeek: 8),
    ];
    ScheduleItem item(int day, ScheduledStatus s) => ScheduleItem(
        id: '$day',
        date: start.addDays(day),
        status: s,
        name: 'S$day',
        weekNumber: day ~/ 7 + 1);

    test('before start', () {
      final p = calc.compute(
        start: start,
        durationWeeks: 8,
        phases: phases,
        schedule: [item(0, ScheduledStatus.scheduled)],
        today: start.addDays(-3),
      );
      expect(p.timeline, ProgramTimeline.notStarted);
      expect(p.daysUntilStart, 3);
      expect(p.weeksRemaining, 8);
      expect(p.nextSession!.id, '0');
    });

    test('in phase 2, week 5', () {
      final p = calc.compute(
        start: start,
        durationWeeks: 8,
        phases: phases,
        schedule: [
          item(0, ScheduledStatus.completed),
          item(29, ScheduledStatus.skipped),
          item(30, ScheduledStatus.scheduled),
          item(31, ScheduledStatus.scheduled),
        ],
        today: start.addDays(30),
      );
      expect(p.currentWeek, 5);
      expect(p.phase!.number, 2);
      expect(p.weeksRemaining, 3);
      expect(p.completedSessions, 1);
      expect(p.totalSessions, 4);
      expect(p.nextSession!.id, '30');
      expect(p.elapsedFraction, closeTo(30 / 56, 1e-9));
    });

    test('after the end', () {
      final p = calc.compute(
        start: start,
        durationWeeks: 8,
        phases: phases,
        schedule: const [],
        today: start.addDays(56),
      );
      expect(p.timeline, ProgramTimeline.finished);
      expect(p.weeksRemaining, 0);
      expect(p.elapsedFraction, 1);
    });
  });

  group('LocalDate', () {
    test('parses, formats and validates', () {
      expect(LocalDate.parse('2026-02-28').addDays(1).toString(), '2026-03-01');
      expect(() => LocalDate(2026, 2, 30), throwsArgumentError);
      expect(() => LocalDate.parse('2026-2-1'), throwsFormatException);
      expect(LocalDate(2026, 10, 22).startOfWeek, LocalDate(2026, 10, 19));
    });
  });
}
