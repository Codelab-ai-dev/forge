import { useScience } from "../Science.tsx";
import {
  convertToLoadable,
  convertWeight,
  formatClock,
  restRemainingSeconds,
  suggestLoad,
  type LiveExerciseDto,
  type LiveSessionDto,
  type WeightUnit,
  type WorkoutSessionDto,
} from '@forge/domain';
import { Check, ChevronLeft, ChevronRight, Minus, Pause, Play, Plus, SlidersHorizontal, Timer } from 'lucide-react';
import { useEffect, useId, useLayoutEffect, useMemo, useRef, useState, type ReactNode } from 'react';
import { useI18n } from '../../i18n/index.tsx';
import { timerCue, useNow } from '../../lib/timers.ts';
import type { BoundAction } from '../../offline/sessionActions.ts';
import { ProgressBar, Segmented, StatusPill } from '../../ui/components.tsx';
import { completedSets, handOrder, measureOf, neighbour, nextPlanned, range, restAnnounceKey, restOf, usesWeight, type DockMode } from './logic.ts';
import '../../styles/live.css';

type Hand = 'right' | 'left';

export interface SetValues {
  weight: number | null;
  unit: WeightUnit | null;
  reps: number | null;
  durationSeconds: number | null;
  distanceMeters: number | null;
  /** Reps in reserve, when the athlete said. */
  rir: number | null;
}

export const REASON_KEYS = {
  allRepsAtTarget: 'sugReasonAllRepsAtTarget',
  rirAboveTarget: 'sugReasonRirAboveTarget',
  missedReps: 'sugReasonMissedReps',
  deloadWeek: 'sugReasonDeloadWeek',
  noRirRecorded: 'sugReasonNoRirRecorded',
} as const;

// ── Viewport: keyboard inset and dock height ────────────────────────────────

/** Height the on-screen keyboard takes from the layout viewport (0 when closed) and the visible height. */
function useViewportInset() {
  const [state, setState] = useState({ inset: 0, height: 0 });
  useEffect(() => {
    const vv = window.visualViewport;
    if (!vv) return;
    const update = () => {
      const inset = Math.max(0, Math.round(window.innerHeight - vv.height - vv.offsetTop));
      setState((s) => (s.inset === inset && s.height === vv.height ? s : { inset, height: vv.height }));
    };
    update();
    vv.addEventListener('resize', update);
    vv.addEventListener('scroll', update);
    return () => {
      vv.removeEventListener('resize', update);
      vv.removeEventListener('scroll', update);
    };
  }, []);
  return state;
}

// ── Dock ────────────────────────────────────────────────────────────────────

/**
 * Sticky bottom dock with the loop of a strength session: next set of the shown
 * exercise (steppers, RIR, log) or the rest countdown. Everything is reachable
 * with the thumb of the dominant hand; [hand] mirrors the layout.
 */
