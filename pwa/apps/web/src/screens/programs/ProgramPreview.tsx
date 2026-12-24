import { Rationale } from "../Science.tsx";
import {
  isActiveInWeek,
  resolvePrescription,
  type ProgramDocument,
  type ProgramDto,
  type StartProgramResponse,
  type TemplateDocument,
  type WeekRule,
} from '@forge/domain';
import { Pencil, Play, SearchX, Sparkles, Trash2 } from 'lucide-react';
import { useMemo, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router';
import { ApiError, NetworkError, post } from '../../api/http.ts';
import { useDeleteDraft, useProgramDocument } from '../../api/programQueries.ts';
import { useExercises, useMobility, useProgram } from '../../api/queries.ts';
import { useI18n } from '../../i18n/index.tsx';
import { label } from '../../i18n/labels.ts';
import { AppBar, ConfirmDialog, EmptyState, ErrorView, Spinner, StatusPill } from '../../ui/components.tsx';
import { useToast } from '../../ui/toast.tsx';
import { StartSheet, useProgramAction } from '../Programs.tsx';
import { useWeekdayNames } from './SessionsSection.tsx';
import '../../styles/programs.css';

const range = (a: number | null, b: number | null) => (a == null ? (b == null ? '' : String(b)) : b == null || a === b ? String(a) : `${a}–${b}`);

/** One line per exercise of a week: "3 × 8–10 · RIR 2–3 · 90 s". */
export function prescriptionLine(e: TemplateDocument['exercises'][number], week: WeekRule, t: (k: never, v?: Record<string, string | number>) => string): string | null {
  const tr = t as (k: string, v?: Record<string, string | number>) => string;
  const mobility = e.mobilityExerciseId != null;
  const r = mobility ? (isActiveInWeek(e, week.weekNumber) ? { ...e, sets: e.baseSets, repsMin: e.baseRepsMin, repsMax: e.baseRepsMax, rirMin: null, rirMax: null, optionalExtraSets: 0 } : null) : resolvePrescription(e, week);
  if (!r) return null;
  const amount = r.durationSeconds != null ? `${r.durationSeconds} s` : r.distanceMeters != null ? `${r.distanceMeters} m` : range(r.repsMin, r.repsMax);
  const parts = [amount ? `${r.sets} × ${amount}` : String(r.sets)];
  if (r.perSide) parts[0] += ` ${tr('perSide')}`;
  if (r.optionalExtraSets > 0) parts.push(tr('previewExtraSets', { count: r.optionalExtraSets }));
  if (r.rirMin != null) parts.push(`${tr('rir')} ${range(r.rirMin, r.rirMax)}`);
  if (e.restSeconds != null) parts.push(tr('previewRest', { seconds: e.restSeconds }));
  return parts.join(' · ');
}

/** /programs/:id/preview: how a generated draft looks week by week, before it goes into the calendar. */
export function ProgramPreviewScreen() {
  const { id = '' } = useParams();
  const { t } = useI18n();
  const doc = useProgramDocument(id);
  const program = useProgram(id);
  let body;
  if (doc.data && program.data) body = <Preview id={id} doc={doc.data} program={program.data.program} />;
  else if (doc.isError || program.isError) {
    const err = doc.error ?? program.error;
    body = err instanceof ApiError && err.status === 404 ? <EmptyState icon={SearchX} title={t('notFound')} /> : <ErrorView error={err} onRetry={() => void doc.refetch()} />;
  } else if (program.data === null) body = <EmptyState icon={SearchX} title={t('notFound')} />;
  else body = <Spinner />;
  return (
    <>
      <AppBar title={t('previewTitle')} back={window.history.length > 1 ? true : '/profile/programs'} />
      <main className="page no-nav with-bar pp-page"><Rationale id={id}/>{body}</main>
    </>
  );
}

function Preview({ id, doc, program }: { id: string; doc: ProgramDocument; program: ProgramDto }) {
  const i18n = useI18n();
  const { t } = i18n;
  const navigate = useNavigate();
  const toast = useToast();
  const action = useProgramAction();
  const discard = useDeleteDraft();
  const days = useWeekdayNames();
  const exercises = useExercises();
  const mobility = useMobility();
  const [weekNumber, setWeekNumber] = useState(1);
  const [dialog, setDialog] = useState<'start' | 'discard' | 'regenerate' | null>(null);
  const draft = program.status === 'draft';
  const names = useMemo(() => {
    const m = new Map<string, string>();
    for (const e of exercises.data ?? []) m.set(e.id, e.name);
    for (const e of mobility.data ?? []) m.set(e.id, e.name);
    return m;
  }, [exercises.data, mobility.data]);
  const week = doc.weeks.find((w) => w.weekNumber === weekNumber) ?? doc.weeks[0];
  const phase = week ? doc.phases.find((p) => week.weekNumber >= p.startWeek && week.weekNumber <= p.endWeek) : undefined;
  const sessions = [...doc.templates].sort((a, b) => a.weekday - b.weekday);

  const remove = (then: string) =>
    discard.mutate(id, {
      onSuccess: () => {
        toast(t('previewDiscarded'));
        navigate(then, { replace: true });
      },
      onError: (e) => toast(e instanceof NetworkError ? t('needsConnection') : t('saveFailed', { error: e instanceof Error ? e.message : String(e) })),
    });

  return (
    <>
      <section className="stack-lg">
        <div className="stack">
          <h1 className="headline-sm">{doc.name}</h1>
          <div className="row-wrap">
            <StatusPill tone={draft ? 'muted' : 'accent'}>{label(i18n, 'programStatus', program.status)}</StatusPill>
            <StatusPill tone="accent">{t('weeksCount', { count: doc.durationWeeks })}</StatusPill>
            <StatusPill tone="muted">{t('previewSessionsPerWeek', { count: doc.templates.filter((x) => x.sessionType !== 'rest').length })}</StatusPill>
          </div>
          {doc.description ? <p className="body-sm">{doc.description}</p> : null}
          <p className="muted body-sm">{draft ? t('previewIntro') : t('previewNotDraft')}</p>
        </div>

        <div className="pp-weeks" role="tablist" aria-label={t('previewWeeks')}>
          {doc.weeks.map((w) => (
            <button
              key={w.weekNumber}
              type="button"
              role="tab"
              aria-selected={w.weekNumber === week?.weekNumber}
              aria-label={t('weekNumber', { week: w.weekNumber })}
              className={w.isDeload ? 'deload' : undefined}
              onClick={() => setWeekNumber(w.weekNumber)}
            >
              S{w.weekNumber}
            </button>
          ))}
        </div>

        {week ? (
          <div className="stack" role="tabpanel">
            <div className="row-wrap" style={{ alignItems: 'center' }}>
              <h2 className="title-md">{t('weekNumber', { week: week.weekNumber })}</h2>
              {week.isDeload ? <StatusPill tone="warning">{t('deloadWeek')}</StatusPill> : null}
            </div>
            {phase ? <p className="body-sm muted">{t('phaseLabel', { number: phase.phaseNumber, name: phase.name })}</p> : null}
            {phase && phase.goals.length > 0 ? <p className="body-sm">{phase.goals.join(' · ')}</p> : null}
            <ul className="pp-sessions">
              {sessions.map((s, i) => {
                const rows = s.exercises.flatMap((e, j) => {
                  const line = prescriptionLine(e, week, t as never);
                  return line ? [{ key: j, name: names.get(e.exerciseId ?? e.mobilityExerciseId ?? '') ?? t('editorExerciseUnknown'), line, notes: e.notes }] : [];
                });
                const cardio = s.cardio.filter((c) => week.weekNumber >= c.fromWeek && week.weekNumber <= c.toWeek);
                return (
                  <li key={s.id ?? i} className="card stack">
                    <div className="row" style={{ alignItems: 'baseline', gap: 'var(--space-2)' }}>
                      <span className="pp-day">{days[s.weekday - 1]}</span>
                      <h3 className="title-md grow">{s.name}</h3>
                      {s.estimatedMinutes ? <span className="body-sm muted tabular">{t('previewMinutes', { minutes: s.estimatedMinutes })}</span> : null}
                    </div>
                    <div className="row-wrap">
                      <StatusPill tone={s.sessionType === 'strength' ? 'accent' : 'muted'}>{label(i18n, 'sessionType', s.sessionType)}</StatusPill>
                      {s.focus ? <span className="body-sm muted">{s.focus}</span> : null}
                    </div>
                    {rows.length > 0 ? (
                      <ol className="pp-exercises">
                        {rows.map((r) => (
                          <li key={r.key}>
                            <span className="pp-name">{r.name}</span>
                            <span className="body-sm muted tabular">{r.line}</span>
                            {r.notes ? <span className="body-sm muted">{r.notes}</span> : null}
                          </li>
                        ))}
                      </ol>
                    ) : null}
                    {cardio.map((c, k) => (
                      <p key={k} className="body-sm">
                        <strong>{label(i18n, 'cardioModality', c.modality)}</strong>
                        {c.targetMinutes ? ` · ${t('previewMinutes', { minutes: c.targetMinutes })}` : ''} · {c.description}
                      </p>
                    ))}
                    {rows.length === 0 && cardio.length === 0 ? <p className="body-sm muted">{t('previewNothingThisWeek')}</p> : null}
                    {s.notes ? <p className="body-sm muted">{s.notes}</p> : null}
                  </li>
                );
              })}
            </ul>
          </div>
        ) : null}
        <p className="muted body-sm">{t('prescriptionDisclaimer')}</p>
      </section>

      <div className="action-bar">
        <div className="action-bar-inner row-wrap pp-actions">
          <button type="button" className="btn btn-filled" style={{ minHeight: 'var(--touch)' }} disabled={action.busy} onClick={() => setDialog('start')}>
            <Play size={20} aria-hidden />
            {t('previewStart')}
          </button>
          <Link className="btn btn-tonal" to={`/programs/${id}/edit`}>
            <Pencil size={20} aria-hidden />
            {t('previewEdit')}
          </Link>
          {draft ? (
            <>
              <button type="button" className="btn btn-outlined" disabled={discard.isPending} onClick={() => setDialog('regenerate')}>
                <Sparkles size={20} aria-hidden />
                {t('previewRegenerate')}
              </button>
              <button type="button" className="btn btn-text" disabled={discard.isPending} onClick={() => setDialog('discard')}>
                <Trash2 size={20} aria-hidden />
                {t('previewDiscard')}
              </button>
            </>
          ) : null}
        </div>
      </div>

      <StartSheet
        open={dialog === 'start'}
        title={t('previewStart')}
        busy={action.busy}
        onClose={() => setDialog(null)}
        onConfirm={async (start) => {
          if (await action.run(() => post<StartProgramResponse>(`/api/programs/${id}/start`, { start }), true)) setDialog(null);
        }}
      />
      <ConfirmDialog
        open={dialog === 'discard' || dialog === 'regenerate'}
        title={dialog === 'regenerate' ? t('previewRegenerateTitle') : t('previewDiscardTitle')}
        body={dialog === 'regenerate' ? t('previewRegenerateBody') : t('previewDiscardBody')}
        confirmLabel={dialog === 'regenerate' ? t('previewRegenerate') : t('previewDiscard')}
        danger
        onCancel={() => setDialog(null)}
        onConfirm={() => {
          const then = dialog === 'regenerate' ? '/onboarding/ai' : '/profile/programs';
          setDialog(null);
          remove(then);
        }}
      />
    </>
  );
}
