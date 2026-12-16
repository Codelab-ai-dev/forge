import 'package:flutter_test/flutter_test.dart';
import 'package:forge/core/utils/local_date.dart';
import 'package:forge/features/training_programs/domain/schedule.dart';

void main() {
  const generator = ScheduleGenerator();
  const week = [
    TemplateSlot(templateId: 'lowerA', weekday: 1, isLegDemanding: true),
    TemplateSlot(templateId: 'upperA', weekday: 2),
    TemplateSlot(templateId: 'mobility', weekday: 3),
    TemplateSlot(templateId: 'lowerB', weekday: 4, isLegDemanding: true),
    TemplateSlot(templateId: 'upperB', weekday: 5),
    TemplateSlot(templateId: 'conditioning', weekday: 6),
  ];

  group('ScheduleGenerator', () {
    test('Monday start: 16 weeks × 6 sessions on their weekdays', () {
      final start = LocalDate(2026, 11, 2); // Monday
      final slots =
          generator.generate(start: start, durationWeeks: 16, templates: week);
      expect(slots, hasLength(96));
      expect(slots.first.date, start);
      expect(slots.first.templateId, 'lowerA');
      expect(slots.last.date, LocalDate(2027, 2, 20)); // Saturday of week 16
      for (final s in slots) {
        final t = week.firstWhere((t) => t.templateId == s.templateId);
        expect(s.date.weekday, t.weekday);
      }
    });

    test('mid-week start keeps complete weeks and nothing before start', () {
      final start = LocalDate(2026, 10, 22); // Thursday
      final slots =
          generator.generate(start: start, durationWeeks: 16, templates: week);
      expect(slots.every((s) => !s.date.isBefore(start)), isTrue);
      final week1 = slots.where((s) => s.weekNumber == 1).toList();
      expect(week1, hasLength(6));
      expect(week1.first.templateId, 'lowerB');
      expect(week1.first.date, start);
      final last = start.addDays(6);
      expect(week1.every((s) => !s.date.isAfter(last)), isTrue);
    });

    test('crosses month and year boundaries and DST dates', () {
      // 2026-11-01 is the end of DST in the US; calendar dates are unaffected.
      final start = LocalDate(2026, 10, 26);
      final slots =
          generator.generate(start: start, durationWeeks: 2, templates: week);
      expect(slots.map((s) => s.date.toString()), contains('2026-11-02'));
      expect(LocalDate(2026, 12, 31).addDays(1), LocalDate(2027, 1, 1));
    });

    test('weekOf maps dates to program weeks', () {
      final start = LocalDate(2026, 10, 22);
      expect(ScheduleGenerator.weekOf(start, 16, start.addDays(-1)), isNull);
      expect(ScheduleGenerator.weekOf(start, 16, start), 1);
      expect(ScheduleGenerator.weekOf(start, 16, start.addDays(6)), 1);
      expect(ScheduleGenerator.weekOf(start, 16, start.addDays(7)), 2);
      expect(ScheduleGenerator.weekOf(start, 16, start.addDays(111)), 16);
      expect(ScheduleGenerator.weekOf(start, 16, start.addDays(112)), isNull);
    });

    test('templates restricted to a week window', () {
      final slots = generator.generate(
        start: LocalDate(2026, 11, 2),
        durationWeeks: 4,
        templates: const [
          TemplateSlot(templateId: 'late', weekday: 1, fromWeek: 3),
        ],
      );
      expect(slots.map((s) => s.weekNumber), [3, 4]);
    });
  });

  group('LegSpacingValidator', () {
    const validator = LegSpacingValidator();

    test('default layout has no conflicts', () {
      expect(validator.validateWeekly(week), isEmpty);
    });

    test('consecutive leg days conflict, including Sunday → Monday', () {
      expect(
        validator.validateWeekly(const [
          TemplateSlot(templateId: 'a', weekday: 1, isLegDemanding: true),
          TemplateSlot(templateId: 'b', weekday: 2, isLegDemanding: true),
        ]),
        hasLength(1),
      );
      expect(
        validator.validateWeekly(const [
          TemplateSlot(templateId: 'a', weekday: 7, isLegDemanding: true),
          TemplateSlot(templateId: 'b', weekday: 1, isLegDemanding: true),
        ]),
        hasLength(1),
      );
    });

    test('date-level check for rescheduling', () {
      final mon = LocalDate(2026, 11, 2);
      expect(validator.conflictsOnDate(mon, [mon.addDays(1)]), isTrue);
      expect(validator.conflictsOnDate(mon, [mon.addDays(2)]), isFalse);
    });
  });
}
