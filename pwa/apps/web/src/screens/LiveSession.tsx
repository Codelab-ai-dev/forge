import {
  convertToLoadable,
  convertWeight,
  elapsedSeconds,
  formatClock,
  type ExerciseDto,
  type LiveExerciseDto,
  type LiveSessionDto,
  type WeightUnit,
  type WorkoutSessionDto,
  type WorkoutSetDto,
} from '@forge/domain';
import { ArrowLeftRight, Check, CircleCheck, Dumbbell, EllipsisVertical, NotebookPen, Repeat, Undo2 } from 'lucide-react';
import { useEffect, useId, useState } from 'react';
import { useNavigate, useParams } from 'react-router';
import { useAlternatives, useExercises, useLive } from '../api/queries.ts';
import { useI18n, type I18n } from '../i18n/index.tsx';
import { useSettings } from '../lib/settings.ts';
import { cancelAlert, scheduleAlert, useNow, useWakeLock } from '../lib/timers.ts';
import { useSessionActions, type BoundAction, type SessionAction } from '../offline/sessionActions.ts';
import { useAiConfig } from '../api/aiQueries.ts';
import { AiSessionPanel } from './ai/AiPanels.tsx';
import { finishedStatus } from '../offline/liveReducer.ts';
import { AppBar, AsyncView, ConfirmDialog, Dialog, EmptyState, Segmented, StatusPill } from '../ui/components.tsx';
import { useToast } from '../ui/toast.tsx';
import { SESSION_NOTE_MAX, SET_NOTE_MAX } from '../offline/liveReducer.ts';
import '../styles/live.css';
import '../styles/session.css';
import { ExerciseGuide } from './live/ExerciseGuide.tsx';
import { LiveDock, type SetValues } from './live/LiveDock.tsx';
import { completedSets, currentExercise, dockExercise, dockMode, isDone, measureOf, nextAfter, nextPlanned, range, restOf, usesWeight } from './live/logic.ts';
import { v7 as uuidv7 } from 'uuid';

/** Reschedules the background rest alert to the state's end instant. */
function syncRestAlert(after: LiveSessionDto | null, i18n: I18n, nextName: string) {
  const endsAt = after?.session.restEndsAt;
  if (endsAt) scheduleAlert('rest', new Date(endsAt), i18n.t('restOver'), i18n.t('restAlertBody', { name: nextName }));
  else cancelAlert('rest');
}

// ── Screen ──────────────────────────────────────────────────────────────────