export function LiveDock({
  live,
  exercise,
  mode,
  hand,
  onLog,
  onSelect,
  act,
}: {
  live: LiveSessionDto;
  exercise: LiveExerciseDto;
  mode: DockMode;
  hand: Hand;
  onLog: (values: SetValues) => void;
  onSelect: (exerciseRowId: string) => void;
  act: (action: BoundAction, nextName?: string) => unknown;
}) {
  const { t } = useI18n();
  const ref = useRef<HTMLElement>(null);
  const vp = useViewportInset();
  const keyboard = vp.inset > 120;
  const [adjusting, setAdjusting] = useState(false);
  const resting = mode === 'resting';

  // Let the page reserve exactly the dock's height so nothing hides behind it.
  useLayoutEffect(() => {
    const el = ref.current;
    if (!el) return;
    const apply = () => document.documentElement.style.setProperty('--live-dock-h', `${el.offsetHeight}px`);
    apply();
    const ro = new ResizeObserver(apply);
    ro.observe(el);
    return () => {
      ro.disconnect();
      document.documentElement.style.removeProperty('--live-dock-h');
    };
  }, []);

  const prev = neighbour(live, exercise.row.id, -1);
  const next = neighbour(live, exercise.row.id, 1);
  const r = exercise.row;
  const total = r.targetSets ?? exercise.sets.length;
  const upcoming = nextPlanned(exercise);
  const kind = measureOf(exercise);
  const volume =
    kind === 'reps' ? range(r.targetRepsMin, r.targetRepsMax) : kind === 'seconds' ? `${exercise.sets[0]?.durationSeconds} s` : `${exercise.sets[0]?.distanceMeters} m`;
  const target = [
    `${volume}${exercise.sets[0]?.perSide ? ` ${t('perSide')}` : ''}`,
    r.targetRirMin != null ? `${t('rir')} ${range(r.targetRirMin, r.targetRirMax)}` : null,
  ]
    .filter(Boolean)
    .join(' · ');

  const navBtn = (to: LiveExerciseDto | null, dir: 'prev' | 'next') => (
    <button
      key={dir}
      type="button"
      className="icon-btn dock-nav"
      aria-label={dir === 'prev' ? t('dockPrev') : t('dockNext')}
      disabled={!to}
      onClick={() => to && onSelect(to.row.id)}
    >
      {(dir === 'prev') === (hand === 'right') ? <ChevronLeft size={24} aria-hidden /> : <ChevronRight size={24} aria-hidden />}
    </button>
  );

  const info = (
    <div key="info" className="dock-info" aria-live="polite" aria-atomic="true">
      <p className="dock-name">{r.nameSnapshot}</p>
      <p className="dock-sub">
        {upcoming ? t('dockSetOf', { n: upcoming.setNumber, total }) : t('dockExtraSet')}
        {target ? ` · ${target}` : ''}
      </p>
    </div>
  );
  // Reading order: previous, info, next (mirrored for left-handed: next on the thumb side stays "forward").
  const header = <div className="dock-head">{handOrder(hand, [navBtn(prev, 'prev'), info, navBtn(next, 'next')])}</div>;

  return (
    <section
      ref={ref}
      className="live-dock"
      data-hand={hand}
      data-mode={mode}
      data-keyboard={keyboard ? 'open' : 'closed'}
      aria-label={t('dockLabel')}
      style={{ ['--live-kb' as string]: `${keyboard ? vp.inset : 0}px`, ['--live-vvh' as string]: vp.height > 0 ? `${vp.height}px` : '100dvh' }}
    >
      <div className="dock-scroll">
        {header}
        {mode === 'done' ? <p className="dock-banner">{t('dockAllDone')}</p> : null}
        {resting ? (
          <>
            <RestView session={live.session} nextName={exercise.row.nameSnapshot} hand={hand} act={act} />
            <button
              type="button"
              className="btn btn-tonal dock-adjust"
              aria-expanded={adjusting}
              aria-controls="dock-form"
              onClick={() => setAdjusting((v) => !v)}
            >
              <SlidersHorizontal size={20} aria-hidden />
              {adjusting ? t('dockHideAdjust') : t('dockAdjustNext')}
            </button>
          </>
        ) : null}
        {/* Stays mounted while resting so the typed values survive. */}
        <div id="dock-form" hidden={resting && !adjusting}>
          <LogForm key={exercise.row.id} exercise={exercise} hand={hand} keyboard={keyboard} onLog={onLog} />
        </div>
        {!resting && !keyboard ? (
          <ManualRest seconds={restOf(exercise)} onStart={(s) => act({ type: 'startRest', seconds: s }, exercise.row.nameSnapshot)} />
        ) : null}
      </div>
    </section>
  );
}

// ── Log form ────────────────────────────────────────────────────────────────

