import { addDays, isLocalDate, isoWeekday, today, type LocalDate, type ProgramDto, type StartProgramResponse } from '@forge/domain';
import { useQueryClient } from '@tanstack/react-query';
import { Pencil, Play } from 'lucide-react';
import { useState } from 'react';
import { Link, Navigate, useNavigate } from 'react-router';
import { useAiConfig } from '../../api/aiQueries.ts';
import { NetworkError, post } from '../../api/http.ts';
import { useI18n } from '../../i18n/index.tsx';
import { StatusPill, Spinner } from '../../ui/components.tsx';
import { useToast } from '../../ui/toast.tsx';
import { AiProgramForm } from './AiProgramForm.tsx';
import '../../styles/ai.css';

const nextMonday = (d: LocalDate) => (isoWeekday(d) === 1 ? d : addDays(d, 8 - isoWeekday(d)));

/** /onboarding/ai: after the profile is created, the AI builds the first program. */
export function AiProgramScreen() {
  const i18n = useI18n();
  const { t } = i18n;
  const config = useAiConfig();
  const [program, setProgram] = useState<ProgramDto | null>(null);
  if (config.data && !config.data.enabled) return <Navigate to="/home" replace />;
  return (
    <div className="app">
      <main className="page no-nav" style={{ paddingTop: 'max(var(--space-5), env(safe-area-inset-top))' }}>
        <section className="stack-lg">
          <div className="stack">
            <h1 className="headline">{program ? t('aiProgramReady') : t('aiProgramTitle')}</h1>
            {program ? null : <p className="muted">{t('aiProgramIntro')}</p>}
          </div>
          {!config.data ? (
            <Spinner />
          ) : program ? (
            <GeneratedProgram program={program} />
          ) : (
            <AiProgramForm
              submitLabel={t('aiProgramCreate')}
              onCreated={setProgram}
              extraActions={
                <>
                  <Link className="btn btn-outlined" to="/profile/programs">
                    {t('aiProgramBuiltIn')}
                  </Link>
                  <Link className="btn btn-text" to="/home" replace>
                    {t('aiProgramSkip')}
                  </Link>
                </>
              }
            />
          )}
        </section>
      </main>
    </div>
  );
}

/** Summary of the generated draft with start date, start and edit. */
function GeneratedProgram({ program }: { program: ProgramDto }) {
  const i18n = useI18n();
  const { t } = i18n;
  const qc = useQueryClient();
  const navigate = useNavigate();
  const toast = useToast();
  const now = today();
  const [start, setStart] = useState(() => nextMonday(now));
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const min = addDays(now, -28);
  const max = addDays(now, 365);
  const valid = isLocalDate(start) && start >= min && start <= max;

  const begin = async () => {
    setBusy(true);
    setError(null);
    try {
      await post<StartProgramResponse>(`/api/programs/${program.id}/start`, { start });
      await qc.invalidateQueries();
      toast(t('aiProgramStarted'));
      navigate('/home', { replace: true });
    } catch (e) {
      setBusy(false);
      setError(e instanceof NetworkError ? t('needsConnection') : t('saveFailed', { error: e instanceof Error ? e.message : String(e) }));
    }
  };

  return (
    <div className="stack-lg">
      <div className="card ai-program-summary">
        <h2 className="title-md">{program.name}</h2>
        <div className="row-wrap">
          <StatusPill tone="accent">{t('weeksCount', { count: program.durationWeeks })}</StatusPill>
        </div>
        {program.description ? <p className="body-sm">{program.description}</p> : null}
        {program.goals.length > 0 ? <p className="muted body-sm">{t('aiProgramGoals', { goals: program.goals.join(', ') })}</p> : null}
      </div>
      <div className="field">
        <label htmlFor="ai-program-start">{t('aiProgramStartDate')}</label>
        <input id="ai-program-start" type="date" className="input" value={start} min={min} max={max} onChange={(e) => setStart(e.target.value)} />
        <span className="help">{valid ? i18n.longDate(start) : t('validationRange', { min: i18n.shortDate(min), max: i18n.shortDate(max) })}</span>
      </div>
      {error ? (
        <p className="field-error" role="alert">
          {error}
        </p>
      ) : null}
      <div className="row-wrap ai-program-actions">
        <button type="button" className="btn btn-filled" style={{ minHeight: 'var(--touch)' }} disabled={!valid || busy} onClick={() => void begin()}>
          {busy ? <Spinner small /> : <Play size={20} aria-hidden />}
          {t('aiProgramStart')}
        </button>
        <Link className="btn btn-tonal" to={`/programs/${program.id}/edit`}>
          <Pencil size={20} aria-hidden />
          {t('aiProgramEdit')}
        </Link>
      </div>
    </div>
  );
}