/** Strength session in progress: log each set and rest between them. */
export function LiveSessionScreen() {
  const { sessionId = '' } = useParams();
  const i18n = useI18n();
  const { t } = i18n;
  const navigate = useNavigate();
  const toast = useToast();
  const dispatch = useSessionActions();
  const query = useLive(sessionId);
  const live = query.data;
  const aiEnabled = useAiConfig().data?.enabled === true;
  const open = live != null && live.session.endedAt == null;
  useWakeLock(open);

  /** Exercise the athlete expanded; null follows the first unfinished one, '' collapses all. */
  const [openId, setOpenId] = useState<string | null>(null);
  const [converter, setConverter] = useState(false);
  const [confirm, setConfirm] = useState<'finish' | 'discard' | null>(null);
  const [menu, setMenu] = useState(false);
  const { handedness } = useSettings();

  const exercises = useExercises();
  const library = exercises.data;
  const nameOf = (id: string | null) => (id ? library?.find((x) => x.id === id)?.name : undefined);
  /** Set whose note is being edited, 'session' for the session note. */
  const [noteTarget, setNoteTarget] = useState<string | 'session' | null>(null);
  /** Row being swapped for another exercise. */
  const [swapRowId, setSwapRowId] = useState<string | null>(null);

  const act = (action: BoundAction, nextName?: string, hint?: ExerciseDto | null) => {
    const after = dispatch({ ...action, sessionId } as SessionAction, hint);
    if (nextName !== undefined) syncRestAlert(after, i18n, nextName);
    return after;
  };

  const finish = () => {
    setConfirm(null);
    cancelAlert('rest');
    const status = live ? finishedStatus(live) : 'partial';
    act({ type: 'finishStrength' });
    toast(status === 'completed' ? t('liveCompleted') : t('livePartial'));
    // With AI on, stay on the finished session so its summary can be generated.
    if (!aiEnabled) navigate(-1);
  };

  const discard = () => {
    setConfirm(null);
    cancelAlert('rest');
    act({ type: 'discard' });
    navigate(-1);
  };

  const shown = live ? dockExercise(live, openId) : null;
  const resting = live != null && (live.session.restEndsAt != null || live.session.restPausedRemainingSeconds != null);
  const mode =
    live && shown
      ? dockMode({ resting, hasNext: nextPlanned(shown) != null, allDone: live.exercises.every(isDone) })
      : null;

  const logSet = (values: SetValues) => {
    if (!live || !shown) return;
    const lastPlanned = shown.sets.filter((s) => s.status === 'planned').length === 1;
    const next = nextAfter(live, shown);
    act(
      {
        type: 'completeSet',
        sessionExerciseId: shown.row.id,
        setId: nextPlanned(shown)?.id ?? null,
        newSetId: uuidv7(),
        ...values,
      },
      next.row.nameSnapshot,
    );
    // Follow the session once this exercise is done.
    if (lastPlanned) setOpenId(null);
  };

  // Bring the exercise the dock works on into view above the dock.
  const shownId = shown?.row.id;
  useEffect(() => {
    if (!shownId) return;
    const reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    document.getElementById(`card-${shownId}`)?.scrollIntoView({ block: 'nearest', behavior: reduce ? 'auto' : 'smooth' });
  }, [shownId]);

  return (
    <div className="log live-log">
      <AppBar
        back
        title={
          live ? (
            <>
              <span style={{ display: 'block', overflow: 'hidden', textOverflow: 'ellipsis' }}>{live.session.nameSnapshot}</span>
              <ElapsedClock session={live.session} />
            </>
          ) : (
            ''
          )
        }
        actions={
          <>
            <button type="button" className="icon-btn" aria-label={t('converterTitle')} onClick={() => setConverter(true)}>
              <ArrowLeftRight size={22} aria-hidden />
            </button>
            {open ? (
              <>
                <button type="button" className="btn btn-text" onClick={() => setConfirm('finish')}>
                  {t('liveFinish')}
                </button>
                <button type="button" className="icon-btn" aria-label={t('actionMore')} aria-haspopup="dialog" onClick={() => setMenu(true)}>
                  <EllipsisVertical size={22} aria-hidden />
                </button>
              </>
            ) : null}
          </>
        }
      />
      <main className={`page no-nav${live && live.exercises.length > 0 && open ? ' live-page' : ''}`}>
        <AsyncView query={query}>
          {(live) => {
            if (live.exercises.length === 0) {
              return <EmptyState icon={Dumbbell} title={t('noDataYet')} body={t('liveEmpty')} />;
            }
            const expandedId = openId ?? currentExercise(live)?.row.id;
            return (
              <ol className="stack" style={{ listStyle: 'none', padding: 0, margin: 0 }}>
                {live.exercises.map((e, i) => (
                  <li key={e.row.id}>
                    <ExerciseCard
                      index={i}
                      exercise={e}
                      editable={open}
                      expanded={e.row.id === expandedId}
                      onToggle={() => setOpenId(e.row.id === expandedId ? '' : e.row.id)}
                      originalName={e.row.substitutedExerciseId ? (nameOf(e.row.substitutedExerciseId) ?? null) : null}
                      onSwap={() => setSwapRowId(e.row.id)}
                      onRestore={() => {
                        const original = library?.find((x) => x.id === e.row.substitutedExerciseId);
                        if (!original) return setSwapRowId(e.row.id);
                        act({ type: 'substituteExercise', sessionExerciseId: e.row.id, exerciseId: original.id }, undefined, original);
                        toast(t('subRestored'));
                      }}
                      onNote={(set) => setNoteTarget(set.id)}
                      onUndo={(set) => act({ type: 'undoSet', setId: set.id })}
                    />
                  </li>
                ))}
              </ol>
            );
          }}
        </AsyncView>
        {live ? (
          <section className="card session-note" style={{ marginTop: 'var(--space-4)' }} aria-label={t('noteSessionLabel')}>
            <div className="grow">
              {live.session.notes ? (
                <>
                  <p className="overline">{t('noteSessionLabel')}</p>
                  <p>{live.session.notes}</p>
                </>
              ) : (
                <p className="muted">{t('noteSessionAdd')}</p>
              )}
            </div>
            <button
              type="button"
              className={`icon-btn${live.session.notes ? ' has-note' : ''}`}
              aria-label={live.session.notes ? t('noteSessionEdit') : t('noteSessionAdd')}
              onClick={() => setNoteTarget('session')}
            >
              <NotebookPen size={22} aria-hidden />
            </button>
          </section>
        ) : null}
        {live && !open && (live.session.status === 'completed' || live.session.status === 'partial') ? (
          <div style={{ marginTop: 'var(--space-4)' }}>
            <AiSessionPanel sessionId={live.session.id} />
          </div>
        ) : null}
        {live && !open ? (
          <p className="center muted" style={{ marginTop: 'var(--space-4)' }}>
            <StatusPill tone={live.session.status === 'completed' ? 'accent' : 'warning'}>
              {live.session.status === 'completed' ? t('liveCompleted') : t('livePartial')}
            </StatusPill>
          </p>
        ) : null}
      </main>

      {live && open && shown && mode ? (
        <LiveDock live={live} exercise={shown} mode={mode} hand={handedness} onLog={logSet} onSelect={setOpenId} act={act} />
      ) : null}

      <NoteEditor
        key={noteTarget ?? 'none'}
        target={noteTarget}
        live={live}
        onClose={() => setNoteTarget(null)}
        onSave={(notes) => {
          if (noteTarget === 'session') act({ type: 'sessionNote', notes });
          else if (noteTarget) act({ type: 'setNote', setId: noteTarget, notes });
          toast(notes ? t('noteSaved') : t('noteDeleted'));
          setNoteTarget(null);
        }}
      />

      <SwapDialog
        row={live?.exercises.find((e) => e.row.id === swapRowId)?.row ?? null}
        library={library}
        libraryFailed={exercises.isError}
        onClose={() => setSwapRowId(null)}
        onPick={(ex, restored) => {
          if (swapRowId) act({ type: 'substituteExercise', sessionExerciseId: swapRowId, exerciseId: ex.id }, undefined, ex);
          toast(restored ? t('subRestored') : t('subDone', { name: ex.name }));
          setSwapRowId(null);
        }}
      />

      <WeightConverter open={converter} onClose={() => setConverter(false)} />

      <Dialog open={menu} onClose={() => setMenu(false)} title={t('actionMore')} sheet>
        <button
          type="button"
          className="btn btn-outlined btn-block"
          onClick={() => {
            setMenu(false);
            setConfirm('discard');
          }}
        >
          {t('liveDiscard')}
        </button>
      </Dialog>

      <ConfirmDialog
        open={confirm === 'finish'}
        title={t('liveFinishTitle')}
        body={
          live
            ? t('liveFinishBody', {
                done: live.exercises.reduce((n, e) => n + completedSets(e).length, 0),
                target: live.exercises.reduce((n, e) => n + (e.row.targetSets ?? e.sets.length), 0),
              })
            : ''
        }
        confirmLabel={t('liveFinish')}
        onConfirm={finish}
        onCancel={() => setConfirm(null)}
      />
      <ConfirmDialog
        open={confirm === 'discard'}
        title={t('liveDiscard')}
        body={t('liveDiscardBody')}
        confirmLabel={t('liveDiscard')}
        danger
        onConfirm={discard}
        onCancel={() => setConfirm(null)}
      />
    </div>
  );
}

