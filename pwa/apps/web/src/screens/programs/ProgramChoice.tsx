import { addDays, generateSchedule, isLocalDate, isoWeekday, programBlueprints, today, type BlueprintSummaryDto, type LocalDate } from '@forge/domain';
import { CalendarDays, Sparkles, Trophy } from 'lucide-react';
import type { ReactNode } from 'react';
import { useAiConfig } from '../../api/aiQueries.ts';
import { useI18n } from '../../i18n/index.tsx';

export const nextMonday = (d: LocalDate) => (isoWeekday(d) === 1 ? d : addDays(d, 8 - isoWeekday(d)));

export type ProgramPick = { kind: 'blueprint'; key: string } | { kind: 'ai' } | { kind: 'none' };

/** Choice of program (built-in, AI or none) with its start date. Used by onboarding and "redo my plan". */
export function ProgramChoice({
  list,
  pick,
  onPick,
  start,
  onStart,
  none,
}: {
  list: BlueprintSummaryDto[];
  /** null while nothing is chosen. */
  pick: ProgramPick | null;
  onPick: (pick: ProgramPick) => void;
  start: LocalDate;
  onStart: (start: LocalDate) => void;
  /** Texts of the option that does not start a program. */
  none: { title: string; hint: string };
}) {
  const i18n = useI18n();
  const { t } = i18n;
  const aiEnabled = useAiConfig().data?.enabled === true;
  const now = today();
  const program = pick?.kind === 'blueprint' ? list.find((b) => b.key === pick.key) : undefined;
  // Only the bundled blueprints have their sessions locally; others show the start date.
  const bundled = program ? programBlueprints[program.key]?.() : undefined;
  const firstWeek = bundled
    ? generateSchedule({ start, durationWeeks: 1, templates: bundled.templates.map((x) => ({ templateId: x.name, weekday: x.weekday })) })[0]
    : undefined;
  return (
    <>
      <fieldset className="list-card" style={{ border: 0, padding: 0, margin: 0 }}>
        <legend className="sr-only">{t('onboardingProgramTitle')}</legend>
        {list.map((b) => (
          <Option
            key={b.key}
            checked={pick?.kind === 'blueprint' && pick.key === b.key}
            onSelect={() => onPick({ kind: 'blueprint', key: b.key })}
            title={b.name}
            hint={t('programsTemplateSummary', { weeks: b.durationWeeks, days: b.strengthDaysPerWeek })}
          />
        ))}
        {aiEnabled ? (
          <Option
            checked={pick?.kind === 'ai'}
            onSelect={() => onPick({ kind: 'ai' })}
            icon={<Sparkles size={18} aria-hidden />}
            title={t('aiProgramOption')}
            hint={t('aiProgramOptionHint')}
          />
        ) : null}
        <Option checked={pick?.kind === 'none'} onSelect={() => onPick({ kind: 'none' })} title={none.title} hint={none.hint} />
      </fieldset>
      {program ? (
        <>
          <p className="body-sm">{program.description}</p>
          <div className="field">
            <label htmlFor="onboarding-start">{t('onboardingStartDate')}</label>
            <input
              id="onboarding-start"
              type="date"
              className="input"
              value={start}
              min={addDays(now, -28)}
              max={addDays(now, 365)}
              onChange={(e) => isLocalDate(e.target.value) && onStart(e.target.value)}
            />
            <span className="help">{i18n.longDate(start)}</span>
          </div>
          <dl className="list-card" style={{ margin: 0 }}>
            <div className="list-item" style={{ cursor: 'default' }}>
              <CalendarDays size={22} aria-hidden className="muted" />
              <div>
                <dt className="title-md">{t('onboardingFirstSession')}</dt>
                <dd className="muted body-sm" style={{ margin: 0 }}>
                  {firstWeek ? `${firstWeek.templateId} · ${i18n.shortDate(firstWeek.date)}` : i18n.shortDate(start)}
                </dd>
              </div>
            </div>
            <div className="list-item" style={{ cursor: 'default' }}>
              <Trophy size={22} aria-hidden className="muted" />
              <div>
                <dt className="title-md">{t('onboardingEndsOn')}</dt>
                <dd className="muted body-sm" style={{ margin: 0 }}>
                  {i18n.longDate(addDays(start, program.durationWeeks * 7 - 1))}
                </dd>
              </div>
            </div>
          </dl>
        </>
      ) : null}
    </>
  );
}

function Option({ checked, onSelect, icon, title, hint }: { checked: boolean; onSelect: () => void; icon?: ReactNode; title: string; hint: string }) {
  return (
    <label className="radio-card">
      <input type="radio" name="program" checked={checked} onChange={onSelect} />
      <span>
        <span className="title-md" style={icon ? { display: 'flex', alignItems: 'center', gap: 'var(--space-2)' } : { display: 'block' }}>
          {icon}
          {title}
        </span>
        <span className="muted body-sm">{hint}</span>
      </span>
    </label>
  );
}