function LogForm({ exercise: e, hand, keyboard, onLog }: { exercise: LiveExerciseDto; hand: Hand; keyboard: boolean; onLog: (values: SetValues) => void }) {
  const { t, number } = useI18n();
  // Values the athlete changed; null means "use the suggested value".
  const [weight, setWeight] = useState<number | null>(null);
  const [measure, setMeasure] = useState<number | null>(null);
  const [unitChoice, setUnitChoice] = useState<WeightUnit | null>(null);
  const [rir, setRir] = useState<number | null>(null);
  const [applied, setApplied] = useState<string | null>(null);

  const done = completedSets(e);
  const last = done.at(-1);
  const next = nextPlanned(e);
  const kind = measureOf(e);
  const weighted = usesWeight(e);
  const unit: WeightUnit = unitChoice ?? last?.unit ?? e.lastUnit ?? e.sets[0]?.unit ?? 'kg';
  const other: WeightUnit = unit === 'kg' ? 'lb' : 'kg';

  const suggestedWeight = (() => {
    const [w, u] = last?.weight != null ? [last.weight, last.unit] : [e.lastWeight, e.lastUnit ?? unit];
    if (w == null) return 0;
    return u === unit ? w : convertToLoadable(w, u, unit);
  })();
  const suggestedMeasure =
    kind === 'reps'
      ? (next?.targetReps ?? last?.reps ?? e.row.targetRepsMax ?? 10)
      : kind === 'seconds'
        ? (next?.durationSeconds ?? last?.durationSeconds ?? 30)
        : (next?.distanceMeters ?? last?.distanceMeters ?? 20);
  const shownWeight = weight ?? suggestedWeight;
  const shownMeasure = measure ?? suggestedMeasure;
  const pauseIncreases = useScience().data?.decision === "hold";
  const baseSuggestion = useMemo(
    () =>
      weighted && done.length === 0
        ? suggestLoad({
            loadType: e.row.loadType,
            repsMin: e.row.targetRepsMin,
            repsMax: e.row.targetRepsMax,
            rirMin: e.row.targetRirMin,
            rirMax: e.row.targetRirMax,
            isDeloadWeek: e.isDeloadWeek,
            previous: e.previous,
            unit,
          })
        : null,
    [weighted, done.length, e.row, e.isDeloadWeek, e.previous, unit],
  );

  const suggestion = pauseIncreases && baseSuggestion?.kind==="increase" ? null : baseSuggestion;
  const switchUnit = (to: WeightUnit) => {
    if (to === unit) return;
    setUnitChoice(to);
    setWeight(convertToLoadable(shownWeight, unit, to));
  };

  const log = () => {
    onLog({
      weight: weighted ? shownWeight : null,
      unit: weighted ? unit : null,
      reps: kind === 'reps' ? shownMeasure : null,
      durationSeconds: kind === 'seconds' ? shownMeasure : null,
      distanceMeters: kind === 'meters' ? shownMeasure : null,
      rir,
    });
    setWeight(null);
    setMeasure(null);
    setRir(null);
    setApplied(null);
  };

  const lastText = () => {
    const u = e.lastUnit ?? unit;
    const text = `${number(e.lastWeight!, 2)} ${u}`;
    return u === unit ? text : `${text} (${number(convertWeight(e.lastWeight!, u, unit), 1)} ${unit})`;
  };

  return (
    <div className="dock-form">
      {!keyboard && suggestion ? (
        <div className="suggestion">
          <div className="grow">
            <p className="suggestion-title">
              {t('sugLabel', { weight: number(suggestion.weight, 2), unit: suggestion.unit })}{' '}
              <StatusPill tone={suggestion.kind === 'increase' ? 'accent' : suggestion.kind === 'decrease' ? 'warning' : 'muted'}>
                {t(suggestion.kind === 'increase' ? 'sugIncrease' : suggestion.kind === 'decrease' ? 'sugDecrease' : 'sugHold')}
              </StatusPill>
            </p>
            <p className="body-sm muted">
              {suggestion.reasons.length > 0 ? suggestion.reasons.map((c) => t(REASON_KEYS[c])).join(' · ') : t('sugHoldDefault')}
            </p>
          </div>
          <button
            type="button"
            className="btn btn-tonal"
            disabled={shownWeight === suggestion.weight}
            onClick={() => {
              setWeight(suggestion.weight);
              setApplied(t('sugAppliedAnnounce', { weight: number(suggestion.weight, 2), unit: suggestion.unit }));
            }}
          >
            {shownWeight === suggestion.weight ? t('sugApplied') : t('sugApply')}
          </button>
        </div>
      ) : null}
      <p className="live-sr-only" role="status" aria-live="polite">
        {applied}
      </p>

      <div className="dock-steppers">
        {weighted ? (
          <DockStepper
            label={t('fieldWeight', { unit })}
            value={shownWeight}
            step={unit === 'kg' ? 2.5 : 5}
            decimals={2}
            hand={hand}
            onChange={setWeight}
            extra={
              <span className="dock-extra">
                {!keyboard ? (
                  <span className="muted tabular body-sm">
                    = {number(convertWeight(shownWeight, unit, other), 1)} {other}
                  </span>
                ) : null}
                <Segmented<WeightUnit>
                  label={t('fieldWeightUnit')}
                  value={unit}
                  onChange={switchUnit}
                  options={[
                    { value: 'lb', label: 'lb' },
                    { value: 'kg', label: 'kg' },
                  ]}
                />
              </span>
            }
          />
        ) : null}
        <DockStepper
          label={kind === 'reps' ? t('fieldReps') : kind === 'seconds' ? t('fieldSeconds') : t('fieldMeters')}
          value={shownMeasure}
          step={kind === 'reps' ? 1 : 5}
          min={1}
          hand={hand}
          onChange={setMeasure}
        />
      </div>

      {!keyboard ? (
        <>
          {weighted && e.lastWeight != null ? <p className="center muted body-sm">{t('lastTime', { weight: lastText() })}</p> : null}
          <div className="rir-quick dock-rir" role="group" aria-label={t('rirOptTitle')}>
            <span className="overline" aria-hidden>
              {t('rirOptTitle')}
            </span>
            <div className="chips">
              {[0, 1, 2, 3, 4, 5].map((n) => (
                <button
                  key={n}
                  type="button"
                  className="chip"
                  aria-pressed={rir === n}
                  aria-label={n === 5 ? t('rirOptValueMax', { n }) : t('rirOptValue', { n })}
                  onClick={() => setRir(rir === n ? null : n)}
                >
                  {n === 5 ? '5+' : n}
                </button>
              ))}
            </div>
          </div>
        </>
      ) : null}

      <button type="button" className={`btn dock-log ${next ? 'btn-filled' : 'btn-outlined'}`} onClick={log}>
        {next ? <Check size={24} aria-hidden /> : <Plus size={24} aria-hidden />}
        {next ? t('logSet', { n: next.setNumber }) : t('logExtraSet')}
      </button>
    </div>
  );
}

