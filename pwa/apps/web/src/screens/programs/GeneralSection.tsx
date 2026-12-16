import type { ProgramDocument } from '@forge/domain';
import { Plus } from 'lucide-react';
import { useState, type Dispatch } from 'react';
import { useI18n } from '../../i18n/index.tsx';
import { ATHLETE_GOAL_KEYS } from '../../i18n/labels.ts';
import { MAX_WEEKS, MIN_WEEKS, type EditorAction, type ValidationIssue } from './editorLogic.ts';
import { NumField, TextField } from './fields.tsx';

type Props = {
  doc: ProgramDocument;
  dispatch: Dispatch<EditorAction>;
  issues: Map<string, ValidationIssue[]>;
};

export function GeneralSection({ doc, dispatch, issues }: Props) {
  const i18n = useI18n();
  const { t } = i18n;
  const [custom, setCustom] = useState('');
  const suggestions = ATHLETE_GOAL_KEYS.map((k) => i18n.t(goalKey(k)));
  const chips = [...suggestions, ...doc.goals.filter((g) => !suggestions.includes(g))];
  const toggle = (g: string) =>
    dispatch({ type: 'general', patch: { goals: doc.goals.includes(g) ? doc.goals.filter((x) => x !== g) : [...doc.goals, g] } });
  const addCustom = () => {
    const g = custom.trim();
    if (g && !doc.goals.includes(g)) dispatch({ type: 'general', patch: { goals: [...doc.goals, g] } });
    setCustom('');
  };
  return (
    <div className="stack-lg">
      <TextField label={t('editorName')} value={doc.name} maxLength={120} onChange={(name) => dispatch({ type: 'general', patch: { name } })} issues={issues.get('general.name')} />
      <TextField
        label={t('editorDescription')}
        value={doc.description ?? ''}
        multiline
        maxLength={2000}
        onChange={(v) => dispatch({ type: 'general', patch: { description: v.trim() === '' ? null : v } })}
      />
      <div className="field">
        <span className="label" id="pe-goals">
          {t('editorGoals')}
        </span>
        <div className="row-wrap" role="group" aria-labelledby="pe-goals">
          {chips.map((g) => (
            <button key={g} type="button" className="chip" aria-pressed={doc.goals.includes(g)} onClick={() => toggle(g)}>
              {g}
            </button>
          ))}
        </div>
        <div className="row">
          <input
            className="input grow"
            value={custom}
            placeholder={t('editorGoalCustom')}
            aria-label={t('editorGoalCustom')}
            maxLength={60}
            onChange={(e) => setCustom(e.target.value)}
            onKeyDown={(e) => {
              if (e.key === 'Enter') {
                e.preventDefault();
                addCustom();
              }
            }}
          />
          <button type="button" className="icon-btn tonal" aria-label={t('editorGoalAdd')} disabled={custom.trim() === ''} onClick={addCustom}>
            <Plus size={20} aria-hidden />
          </button>
        </div>
      </div>
      <NumField
        label={t('editorDuration')}
        value={doc.durationWeeks}
        min={MIN_WEEKS}
        max={MAX_WEEKS}
        stepper
        deferred
        issues={issues.get('general.duration')}
        suffix={t('editorDurationHelp')}
        onChange={(v) => v != null && dispatch({ type: 'duration', weeks: v })}
      />
    </div>
  );
}

function goalKey(k: (typeof ATHLETE_GOAL_KEYS)[number]) {
  return ({ strength: 'goalStrength', hypertrophy: 'goalHypertrophy', performance: 'goalPerformance', soccer: 'goalSoccer' } as const)[k];
}

