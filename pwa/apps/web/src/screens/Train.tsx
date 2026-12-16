import { CalendarDays, ChevronLeft, ChevronRight, ChevronRight as Chevron } from 'lucide-react';
import { Link, useSearchParams } from 'react-router';
import { useActiveProgramState } from '../app/programState.ts';
import { useI18n } from '../i18n/index.tsx';
import { AppBar, AsyncView, EmptyState } from '../ui/components.tsx';
import { ScheduledPill, SessionTypeIcon } from '../ui/session.tsx';
import { useAppPath, useReadOnly } from './coach/CoachContext.tsx';

/** Training tab: the program calendar, one week at a time. */
export function TrainScreen() {
  const i18n = useI18n();
  const { t } = i18n;
  const program = useActiveProgramState();
  const path = useAppPath();
  const readOnly = useReadOnly();
  // The selected week lives in the URL so "back" from a session returns to it.
  const [params, setParams] = useSearchParams();

  return (
    <>
      <AppBar title={t('navTrain')} />
      <main className="page">
        <AsyncView query={program}>
          {(state) => {
            if (!state) {
              return (
                <EmptyState
                  icon={CalendarDays}
                  title={t('dashboardNoProgram')}
                  body={t('trainNoProgramHint')}
                  action={
                    readOnly ? undefined : (
                      <Link className="btn btn-outlined" to="/profile/programs">
                        {t('programsTitle')}
                      </Link>
                    )
                  }
                />
              );
            }
            const duration = state.program.durationWeeks;
            const requested = Number(params.get('week'));
            const week = Math.min(duration, Math.max(1, requested || state.progress.currentWeek || 1));
            const sessions = state.week(week);
            const go = (w: number) => setParams({ week: String(w) }, { replace: true });
            return (
              <>
                <div className="row" style={{ gap: 'var(--space-1)' }}>
                  <button type="button" className="icon-btn" aria-label={t('previousWeek')} disabled={week <= 1} onClick={() => go(week - 1)}>
                    <ChevronLeft size={24} aria-hidden />
                  </button>
                  <div className="grow center" aria-live="polite">
                    <h2 className="title">{t('dashboardWeekOf', { week, total: duration })}</h2>
                    {sessions.length > 0 ? (
                      <p className="muted body-sm">
                        {i18n.shortDate(sessions[0].scheduledDate)} – {i18n.shortDate(sessions[sessions.length - 1].scheduledDate)}
                      </p>
                    ) : null}
                  </div>
                  <button type="button" className="icon-btn" aria-label={t('nextWeek')} disabled={week >= duration} onClick={() => go(week + 1)}>
                    <ChevronRight size={24} aria-hidden />
                  </button>
                </div>
                <ul className="stack" style={{ listStyle: 'none', margin: 0, padding: 0 }}>
                  {sessions.map((s) => (
                    <li key={s.id}>
                      <Link className="card row" to={path(`/train/session/${s.id}`)} style={{ display: 'flex' }}>
                        <span className={s.scheduledDate === state.today ? 'accent' : 'muted'} style={{ display: 'flex' }}>
                          <SessionTypeIcon type={s.sessionType} />
                        </span>
                        <span className="grow">
                          <span className="title-md" style={{ display: 'block' }}>
                            {s.nameSnapshot}
                          </span>
                          <span className="muted body-sm">
                            {i18n.shortDate(s.scheduledDate)}
                            {s.scheduledDate === state.today ? ` · ${t('dashboardToday')}` : ''}
                          </span>
                        </span>
                        <ScheduledPill status={s.status} />
                        <Chevron size={18} aria-hidden className="muted" />
                      </Link>
                    </li>
                  ))}
                </ul>
              </>
            );
          }}
        </AsyncView>
      </main>
    </>
  );
}