/**
 * Big − value + control (56 px targets). The "+" sits on the dominant-hand side;
 * the DOM order follows the visual order so focus order matches.
 */
function DockStepper({
  label,
  value,
  step,
  min = 0,
  max = 9999,
  decimals = 0,
  hand,
  onChange,
  extra,
}: {
  label: string;
  value: number;
  step: number;
  min?: number;
  max?: number;
  decimals?: number;
  hand: Hand;
  onChange: (v: number) => void;
  extra?: ReactNode;
}) {
  const { number, locale } = useI18n();
  const [draft, setDraft] = useState<string | null>(null);
  const id = useId();
  const clamp = (v: number) => Math.min(max, Math.max(min, Number(v.toFixed(decimals))));
  const commit = () => {
    if (draft == null) return;
    const parsed = Number(draft.replace(',', '.'));
    if (draft.trim() !== '' && Number.isFinite(parsed)) onChange(clamp(parsed));
    setDraft(null);
  };
  const minus = (
    <button
      key="minus"
      type="button"
      className="dock-step"
      aria-label={`${label} −${number(step, decimals)}`}
      disabled={value <= min}
      onClick={() => onChange(clamp(value - step))}
    >
      <Minus size={26} aria-hidden />
    </button>
  );
  const plus = (
    <button
      key="plus"
      type="button"
      className="dock-step dock-step-plus"
      aria-label={`${label} +${number(step, decimals)}`}
      disabled={value >= max}
      onClick={() => onChange(clamp(value + step))}
    >
      <Plus size={26} aria-hidden />
    </button>
  );
  const input = (
    <input
      key="input"
      id={id}
      className="dock-value"
      inputMode={decimals > 0 ? 'decimal' : 'numeric'}
      enterKeyHint="done"
      lang={locale}
      value={draft ?? number(value, decimals)}
      onFocus={(e) => {
        setDraft(number(value, decimals));
        const el = e.target;
        requestAnimationFrame(() => el.select());
      }}
      onChange={(e) => setDraft(e.target.value)}
      onBlur={commit}
      onKeyDown={(e) => {
        if (e.key === 'Enter') (e.target as HTMLInputElement).blur();
        if (e.key === 'Escape') {
          setDraft(null);
          (e.target as HTMLInputElement).blur();
        }
      }}
    />
  );
  return (
    <div className="dock-stepper">
      <div className="dock-stepper-head">
        <label htmlFor={id} className="overline">
          {label}
        </label>
        {extra}
      </div>
      <div className="dock-stepper-row">{handOrder(hand, [minus, input, plus])}</div>
    </div>
  );
}