function ElapsedClock({ session }: { session: WorkoutSessionDto }) {
  const now = useNow(1000);
  const seconds = elapsedSeconds({
    startedAt: session.startedAt,
    now,
    pausedAt: session.endedAt ?? session.pausedAt,
    pausedTotalSeconds: session.pausedTotalSeconds,
  });
  return (
    <span className="body-sm muted tabular" style={{ display: 'block', fontWeight: 400 }}>
      {formatClock(seconds)}
    </span>
  );
}

// ── Exercise card ───────────────────────────────────────────────────────────

function ExerciseCard({
  index,
  exercise: e,
  expanded,
  editable,
  onToggle,
  onUndo,
  originalName,
  onSwap,
  onRestore,
  onNote,
}: {
  index: number;
  exercise: LiveExerciseDto;
  expanded: boolean;
  editable: boolean;
  onToggle: () => void;
  onUndo: (set: WorkoutSetDto) => void;
  /** Name of the prescribed exercise this row replaces, when known. */
  originalName: string | null;
  onSwap: () => void;
  onRestore: () => void;
  onNote: (set: WorkoutSetDto) => void;
}) {
  const { t, number } = useI18n();
  const done = completedSets(e);
  const next = nextPlanned(e);
  const kind = measureOf(e);
  const weighted = usesWeight(e);

  const r = e.row;
  const volume = kind === 'reps' ? range(r.targetRepsMin, r.targetRepsMax) : kind === 'seconds' ? `${e.sets[0]?.durationSeconds} s` : `${e.sets[0]?.distanceMeters} m`;
  const target = [
    `${r.targetSets ?? e.sets.length} × ${volume}${e.sets[0]?.perSide ? ` ${t('perSide')}` : ''}`,
    r.targetRirMin != null ? `${t('rir')} ${range(r.targetRirMin, r.targetRirMax)}` : null,
    t('restSeconds', { time: formatClock(restOf(e)) }),
  ]
    .filter(Boolean)
    .join(' · ');

  const setText = (s: WorkoutSetDto) => {
    const load = s.weight == null || !weighted ? '' : `${number(s.weight, 2)} ${s.unit} × `;
    if (s.status === 'completed') {
      return kind === 'reps' ? `${load}${s.reps ?? 0}` : kind === 'seconds' ? `${load}${s.durationSeconds ?? 0} s` : `${load}${s.distanceMeters ?? 0} m`;
    }
    return kind === 'reps' ? `× ${s.targetReps ?? ''}` : kind === 'seconds' ? `${s.durationSeconds ?? ''} s` : `${s.distanceMeters ?? ''} m`;
  };

  const finished = isDone(e);
  const bodyId = `exercise-${e.row.id}`;
  return (
    <article id={`card-${e.row.id}`} className={`card flush${expanded ? ' highlight' : ''}`}>
      <button type="button" className="exercise-toggle" aria-expanded={expanded} aria-controls={bodyId} onClick={onToggle}>
        <span className={`badge-num${finished ? ' done' : ''}`} aria-hidden>
          {finished ? <Check size={18} /> : index + 1}
        </span>
        <span className="grow">
          <span className="title-md" style={{ display: 'block' }}>
            {r.nameSnapshot}
          </span>
          {r.substitutedExerciseId ? (
            <span className="replaces">{originalName ? t('subReplaces', { name: originalName }) : t('subReplacesUnknown')}</span>
          ) : null}
          <span className="body-sm muted">{target}</span>
        </span>
        {e.sets.some((x) => x.notes) ? (
          <NotebookPen size={18} className="muted" role="img" aria-label={t('noteHasNotes')} style={{ flex: 'none' }} />
        ) : null}
        <StatusPill tone={finished ? 'accent' : 'muted'}>{t('setsProgress', { done: done.length, total: r.targetSets ?? e.sets.length })}</StatusPill>
      </button>
      {expanded ? (
        <div className="exercise-body" id={bodyId}>
          <div className="exercise-tools">
            <ExerciseGuide exerciseId={r.exerciseId} name={r.nameSnapshot} />
            {editable ? (
              <button type="button" className="chip" disabled={done.length > 0} aria-describedby={done.length > 0 ? `${bodyId}-locked` : undefined} onClick={onSwap}>
                <Repeat size={18} aria-hidden />
                {t('subMenu')}
              </button>
            ) : null}
            {editable && r.substitutedExerciseId && done.length === 0 ? (
              <button type="button" className="chip" onClick={onRestore}>
                <Undo2 size={18} aria-hidden />
                {originalName ? t('subRestore', { name: originalName }) : t('subRestoreUnknown')}
              </button>
            ) : null}
          </div>
          {editable && done.length > 0 ? (
            <p id={`${bodyId}-locked`} className="body-sm muted">
              {t('subLocked')}
            </p>
          ) : null}
          <ul style={{ listStyle: 'none', padding: 0, margin: 0 }}>
            {e.sets.map((s) => {
              const completed = s.status === 'completed';
              const cls = completed ? 'done' : s.id === next?.id ? 'next' : s.status === 'skipped' ? 'skipped pending' : 'pending';
              return (
                <li key={s.id}>
                  <div className={`set-row ${cls}`}>
                    <span className="num">{s.setNumber}</span>
                    <span className="grow">{setText(s)}</span>
                    {completed && s.rir != null ? <span className="set-tag">{t('rirTag', { n: s.rir })}</span> : null}
                    {completed ? <CircleCheck size={20} className="accent" aria-hidden /> : null}
                    <button
                      type="button"
                      className={`icon-btn${s.notes ? ' has-note' : ''}`}
                      aria-label={s.notes ? t('noteSetEdit', { n: s.setNumber }) : t('noteSetAdd', { n: s.setNumber })}
                      onClick={() => onNote(s)}
                    >
                      <NotebookPen size={20} aria-hidden />
                    </button>
                    {completed && editable ? (
                      <button type="button" className="icon-btn" aria-label={t('undoSet', { n: s.setNumber })} onClick={() => onUndo(s)}>
                        <Undo2 size={20} aria-hidden />
                      </button>
                    ) : null}
                  </div>
                  {s.notes ? <p className="set-note-text">{s.notes}</p> : null}
                </li>
              );
            })}
          </ul>
        </div>
      ) : null}
    </article>
  );
}

