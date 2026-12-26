import { CalendarDays, ChevronLeft, ChevronRight } from 'lucide-react';
import { Link, useSearchParams } from 'react-router';
import type { LocalDate, ScheduledWorkoutDto } from '@forge/domain';
import { useActiveProgramState, type ActiveProgramState } from '../app/programState.ts';
import { useI18n } from '../i18n/index.tsx';
import { label } from '../i18n/labels.ts';
import { AppBar, AsyncView, EmptyState } from '../ui/components.tsx';
import { SessionTypeIcon, statusTone } from '../ui/session.tsx';
import { useAppPath, useReadOnly } from './coach/CoachContext.tsx';
import '../styles/train.css';

/** Training tab: the program calendar, one week at a time, as a log sheet. */
export function TrainScreen() {
  const { t } = useI18n();
  const program = useActiveProgramState();
  const readOnly = useReadOnly();
  // The selected week lives in the URL so "back" from a session returns to it.
  const [params, setParams] = useSearchParams();

  return (
    <div className="log">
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
            const go = (w: number) => setParams({ week: String(w) }, { replace: true });
            return <WeekSheet state={state} week={week} go={go} />;
          }}
        </AsyncView>
      </main>
    </div>
  );
}

function WeekSheet({ state, week, go }: { state: ActiveProgramState; week: number; go: (w: number) => void }) {
  const i18n = useI18n();
  const { t } = i18n;
  const duration = state.program.durationWeeks;
  const sessions = state.week(week);
  const phase = state.phases.find((p) => week >= p.startWeek && week <= p.endWeek);
  const training = sessions.filter((s) => s.sessionType !== 'rest');
  const done = training.filter((s) => s.status === 'completed' || s.status === 'partial').length;
  return (
    <>
      <section className="tr-week" aria-labelledby="tr-week-title" aria-live="polite">
        <div className="tr-week-head">
          <div className="grow">
            <h2 id="tr-week-title" className="tr-week-title">
              <span className="log-kicker">{t('trWeek')}</span>
              <span className="log-figure tr-week-n">
                {week}
                <span className="tr-week-of">/{duration}</span>
              </span>
            </h2>
            {phase ? <p className="log-kicker tr-phase">{phase.name}</p> : null}
          </div>
          <div className="tr-week-nav">
            <button type="button" className="icon-btn tr-nav" aria-label={t('previousWeek')} disabled={week <= 1} onClick={() => go(week - 1)}>
              <ChevronLeft size={24} aria-hidden />
            </button>
            <button type="button" className="icon-btn tr-nav" aria-label={t('nextWeek')} disabled={week >= duration} onClick={() => go(week + 1)}>
              <ChevronRight size={24} aria-hidden />
            </button>
          </div>
        </div>
        <p className="tr-week-meta">
          {sessions.length > 0 ? (
            <span>
              {i18n.shortDate(sessions[0].scheduledDate)} – {i18n.shortDate(sessions[sessions.length - 1].scheduledDate)}
            </span>
          ) : null}
          {training.length > 0 ? <strong>{t('trWeekDone', { done, total: training.length })}</strong> : null}
        </p>
        <WeekRuler state={state} week={week} go={go} />
      </section>
      {sessions.length === 0 ? (
        <p className="muted tr-empty">{t('trWeekEmpty')}</p>
      ) : (
        <ol className="tr-sheet">
          {sessions.map((s) => (
            <SessionRow key={s.id} s={s} today={state.today} />
          ))}
        </ol>
      )}
    </>
  );
}

/** Every week of the program as a tick, grouped by phase; a tick jumps to its week. */
function WeekRuler({ state, week, go }: { state: ActiveProgramState; week: number; go: (w: number) => void }) {
  const { t } = useI18n();
  const current = state.progress.currentWeek;
  const phases = [...state.phases].sort((a, b) => a.startWeek - b.startWeek);
  return (
    <nav className="tr-ruler" aria-label={t('trWeeksNav')}>
      {phases.map((ph) => (
        <div key={ph.id} className="tr-ruler-phase" style={{ flexGrow: ph.endWeek - ph.startWeek + 1 }}>
          {Array.from({ length: ph.endWeek - ph.startWeek + 1 }, (_, i) => {
            const w = ph.startWeek + i;
            const cls = [w === week ? 'is-sel' : '', current != null && w < current ? 'past' : '', w === current ? 'now' : '']
              .filter(Boolean)
              .join(' ');
            return (
              <button
                key={w}
                type="button"
                className={cls || undefined}
                aria-label={`${t('dashboardWeekOf', { week: w, total: state.program.durationWeeks })}${w === current ? ` (${t('trCurrentWeek')})` : ''}`}
                aria-current={w === week ? 'page' : undefined}
                onClick={() => go(w)}
              >
                <span aria-hidden />
              </button>
            );
          })}
        </div>
      ))}
    </nav>
  );
}

const weekday = new Map<string, Intl.DateTimeFormat>();
function weekdayShort(locale: string, d: LocalDate): string {
  let f = weekday.get(locale);
  if (!f) weekday.set(locale, (f = new Intl.DateTimeFormat(locale, { weekday: 'short', timeZone: 'UTC' })));
  return f.format(new Date(`${d}T00:00:00Z`)).replace('.', '');
}

function SessionRow({ s, today }: { s: ScheduledWorkoutDto; today: LocalDate }) {
  const i18n = useI18n();
  const { t } = i18n;
  const path = useAppPath();
  const isToday = s.scheduledDate === today;
  return (
    <li className={isToday ? 'is-today' : undefined}>
      <Link className="tr-row" to={path(`/train/session/${s.id}`)} aria-current={isToday ? 'date' : undefined}>
        <span className="tr-date">
          <span className="tr-date-day">{isToday ? t('dashboardToday') : weekdayShort(i18n.locale, s.scheduledDate)}</span>
          <span className="tr-date-n">{Number(s.scheduledDate.slice(8, 10))}</span>
        </span>
        <span className="tr-body">
          <span className="tr-name">{s.nameSnapshot}</span>
          <span className="tr-type">
            <SessionTypeIcon type={s.sessionType} size={14} />
            {label(i18n, 'sessionType', s.sessionType)}
          </span>
        </span>
        <span className={`tr-status tone-${statusTone[s.status]}`}>{label(i18n, 'scheduledStatus', s.status)}</span>
        <ChevronRight size={18} aria-hidden className="tr-chev" />
      </Link>
    </li>
  );
}