// ── Rest ────────────────────────────────────────────────────────────────────

/** Countdown between sets, recomputed from the persisted end instant. */
function RestView({
  session,
  nextName,
  hand,
  act,
}: {
  session: WorkoutSessionDto;
  nextName: string;
  hand: Hand;
  act: (a: BoundAction, nextName?: string) => unknown;
}) {
  const { t } = useI18n();
  const now = useNow(250);
  const total = useRef(1);
  const cuedFor = useRef<string | null>(null);
  const skipRef = useRef<HTMLButtonElement>(null);
  const paused = session.restPausedRemainingSeconds != null;
  const remaining = restRemainingSeconds({ now, endsAt: session.restEndsAt, pausedRemaining: session.restPausedRemainingSeconds }) ?? 0;
  if (remaining > total.current) total.current = remaining;
  const over = remaining === 0;

  useEffect(() => {
    if (over && session.restEndsAt && cuedFor.current !== session.restEndsAt) {
      cuedFor.current = session.restEndsAt;
      timerCue();
    }
  }, [over, session.restEndsAt]);

  // The log button vanished: keep keyboard/screen-reader focus inside the dock.
  useEffect(() => {
    const active = document.activeElement;
    if (!active || active === document.body || active.closest('.live-dock')) skipRef.current?.focus({ preventScroll: true });
  }, []);

  // Announce at coarse steps (every 30 s, last 10 s, end), never every second.
  const key = restAnnounceKey(remaining, over, paused);
  const announce = useMemo(
    () => (over ? t('restOver') : t('dockRestAnnounce', { time: formatClock(remaining) })),
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [key, t],
  );

  const adjust = (deltaSeconds: number) => act({ type: 'adjustRest', deltaSeconds }, nextName);
  const controls = over
    ? []
    : [
        <button key="m" type="button" className="dock-step" aria-label="−15 s" onClick={() => adjust(-15)}>
          −15
        </button>,
        <button
          key="p"
          type="button"
          className="dock-step"
          aria-label={paused ? t('actionResume') : t('actionPause')}
          onClick={() => act({ type: 'toggleRestPause' }, nextName)}
        >
          {paused ? <Play size={24} aria-hidden /> : <Pause size={24} aria-hidden />}
        </button>,
        <button key="a" type="button" className="dock-step" aria-label="+15 s" onClick={() => adjust(15)}>
          +15
        </button>,
      ];
  const skip = (
    <button key="s" ref={skipRef} type="button" className="btn btn-filled dock-skip" onClick={() => act({ type: 'clearRest' }, nextName)}>
      {over ? t('actionContinue') : t('restSkip')}
    </button>
  );

  return (
    <div className="dock-rest">
      <p className="live-sr-only" role="status" aria-live="polite">
        {announce}
      </p>
      <div className="dock-rest-top">
        <p className={`dock-rest-title${over ? ' accent' : ''}`}>{over ? t('restOver') : paused ? `${t('restTitle')} · ${t('timerPaused')}` : t('restTitle')}</p>
        <span className={`clock dock-clock${over ? ' accent' : ''}`} role="timer" aria-label={t('restTitle')}>
          {formatClock(remaining)}
        </span>
      </div>
      <ProgressBar thin value={over ? 1 : 1 - remaining / total.current} />
      <div className="dock-rest-controls">{handOrder(hand, [...controls, skip])}</div>
    </div>
  );
}

/** Starts a rest by hand, e.g. between exercises or after a warm-up set. */
function ManualRest({ seconds, onStart }: { seconds: number; onStart: (s: number) => void }) {
  const { t } = useI18n();
  const options = [...new Set([seconds, 60, 90, 120, 180])].sort((a, b) => a - b);
  return (
    <nav className="dock-manual scroll-x" aria-label={t('dockPickSeconds')}>
      <Timer size={22} aria-hidden className="muted" style={{ flex: 'none' }} />
      {options.map((s) => (
        <button key={s} type="button" className="chip" style={{ flex: 'none' }} onClick={() => onStart(s)}>
          {s === seconds ? t('restStart', { time: formatClock(s) }) : formatClock(s)}
        </button>
      ))}
    </nav>
  );
}