// ── Notes ───────────────────────────────────────────────────────────────────

/** Dialog to write or clear the note of a set or of the session. */
function NoteEditor({
  target,
  live,
  onClose,
  onSave,
}: {
  target: string | 'session' | null;
  live: LiveSessionDto | undefined;
  onClose: () => void;
  onSave: (notes: string | null) => void;
}) {
  const { t } = useI18n();
  const set = target && target !== 'session' ? live?.exercises.flatMap((e) => e.sets).find((x) => x.id === target) : null;
  const initial = target === 'session' ? (live?.session.notes ?? '') : (set?.notes ?? '');
  const max = target === 'session' ? SESSION_NOTE_MAX : SET_NOTE_MAX;
  return (
    <Dialog
      open={target != null && (target === 'session' || set != null)}
      onClose={onClose}
      title={target === 'session' ? t('noteSessionTitle') : t('noteSetTitle', { n: set?.setNumber ?? '' })}
      sheet
    >
      <NoteForm
        initial={initial}
        max={max}
        placeholder={target === 'session' ? t('noteSessionPlaceholder') : t('noteSetPlaceholder')}
        onCancel={onClose}
        onSave={onSave}
      />
    </Dialog>
  );
}

function NoteForm({
  initial,
  max,
  placeholder,
  onCancel,
  onSave,
}: {
  initial: string;
  max: number;
  placeholder: string;
  onCancel: () => void;
  onSave: (notes: string | null) => void;
}) {
  const { t, number } = useI18n();
  const [text, setText] = useState(initial);
  const id = useId();
  return (
    <>
      <div className="field">
        <label htmlFor={id}>{t('noteField')}</label>
        <textarea
          id={id}
          className="textarea note-textarea"
          autoFocus
          maxLength={max}
          value={text}
          placeholder={placeholder}
          onChange={(e) => setText(e.target.value)}
        />
        <p className="note-count">{t('noteCount', { count: number(text.length), max: number(max) })}</p>
      </div>
      <div className="dialog-actions">
        {initial !== '' ? (
          <button type="button" className="btn btn-text" onClick={() => onSave(null)}>
            {t('noteDelete')}
          </button>
        ) : null}
        <button type="button" className="btn btn-text" onClick={onCancel}>
          {t('actionCancel')}
        </button>
        <button type="button" className="btn btn-filled" onClick={() => onSave(text.trim() === '' ? null : text)}>
          {t('noteSave')}
        </button>
      </div>
    </>
  );
}

