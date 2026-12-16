import 'package:flutter_test/flutter_test.dart';
import 'package:forge/core/database/seed/athletic_prep_program.dart';
import 'package:forge/features/training_programs/domain/periodization.dart';
import 'package:forge/shared/models/enums.dart';

void main() {
  final program = buildAthleticPrepProgram();
  WeekRule week(int n) => program.weeks.firstWhere((w) => w.weekNumber == n);
  const engine = PeriodizationEngine();

  const squat = PrescriptionTemplate(
    role: PrescriptionRole.primary,
    baseSets: 3,
    baseRepsMin: 6,
    baseRepsMax: 8,
    restSeconds: 150,
  );
  const rdl = PrescriptionTemplate(
    role: PrescriptionRole.secondary,
    baseSets: 3,
    baseRepsMin: 8,
    baseRepsMax: 8,
  );
  const calves = PrescriptionTemplate(
    role: PrescriptionRole.accessory,
    baseSets: 3,
    baseRepsMin: 12,
    baseRepsMax: 15,
  );

  group('PeriodizationEngine', () {
    test('week 1 primary lift uses 2 × 10–12 at RIR 4–5', () {
      final r = engine.resolve(squat, week(1))!;
      expect(r.sets, 2);
      expect(r.optionalExtraSets, 0);
      expect((r.repsMin, r.repsMax), (10, 12));
      expect((r.rirMin, r.rirMax), (4, 5));
      expect(r.restSeconds, 150);
      expect(r.notes, contains(PrescriptionNote.weekRuleApplied));
    });

    test('week 1 never prescribes the template maximum volume', () {
      for (final t in [squat, rdl, calves]) {
        final r = engine.resolve(t, week(1))!;
        expect(r.sets, lessThan(t.baseSets), reason: '${t.role}');
      }
    });

    test('a 3–4 set week prescribes 3 and offers 1 optional set', () {
      final r = engine.resolve(squat, week(7))!;
      expect(r.sets, 3);
      expect(r.optionalExtraSets, 1);
      expect(r.notes, contains(PrescriptionNote.extraSetsIfTolerated));
      expect((r.rirMin, r.rirMax), (2, 2));
    });

    test('phase 3 moves primary lifts to 4–6 reps', () {
      final r = engine.resolve(squat, week(9))!;
      expect((r.repsMin, r.repsMax), (4, 6));
      expect(r.sets, 3);
    });

    test('secondary keeps template reps and never exceeds template sets', () {
      final r = engine.resolve(rdl, week(10))!;
      expect((r.repsMin, r.repsMax), (8, 8));
      expect(r.sets, 3);
      expect(r.optionalExtraSets, 0, reason: 'template target is 3 sets');
      expect(r.notes, contains(PrescriptionNote.templateRepsKept));
    });

    test('accessories are capped by the week and keep their reps', () {
      final r = engine.resolve(calves, week(2))!;
      expect(r.sets, 2);
      expect((r.repsMin, r.repsMax), (12, 15));
      expect(r.notes, contains(PrescriptionNote.setsCappedByWeek));
      expect(engine.resolve(calves, week(5))!.sets, 3);
    });

    test('deload weeks are flagged and reduce volume', () {
      final w7 = engine.resolve(squat, week(7))!;
      final w8 = engine.resolve(squat, week(8))!;
      expect(w8.sets, lessThan(w7.sets));
      expect(w8.rirMin, greaterThan(w7.rirMin!));
      expect(w8.notes, contains(PrescriptionNote.deloadWeek));
    });

    test('week windows include and exclude prescriptions', () {
      const nordic = PrescriptionTemplate(
        role: PrescriptionRole.accessory,
        baseSets: 1,
        baseRepsMin: 3,
        baseRepsMax: 5,
        fromWeek: 5,
        toWeek: 8,
      );
      expect(engine.resolve(nordic, week(4)), isNull);
      expect(engine.resolve(nordic, week(5)), isNotNull);
      expect(engine.resolve(nordic, week(9)), isNull);
    });
  });

  group('Athletic prep seed', () {
    test('has 16 consecutive weeks covered by 4 phases', () {
      expect(program.weeks.map((w) => w.weekNumber),
          List.generate(16, (i) => i + 1));
      for (final w in program.weeks) {
        final phase = program.phases.singleWhere(
            (p) => w.weekNumber >= p.startWeek && w.weekNumber <= p.endWeek);
        expect(phase.number, w.phaseNumber);
      }
    });

    test('RIR ranges are always valid', () {
      for (final w in program.weeks) {
        expect(w.rirMin, lessThanOrEqualTo(w.rirMax));
        expect(w.mainSetsMin, lessThanOrEqualTo(w.mainSetsMax));
        expect(w.mainRepsMin, lessThanOrEqualTo(w.mainRepsMax));
      }
    });
  });
}
