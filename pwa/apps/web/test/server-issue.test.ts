import { describe, expect, it } from 'vitest';
import { createI18n } from '../src/i18n/index.tsx';
import { describeServerIssue } from '../src/screens/programs/serverIssue.ts';

const es = createI18n('es');
const en = createI18n('en');
const tEs = es.t as (k: string, v?: Record<string, string | number>) => string;
const tEn = en.t as (k: string, v?: Record<string, string | number>) => string;

describe('describeServerIssue', () => {
  it('localizes a session exercise problem with its location', () => {
    const issue = { code: 'exerciseSets', params: { session: 2, sessionName: 'Full body B', exercise: 3, max: 20 } };
    expect(describeServerIssue(issue, tEs)).toBe('«Full body B», ejercicio 3: las series deben estar entre 1 y 20.');
    expect(describeServerIssue(issue, tEn)).toBe('“Full body B”, exercise 3: sets must be between 1 and 20.');
  });

  it('prefixes week rules and capitalizes standalone messages', () => {
    expect(describeServerIssue({ code: 'weekRir', params: { week: 4, max: 10 } }, tEs)).toBe(
      'Semana 4: el RIR debe cumplir 0 ≤ mínimo ≤ máximo ≤ 10.',
    );
    expect(describeServerIssue({ code: 'weeksUncovered', params: { from: 11, to: 12 } }, tEs)).toBe(
      'Las semanas 11 a 12 no pertenecen a ninguna fase.',
    );
    expect(describeServerIssue({ code: 'tooManyGoals', params: { max: 20 } }, tEs)).toBe('Programa: demasiados objetivos (máximo 20).');
  });

  it('names an unnamed session by number and covers cardio blocks', () => {
    const issue = { code: 'cardioMinutes', params: { session: 1, sessionName: '', block: 2, max: 1000 } };
    expect(describeServerIssue(issue, tEs)).toBe('«Sesión 1», cardio 2: los minutos deben estar entre 0 y 1000.');
  });

  it('falls back to a generic message for unknown codes', () => {
    expect(describeServerIssue({ code: 'somethingNew', params: {} }, tEs)).toBe(
      'El servidor rechazó el programa. Revisa los datos e inténtalo de nuevo.',
    );
  });
});
