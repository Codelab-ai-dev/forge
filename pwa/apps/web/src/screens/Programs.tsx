import {
  addDays,
  isLocalDate,
  isoWeekday,
  today,
  type LocalDate,
  type ProgramDto,
  type StartProgramResponse,
  type WeekRule,
} from '@forge/domain';
import { useQueryClient } from '@tanstack/react-query';
import { Archive, ChartGantt, ChevronRight, Copy, Pause, Pencil, Play, Plus, RotateCcw, SearchX, Sparkles } from 'lucide-react';
import { useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router';
import { NetworkError, post } from '../api/http.ts';
import { useAiConfig } from '../api/aiQueries.ts';
import { AiProgramForm } from './ai/AiProgramForm.tsx';
import { useArchiveProgram, useBlueprints, useCreateDraft, useDuplicateProgram } from '../api/programQueries.ts';
import { usePrograms, useProgram } from '../api/queries.ts';
import '../styles/programs.css';
import { useI18n } from '../i18n/index.tsx';
import { label } from '../i18n/labels.ts';
import { AppBar, AsyncView, ConfirmDialog, Dialog, EmptyState, SectionCard, Spinner, StatusPill } from '../ui/components.tsx';
import { useToast } from '../ui/toast.tsx';

const nextMonday = (d: LocalDate) => (isoWeekday(d) === 1 ? d : addDays(d, 8 - isoWeekday(d)));

/** Runs a program change (online only) and refreshes everything derived from it. */
export function useProgramAction() {
  const { t, shortDate } = useI18n();
  const qc = useQueryClient();
  const toast = useToast();
  const navigate = useNavigate();
  const [busy, setBusy] = useState(false);
  const run = async (request: () => Promise<StartProgramResponse | ProgramDto>, goHome: boolean) => {
    setBusy(true);
    try {
      const r = await request();
      await qc.invalidateQueries();
      if ('restarted' in r) {
        const date = shortDate(r.program.startDate!);
        toast(r.restarted ? t('programRestarted', { cycle: r.program.cycle, date }) : t('programStarted', { date }));
      } else toast(t('programPaused'));
      if (goHome) navigate('/home');
      return true;
    } catch (e) {
      toast(e instanceof NetworkError ? t('needsConnection') : t('saveFailed', { error: e instanceof Error ? e.message : String(e) }));
      return false;
    } finally {
      setBusy(false);
    }
  };
  return { busy, run };
}

/** Start date picker shared by "use", "activate" and "restart". */
export function StartSheet({
  open,
  title,
  busy,
  onClose,
  onConfirm,
}: {
  open: boolean;
  title: string;
  busy: boolean;
  onClose: () => void;
  onConfirm: (start: LocalDate) => void;
}) {
  const i18n = useI18n();
  const { t } = i18n;
  const now = today();
  const [start, setStart] = useState(() => nextMonday(now));
  const min = addDays(now, -28);
  const max = addDays(now, 365);
  const valid = isLocalDate(start) && start >= min && start <= max;
  return (
    <Dialog
      open={open}
      onClose={onClose}
      title={title}
      sheet
      actions={
        <>
          <button type="button" className="btn btn-text" onClick={onClose}>
            {t('actionCancel')}
          </button>
          <button type="button" className="btn btn-filled" style={{ minHeight: 'var(--touch)' }} disabled={!valid || busy} onClick={() => onConfirm(start)}>
            {busy ? <Spinner small /> : <Play size={20} aria-hidden />}
            {t('programActivate')}
          </button>
        </>
      }
    >
      <div className="stack-lg">
        <p className="muted body-sm">{t('programStartBody')}</p>
        <div className="field">
          <label htmlFor="program-start">{t('programStartTitle')}</label>
          <input id="program-start" type="date" className="input" value={start} min={min} max={max} onChange={(e) => setStart(e.target.value)} />
          <span className="help">{valid ? i18n.longDate(start) : t('validationRange', { min: i18n.shortDate(min), max: i18n.shortDate(max) })}</span>
        </div>
      </div>
    </Dialog>
  );
}

/** Programs the athlete can act on, in display order. */
function groupPrograms(list: ProgramDto[]) {
  return {
    active: list.filter((p) => p.status === 'active'),
    open: list.filter((p) => p.status === 'draft' || p.status === 'paused'),
    completed: list.filter((p) => p.status === 'completed'),
    archived: list.filter((p) => p.status === 'archived'),
  };
}

/** Message for a failed program request (these need a connection). */
function useFailureToast() {
  const { t } = useI18n();
  const toast = useToast();
  return (e: unknown) => toast(e instanceof NetworkError ? t('needsConnection') : t('saveFailed', { error: e instanceof Error ? e.message : String(e) }));
}

function ProgramCard({ p, onActivate, onDuplicate, onArchive }: { p: ProgramDto; onActivate: () => void; onDuplicate: () => void; onArchive: () => void }) {
  const i18n = useI18n();
  const { t } = i18n;
  return (
    <li className="card pe-program">
      <Link className="row" to={`/profile/programs/${p.id}`}>
        <span className="grow">
          <span className="title-md" style={{ display: 'block' }}>
            {p.name}
          </span>
          <span className="muted body-sm">
            {[
              t('weeksCount', { count: p.durationWeeks }),
              p.startDate ? t('startsOn', { date: i18n.shortDate(p.startDate) }) : null,
              p.cycle > 1 ? t('programCycle', { cycle: p.cycle }) : null,
            ]
              .filter(Boolean)
              .join(' · ')}
          </span>
        </span>
        <StatusPill tone={p.status === 'active' ? 'accent' : 'muted'}>{label(i18n, 'programStatus', p.status)}</StatusPill>
        <ChevronRight size={18} aria-hidden className="muted" />
      </Link>
      <div className="row-wrap pe-program-actions">
        <Link className="btn btn-tonal" to={`/programs/${p.id}/edit`}>
          <Pencil size={18} aria-hidden />
          {t('actionEdit')}
        </Link>
        {p.status !== 'active' && p.status !== 'archived' ? (
          <button type="button" className="btn btn-outlined" onClick={onActivate}>
            <Play size={18} aria-hidden />
            {t('programActivate')}
          </button>
        ) : null}
        <button type="button" className="btn btn-outlined" onClick={onDuplicate}>
          <Copy size={18} aria-hidden />
          {t('programsDuplicate')}
        </button>
        {p.status !== 'active' && p.status !== 'archived' ? (
          <button type="button" className="btn btn-text" onClick={onArchive}>
            <Archive size={18} aria-hidden />
            {t('programsArchive')}
          </button>
        ) : null}
      </div>
    </li>
  );
}

function ProgramGroup({ id, title, list, ...handlers }: {
  id: string;
  title: string;
  list: ProgramDto[];
  onActivate: (p: ProgramDto) => void;
  onDuplicate: (p: ProgramDto) => void;
  onArchive: (p: ProgramDto) => void;
}) {
  if (list.length === 0) return null;
  return (
    <section className="stack" aria-labelledby={id}>
      <h2 className="overline" id={id}>
        {title}
      </h2>
      <ul className="stack" style={{ listStyle: 'none', padding: 0, margin: 0 }}>
        {list.map((p) => (
          <ProgramCard key={p.id} p={p} onActivate={() => handlers.onActivate(p)} onDuplicate={() => handlers.onDuplicate(p)} onArchive={() => handlers.onArchive(p)} />
        ))}
      </ul>
    </section>
  );
}

/** Built-in programs: customize (draft + editor) or use right away. */
function TemplatesSheet({ onClose, onUse }: { onClose: () => void; onUse: (key: string) => void }) {
  const { t } = useI18n();
  const blueprints = useBlueprints();
  const create = useCreateDraft();
  const navigate = useNavigate();
  const fail = useFailureToast();
  return (
    <Dialog
      open
      sheet
      onClose={onClose}
      title={t('programsNewTitle')}
      actions={
        <button type="button" className="btn btn-text" onClick={onClose}>
          {t('actionClose')}
        </button>
      }
    >
      <div className="stack-lg">
        <p className="muted body-sm">{t('programsNewBody')}</p>
        {(blueprints.data ?? []).map((b) => (
          <article key={b.key} className="card stack">
            <h3 className="title-md">{b.name}</h3>
            <p className="muted body-sm">{t('programsTemplateSummary', { weeks: b.durationWeeks, days: b.strengthDaysPerWeek })}</p>
            <p className="body-sm">{b.description}</p>
            <div className="row-wrap">
              <button
                type="button"
                className="btn btn-filled"
                disabled={create.isPending}
                onClick={() =>
                  create.mutate(b.key, {
                    onSuccess: (program) => navigate(`/programs/${program.id}/edit`),
                    onError: fail,
                  })
                }
              >
                {create.isPending && create.variables === b.key ? <Spinner small /> : <Pencil size={18} aria-hidden />}
                {t('programsCustomize')}
              </button>
              <button type="button" className="btn btn-tonal" onClick={() => onUse(b.key)}>
                <Play size={18} aria-hidden />
                {t('programUse')}
              </button>
            </div>
          </article>
        ))}
      </div>
    </Dialog>
  );
}

/** Creates a draft with the AI from the profile and opens its preview. */
function AiProgramSheet({ onClose }: { onClose: () => void }) {
  const { t } = useI18n();
  const navigate = useNavigate();
  return (
    <Dialog
      open
      sheet
      onClose={onClose}
      title={t('aiProgramTitle')}
      actions={
        <button type="button" className="btn btn-text" onClick={onClose}>
          {t('actionClose')}
        </button>
      }
    >
      <div className="stack-lg">
        <p className="muted body-sm">{t('aiProgramNewBody')}</p>
        <AiProgramForm submitLabel={t('aiProgramOpenPreview')} onCreated={(program) => navigate(`/programs/${program.id}/preview`)} />
      </div>
    </Dialog>
  );
}

function DuplicateSheet({ program, onClose }: { program: ProgramDto; onClose: () => void }) {
  const { t } = useI18n();
  const toast = useToast();
  const duplicate = useDuplicateProgram();
  const fail = useFailureToast();
  const [name, setName] = useState(() => t('programsCopyName', { name: program.name }));
  const valid = name.trim().length > 0;
  return (
    <Dialog
      open
      sheet
      onClose={onClose}
      title={t('programsDuplicate')}
      actions={
        <>
          <button type="button" className="btn btn-text" onClick={onClose}>
            {t('actionCancel')}
          </button>
          <button
            type="button"
            className="btn btn-filled"
            disabled={!valid || duplicate.isPending}
            onClick={() =>
              duplicate.mutate(
                { id: program.id, name: name.trim() },
                {
                  onSuccess: () => {
                    toast(t('programsDuplicated'));
                    onClose();
                  },
                  onError: fail,
                },
              )
            }
          >
            {duplicate.isPending ? <Spinner small /> : <Copy size={20} aria-hidden />}
            {t('programsDuplicate')}
          </button>
        </>
      }
    >
      <div className="field">
        <label htmlFor="program-copy-name">{t('programsDuplicateName')}</label>
        <input id="program-copy-name" className="input" value={name} maxLength={120} onChange={(e) => setName(e.target.value)} />
        <span className="help">{t('programsDuplicateHelp')}</span>
      </div>
    </Dialog>
  );
}

export function ProgramsScreen() {
  const i18n = useI18n();
  const { t } = i18n;
  const programs = usePrograms();
  const toast = useToast();
  const fail = useFailureToast();
  const archive = useArchiveProgram();
  const [chosen, setChosen] = useState<string | null>(null);
  const [activating, setActivating] = useState<ProgramDto | null>(null);
  const [duplicating, setDuplicating] = useState<ProgramDto | null>(null);
  const [archiving, setArchiving] = useState<ProgramDto | null>(null);
  const [creating, setCreating] = useState(false);
  const [aiOpen, setAiOpen] = useState(false);
  const aiEnabled = useAiConfig().data?.enabled === true;
  const [showArchived, setShowArchived] = useState(false);
  const action = useProgramAction();

  const handlers = { onActivate: setActivating, onDuplicate: setDuplicating, onArchive: setArchiving };
  return (
    <>
      <AppBar title={t('programsTitle')} back="/profile" />
      <main className="page">
        <div className="row-wrap">
          <button type="button" className="btn btn-filled" style={{ minHeight: 'var(--touch)' }} onClick={() => setCreating(true)}>
            <Plus size={20} aria-hidden />
            {t('programsNew')}
          </button>
          {aiEnabled ? (
            <button type="button" className="btn btn-tonal" style={{ minHeight: 'var(--touch)' }} onClick={() => setAiOpen(true)}>
              <Sparkles size={20} aria-hidden />
              {t('aiProgramNew')}
            </button>
          ) : null}
        </div>
        <AsyncView query={programs}>
          {(list) => {
            const g = groupPrograms(list);
            return list.length === 0 ? (
              <EmptyState icon={ChartGantt} title={t('programsEmpty')} body={t('programsEmptyCreate')} />
            ) : (
              <>
                <ProgramGroup id="programs-active" title={t('programsGroupActive')} list={g.active} {...handlers} />
                <ProgramGroup id="programs-open" title={t('programsGroupDrafts')} list={g.open} {...handlers} />
                <ProgramGroup id="programs-completed" title={t('programsGroupCompleted')} list={g.completed} {...handlers} />
                {g.archived.length > 0 ? (
                  <>
                    <div>
                      <button type="button" className="btn btn-text" aria-expanded={showArchived} onClick={() => setShowArchived((v) => !v)}>
                        <Archive size={18} aria-hidden />
                        {showArchived ? t('programsHideArchived') : t('programsShowArchived', { count: g.archived.length })}
                      </button>
                    </div>
                    {showArchived ? <ProgramGroup id="programs-archived" title={t('programsGroupArchived')} list={g.archived} {...handlers} /> : null}
                  </>
                ) : null}
              </>
            );
          }}
        </AsyncView>
      </main>
      {creating ? (
        <TemplatesSheet
          onClose={() => setCreating(false)}
          onUse={(key) => {
            setCreating(false);
            setChosen(key);
          }}
        />
      ) : null}
      {aiOpen ? <AiProgramSheet onClose={() => setAiOpen(false)} /> : null}
      {duplicating ? <DuplicateSheet program={duplicating} onClose={() => setDuplicating(null)} /> : null}
      <StartSheet
        open={chosen != null}
        title={t('programUse')}
        busy={action.busy}
        onClose={() => setChosen(null)}
        onConfirm={async (start) => {
          if (await action.run(() => post<StartProgramResponse>('/api/programs/import', { blueprintKey: chosen, start }), true)) setChosen(null);
        }}
      />
      <StartSheet
        open={activating != null}
        title={t('programActivate')}
        busy={action.busy}
        onClose={() => setActivating(null)}
        onConfirm={async (start) => {
          if (activating && (await action.run(() => post<StartProgramResponse>(`/api/programs/${activating.id}/start`, { start }), true))) setActivating(null);
        }}
      />
      <ConfirmDialog
        open={archiving != null}
        title={t('programsArchive')}
        body={t('programsArchiveBody', { name: archiving?.name ?? '' })}
        confirmLabel={t('programsArchive')}
        danger
        onCancel={() => setArchiving(null)}
        onConfirm={() => {
          const p = archiving;
          setArchiving(null);
          if (p) archive.mutate(p.id, { onSuccess: () => toast(t('programsArchived')), onError: fail });
        }}
      />
    </>
  );
}

const r = (a: number, b: number) => (a === b ? String(a) : `${a}–${b}`);

export function ProgramDetailScreen() {
  const { id = '' } = useParams();
  const i18n = useI18n();
  const { t } = i18n;
  const query = useProgram(id);
  const action = useProgramAction();
  const [dialog, setDialog] = useState<'start' | 'pause' | null>(null);
  const active = query.data?.program.status === 'active';
  return (
    <>
      <AppBar title={t('programTitle')} back />
      <main className="page">
        <AsyncView query={query}>
          {(d) =>
            !d ? (
              <EmptyState icon={SearchX} title={t('notFound')} />
            ) : (
              <>
                <h2 className="headline-sm">{d.program.name}</h2>
                <div className="row-wrap" style={{ alignItems: 'center' }}>
                  <StatusPill tone={active ? 'accent' : 'muted'}>{label(i18n, 'programStatus', d.program.status)}</StatusPill>
                  {d.program.startDate ? <span className="body-sm">{t('startsOn', { date: i18n.shortDate(d.program.startDate) })}</span> : null}
                  {d.program.cycle > 1 ? <span className="body-sm muted">· {t('programCycle', { cycle: d.program.cycle })}</span> : null}
                </div>
                <div className="row-wrap">
                  <button type="button" className={`btn ${active ? 'btn-outlined' : 'btn-filled'}`} style={{ minHeight: 'var(--touch)' }} onClick={() => setDialog('start')}>
                    {active ? <RotateCcw size={20} aria-hidden /> : <Play size={20} aria-hidden />}
                    {active ? t('programRestart') : t('programActivate')}
                  </button>
                  <Link className="btn btn-tonal" to={`/programs/${id}/edit`}>
                    <Pencil size={20} aria-hidden />
                    {t('actionEdit')}
                  </Link>
                  {active ? (
                    <button type="button" className="btn btn-outlined" onClick={() => setDialog('pause')}>
                      <Pause size={20} aria-hidden />
                      {t('programPause')}
                    </button>
                  ) : null}
                </div>
                {d.program.description ? <p className="body-sm">{d.program.description}</p> : null}
                {d.phases.map((phase) => (
                  <SectionCard key={phase.id} title={t('phaseLabel', { number: phase.phaseNumber, name: phase.name })}>
                    <p className="body-sm muted">{t('weeksRange', { from: phase.startWeek, to: phase.endWeek })}</p>
                    <ul style={{ margin: 'var(--space-2) 0 0', paddingLeft: 'var(--space-4)' }}>
                      {phase.goals.map((g) => (
                        <li key={g} className="body-sm">
                          {g}
                        </li>
                      ))}
                    </ul>
                    <hr className="divider" />
                    {d.weeks
                      .filter((w) => w.weekNumber >= phase.startWeek && w.weekNumber <= phase.endWeek)
                      .map((w) => (
                        <WeekRow key={w.weekNumber} rule={w} />
                      ))}
                  </SectionCard>
                ))}
                <p className="muted body-sm">{t('prescriptionDisclaimer')}</p>
              </>
            )
          }
        </AsyncView>
      </main>
      <StartSheet
        open={dialog === 'start'}
        title={active ? t('programRestart') : t('programActivate')}
        busy={action.busy}
        onClose={() => setDialog(null)}
        onConfirm={async (start) => {
          if (await action.run(() => post<StartProgramResponse>(`/api/programs/${id}/start`, { start }), true)) setDialog(null);
        }}
      />
      <ConfirmDialog
        open={dialog === 'pause'}
        title={t('programPause')}
        body={t('programPauseBody')}
        confirmLabel={t('programPause')}
        onConfirm={async () => {
          setDialog(null);
          await action.run(() => post<ProgramDto>(`/api/programs/${id}/pause`), false);
        }}
        onCancel={() => setDialog(null)}
      />
    </>
  );
}

function WeekRow({ rule }: { rule: WeekRule }) {
  const { t } = useI18n();
  return (
    <div className="week-row">
      <span className="wk" aria-label={t('weekNumber', { week: rule.weekNumber })}>
        S{rule.weekNumber}
      </span>
      <div>
        <p className="body-sm tabular">
          {`${r(rule.mainSetsMin, rule.mainSetsMax)} × ${r(rule.mainRepsMin, rule.mainRepsMax)} · ${t('rir')} ${r(rule.rirMin, rule.rirMax)}`}
          {rule.cardioTargetMinutes == null ? '' : ` · ${t('cardio')} ${rule.cardioTargetMinutes} ${t('unitMinutes')}`}
        </p>
        {rule.isDeload ? <p className="body-sm accent">{t('deloadWeek')}</p> : null}
      </div>
    </div>
  );
}