// ── Substitution ────────────────────────────────────────────────────────────

const fold = (s: string) => s.normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase();

/** Picks another exercise for a row: seeded alternatives first, then the whole library. */
function SwapDialog({
  row,
  library,
  libraryFailed,
  onClose,
  onPick,
}: {
  row: LiveExerciseDto['row'] | null;
  library: ExerciseDto[] | undefined;
  libraryFailed: boolean;
  onClose: () => void;
  onPick: (exercise: ExerciseDto, restored: boolean) => void;
}) {
  const { t } = useI18n();
  return (
    <Dialog open={row != null} onClose={onClose} title={t('subTitle')} sheet>
      {row ? <SwapBody row={row} library={library} libraryFailed={libraryFailed} onClose={onClose} onPick={onPick} /> : null}
    </Dialog>
  );
}

function SwapBody({
  row,
  library,
  libraryFailed,
  onClose,
  onPick,
}: {
  row: LiveExerciseDto['row'];
  library: ExerciseDto[] | undefined;
  libraryFailed: boolean;
  onClose: () => void;
  onPick: (exercise: ExerciseDto, restored: boolean) => void;
}) {
  const { t } = useI18n();
  const originalId = row.substitutedExerciseId ?? row.exerciseId;
  const alternatives = useAlternatives(originalId);
  const [query, setQuery] = useState('');
  const searchId = useId();

  const original = row.substitutedExerciseId ? library?.find((x) => x.id === row.substitutedExerciseId) : undefined;
  const alts = (alternatives.data ?? []).filter((x) => x.id !== row.exerciseId);
  const altIds = new Set(alts.map((x) => x.id));
  const q = fold(query.trim());
  const all = (library ?? [])
    .filter((x) => x.id !== row.exerciseId && !altIds.has(x.id) && x.id !== original?.id)
    .filter((x) => q === '' || fold(x.name).includes(q))
    .slice(0, 80);
  const shownAlts = alts.filter((x) => q === '' || fold(x.name).includes(q));

  const item = (x: ExerciseDto, restored = false) => (
    <li key={x.id}>
      <button type="button" className="list-item" onClick={() => onPick(x, restored)}>
        <span className="grow">{x.name}</span>
        {restored ? <StatusPill tone="muted">{t('subOriginal')}</StatusPill> : null}
      </button>
    </li>
  );

  return (
    <>
      <p className="body-sm muted">
        {row.nameSnapshot} · {t('subCurrent')}
      </p>
      <div className="field" style={{ marginTop: 'var(--space-3)' }}>
        <label htmlFor={searchId}>{t('subSearch')}</label>
        <input id={searchId} className="input" type="search" autoComplete="off" value={query} onChange={(e) => setQuery(e.target.value)} />
      </div>
      {original && (q === '' || fold(original.name).includes(q)) ? (
        <ul className="pick-list" style={{ marginTop: 'var(--space-3)' }}>
          {item(original, true)}
        </ul>
      ) : null}
      {shownAlts.length > 0 ? (
        <>
          <h3 className="overline pick-section">{t('subAlternatives')}</h3>
          <ul className="pick-list">{shownAlts.map((x) => item(x))}</ul>
        </>
      ) : null}
      <h3 className="overline pick-section">{t('subLibrary')}</h3>
      {libraryFailed && !library ? (
        <p className="muted" role="alert">
          {t('subLoadError')}
        </p>
      ) : all.length === 0 ? (
        <p className="muted" role="status">
          {t('subNoResults')}
        </p>
      ) : (
        <ul className="pick-list">{all.map((x) => item(x))}</ul>
      )}
      <div className="dialog-actions">
        <button type="button" className="btn btn-text" onClick={onClose}>
          {t('actionCancel')}
        </button>
      </div>
    </>
  );
}

