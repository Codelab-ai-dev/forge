import type { IntervalKind } from './enums.ts';

/**
 * Time arithmetic for live sessions. Persisted instants are the source of
 * truth; everything on screen is recomputed from them and `now`, so timers
 * survive the page being closed or the phone sleeping.
 */

type Instant = Date | string;
const ms = (i: Instant): number => (typeof i === 'string' ? Date.parse(i) : i.getTime());

/** Seconds of activity since [startedAt], excluding paused intervals. */
export function elapsedSeconds(args: {
  startedAt: Instant;
  now: Instant;
  pausedAt?: Instant | null;
  pausedTotalSeconds?: number;
}): number {
  const end = args.pausedAt ?? args.now;
  const seconds = Math.floor((ms(end) - ms(args.startedAt)) / 1000) - (args.pausedTotalSeconds ?? 0);
  return Math.max(0, seconds);
}

/**
 * Remaining rest in whole seconds (rounded up), or null when no rest runs.
 * A paused rest reports its frozen remainder.
 */
export function restRemainingSeconds(args: {
  now: Instant;
  endsAt?: Instant | null;
  pausedRemaining?: number | null;
}): number | null {
  if (args.pausedRemaining != null) return args.pausedRemaining;
  if (args.endsAt == null) return null;
  const left = ms(args.endsAt) - ms(args.now);
  return left <= 0 ? 0 : Math.ceil(left / 1000);
}

/** "1:05", "12:00", "1:02:03". */
export function formatClock(seconds: number): string {
  const s = Math.max(0, Math.trunc(seconds));
  const h = Math.floor(s / 3600);
  const m = Math.floor((s % 3600) / 60);
  const ss = String(s % 60).padStart(2, '0');
  return h > 0 ? `${h}:${String(m).padStart(2, '0')}:${ss}` : `${m}:${ss}`;
}

export interface IntervalStep {
  kind: IntervalKind;
  seconds: number;
  /** 1-based round for work and recovery steps. */
  round?: number;
}

export interface IntervalPosition {
  index: number;
  step: IntervalStep;
  remainingSeconds: number;
}

/**
 * Warm-up, `repeats × (work + recovery)` and cool-down laid out in order,
 * e.g. "6 × (1 min trote + 2 min caminata)" with 5 min on each side.
 */
export class IntervalPlan {
  readonly steps: IntervalStep[];
  readonly rounds: number;

  private constructor(steps: IntervalStep[], rounds: number) {
    this.steps = steps;
    this.rounds = rounds;
  }

  /** Null unless the block prescribes repeats with a work duration. */
  static tryBuild(args: {
    warmupMinutes?: number | null;
    repeats?: number | null;
    workSeconds?: number | null;
    recoverySeconds?: number | null;
    cooldownMinutes?: number | null;
  }): IntervalPlan | null {
    const { warmupMinutes, repeats, workSeconds, recoverySeconds, cooldownMinutes } = args;
    if (repeats == null || repeats < 1 || workSeconds == null) return null;
    const steps: IntervalStep[] = [];
    if ((warmupMinutes ?? 0) > 0) steps.push({ kind: 'warmup', seconds: warmupMinutes! * 60 });
    for (let r = 1; r <= repeats; r++) {
      steps.push({ kind: 'work', seconds: workSeconds, round: r });
      if ((recoverySeconds ?? 0) > 0) steps.push({ kind: 'recovery', seconds: recoverySeconds!, round: r });
    }
    if ((cooldownMinutes ?? 0) > 0) steps.push({ kind: 'cooldown', seconds: cooldownMinutes! * 60 });
    return new IntervalPlan(steps, repeats);
  }

  get totalSeconds(): number {
    return this.steps.reduce((sum, s) => sum + s.seconds, 0);
  }

  /** Step running after [elapsed] seconds; null once the plan is over. */
  at(elapsed: number): IntervalPosition | null {
    let start = 0;
    for (let i = 0; i < this.steps.length; i++) {
      const end = start + this.steps[i].seconds;
      if (elapsed < end) return { index: i, step: this.steps[i], remainingSeconds: end - elapsed };
      start = end;
    }
    return null;
  }
}
