import type { ValidationIssue } from '@forge/domain';

type T = (key: string, values?: Record<string, string | number>) => string;

/** Codes whose message is completed by a "Week N: " prefix. */
const WEEK_RULES = new Set(['weekSets', 'weekReps', 'weekRir', 'weekAccessoryCap', 'weekCardio', 'notesTooLong']);
const GOAL_RULES = new Set(['tooManyGoals', 'goalTooLong']);

const upperFirst = (s: string) => (s ? s[0]!.toUpperCase() + s.slice(1) : s);

/**
 * Localized text for a server validation issue (invalid_program). Messages are
 * `editorServer<Code>`; the location (session, exercise, cardio block, week,
 * phase) becomes a prefix. Unknown codes fall back to a generic message.
 */
export function describeServerIssue(issue: ValidationIssue, t: T): string {
  const key = `editorServer${upperFirst(issue.code)}`;
  // t() returns the key itself for a message the catalog does not have.
  if (t(key, issue.params ?? {}) === key) return t('editorServerUnknown');
  const p = issue.params ?? {};
  const body = t(key, p);
  let prefix = '';
  if (p.session != null) {
    const name = typeof p.sessionName === 'string' && p.sessionName ? p.sessionName : t('editorServerSessionN', { session: p.session });
    if (p.exercise != null) prefix = t('editorServerAtExercise', { name, exercise: p.exercise });
    else if (p.block != null) prefix = t('editorServerAtBlock', { name, block: p.block });
    else prefix = t('editorServerAtSession', { name });
  } else if (p.week != null && WEEK_RULES.has(issue.code)) {
    prefix = t('editorServerAtWeek', { week: p.week });
  } else if (GOAL_RULES.has(issue.code)) {
    prefix = p.phase != null ? t('editorServerAtPhase', { phase: p.phase }) : t('editorServerAtProgram');
  }
  return prefix ? prefix + body : upperFirst(body);
}
