import type { RecoveryCheckinInput } from '@forge/domain';
import { RecoveryDecisions, RecoveryStatuses } from '@forge/domain';
import { describe, expect, it } from 'vitest';
import es from '../src/i18n/es.json';
import en from '../src/i18n/en.json';
import {
  ALL_REASONS,
  adviceKey,
  adviceShortKey,
  buildInput,
  cleanLocations,
  decisionKey,
  emptyForm,
  formFromDto,
  hasAnyAnswer,
  knownReasons,
  reasonKey,
  statusKey,
  LOCATION_CHIPS,
} from '../src/screens/recovery/helpers.ts';

describe('recovery form helpers', () => {
  it('needs at least one answer', () => {
    expect(hasAnyAnswer(emptyForm())).toBe(false);
    expect(hasAnyAnswer({ ...emptyForm(), comments: '   ' })).toBe(false);
    expect(hasAnyAnswer({ ...emptyForm(), soreness: 0 })).toBe(true);
    expect(hasAnyAnswer({ ...emptyForm(), jointDiscomfort: true })).toBe(true);
    expect(hasAnyAnswer({ ...emptyForm(), sleepHours: 7.5 })).toBe(true);
  });

  it('builds the request, nulling empty comments', () => {
    expect(buildInput(emptyForm())).toEqual({
      sleepHours: null, sleepQuality: null, energy: null, fatigue: null, soreness: null, stress: null,
      jointDiscomfort: false, discomfortLocations: [], discomfortAltersMovement: false, comments: null,
    });
    expect(buildInput({ ...emptyForm(), energy: 4, comments: ' ok ' })).toMatchObject({ energy: 4, comments: 'ok' });
  });

  it('drops locations and movement flag without joint discomfort', () => {
    const f = { ...emptyForm(), discomfortLocations: ['rodilla'], discomfortAltersMovement: true };
    expect(buildInput(f)).toMatchObject({ discomfortLocations: [], discomfortAltersMovement: false });
    expect(buildInput({ ...f, jointDiscomfort: true })).toMatchObject({ discomfortLocations: ['rodilla'], discomfortAltersMovement: true });
  });

  it('cleans locations', () => {
    expect(cleanLocations([' rodilla ', 'Rodilla', '', 'x'.repeat(50)])).toEqual(['rodilla', 'x'.repeat(40)]);
    expect(cleanLocations(Array.from({ length: 15 }, (_, i) => `z${i}`))).toHaveLength(10);
  });

  it('round-trips a stored check-in into the form', () => {
    const dto: RecoveryCheckinInput = {
      sleepHours: 6.5, sleepQuality: 2, energy: null, fatigue: 4, soreness: 7, stress: null,
      jointDiscomfort: true, discomfortLocations: ['hombro'], discomfortAltersMovement: false, comments: null,
    };
    expect(buildInput(formFromDto(dto))).toEqual(dto);
  });
});

describe('recovery messages', () => {
  const es_ = es as Record<string, string>;
  const en_ = en as Record<string, string>;
  const keys = [
    ...ALL_REASONS.map(reasonKey),
    ...RecoveryStatuses.flatMap((s) => [statusKey(s), adviceKey(s), adviceShortKey(s)]),
    ...RecoveryDecisions.map(decisionKey),
    ...LOCATION_CHIPS.map((c) => c.key),
  ];

  it('covers every reason, status and decision in both languages', () => {
    for (const k of keys) {
      expect(es_[k], k).toBeTruthy();
      expect(en_[k], k).toBeTruthy();
    }
  });

  it('skips unknown reason codes', () => {
    // @ts-expect-error a future server code
    expect(knownReasons({ assessmentReasons: ['lowEnergy', 'brandNew'] })).toEqual(['lowEnergy']);
  });
});