// ── Converter ───────────────────────────────────────────────────────────────

/** Quick kg ↔ lb conversion, e.g. for plates or a machine labelled in the other unit. */
export function WeightConverter({ open, onClose }: { open: boolean; onClose: () => void }) {
  const { t, number } = useI18n();
  const [input, setInput] = useState('');
  const [from, setFrom] = useState<WeightUnit>('lb');
  const to: WeightUnit = from === 'kg' ? 'lb' : 'kg';
  const parsed = Number(input.trim().replace(',', '.'));
  const value = input.trim() !== '' && Number.isFinite(parsed) ? parsed : null;
  return (
    <Dialog open={open} onClose={onClose} title={t('converterTitle')} sheet>
      <div className="row" style={{ alignItems: 'flex-end' }}>
        <div className="field grow">
          <label htmlFor="converter-input">{t('converterInput')}</label>
          <input
            id="converter-input"
            className="input"
            inputMode="decimal"
            autoFocus
            value={input}
            onChange={(e) => setInput(e.target.value)}
          />
        </div>
        <Segmented<WeightUnit>
          label={t('fieldWeightUnit')}
          value={from}
          onChange={setFrom}
          options={[
            { value: 'lb', label: 'lb' },
            { value: 'kg', label: 'kg' },
          ]}
        />
      </div>
      <p className="clock accent center" style={{ fontSize: 44, marginTop: 'var(--space-5)' }} aria-live="polite">
        {value == null ? `— ${to}` : `${number(convertWeight(value, from, to), 1)} ${to}`}
      </p>
      {value != null ? (
        <p className="center muted" style={{ marginTop: 'var(--space-2)' }}>
          {t('converterLoadable', { value: `${number(convertToLoadable(value, from, to), 1)} ${to}` })}
        </p>
      ) : null}
      <div className="dialog-actions">
        <button type="button" className="btn btn-text" onClick={onClose}>
          {t('actionClose')}
        </button>
      </div>
    </Dialog>
  );
}
