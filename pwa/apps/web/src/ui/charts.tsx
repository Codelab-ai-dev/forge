// Dependency-free SVG charts: accessible (role="img", title/desc, data table),
// readable on a 360px dark screen, tap or focus a point to read its value.
import { useId, useState, type KeyboardEvent } from 'react';
import { useI18n } from '../i18n/index.tsx';

// ── Pure helpers (unit-tested) ──────────────────────────────────────────────

export interface Scale {
  min: number;
  max: number;
  ticks: number[];
}

const clean = (v: number) => Number(v.toPrecision(12));

/** Round tick scale covering [min, max]; never degenerate. */
export function niceScale(min: number, max: number, count = 4): Scale {
  if (!Number.isFinite(min) || !Number.isFinite(max)) return { min: 0, max: 1, ticks: [0, 1] };
  if (min > max) [min, max] = [max, min];
  if (min === max) {
    const pad = Math.abs(min) * 0.05 || 1;
    min -= pad;
    max += pad;
  }
  const raw = (max - min) / count;
  const mag = 10 ** Math.floor(Math.log10(raw));
  const step = ([1, 2, 2.5, 5, 10].find((m) => m * mag >= raw) ?? 10) * mag;
  const lo = clean(Math.floor(min / step) * step);
  const hi = clean(Math.ceil(max / step) * step);
  const ticks: number[] = [];
  for (let v = lo; v <= hi + step / 2; v += step) ticks.push(clean(v));
  return { min: lo, max: hi, ticks };
}

/** Linear map of v from [d0, d1] to [r0, r1]; a flat domain maps to the middle. */
export function linear(v: number, d0: number, d1: number, r0: number, r1: number): number {
  if (d1 === d0) return (r0 + r1) / 2;
  return r0 + ((v - d0) / (d1 - d0)) * (r1 - r0);
}

/** Compact number for axes: 1200 → "1,2k". */
export function compact(v: number, locale: string): string {
  return new Intl.NumberFormat(locale, { notation: 'compact', maximumFractionDigits: 1 }).format(v);
}

/** Indexes of labels to print on the x axis (first, last and evenly between), at most [max]. */
export function labelIndexes(n: number, max: number): number[] {
  if (n <= 0) return [];
  if (n <= max) return Array.from({ length: n }, (_, i) => i);
  const out = new Set<number>();
  for (let i = 0; i < max; i++) out.add(Math.round((i * (n - 1)) / (max - 1)));
  return [...out];
}

export interface ChartPoint {
  /** Position on the x axis (e.g. epoch day); points are plotted proportionally. */
  x: number;
  y: number;
  /** Short x label ("12 dic"). */
  xLabel: string;
  /** Full text read on tap and by screen readers ("12 dic: 84,5 kg"). */
  readout: string;
}

const W = 320;
const H = 190;
const PAD = { l: 40, r: 12, t: 12, b: 28 };
const PW = W - PAD.l - PAD.r;
const PH = H - PAD.t - PAD.b;

/** Plot coordinates of the points of a line chart. */
export function linePositions(points: ChartPoint[], scale: Scale): { cx: number; cy: number }[] {
  const x0 = points[0]?.x ?? 0;
  const x1 = points[points.length - 1]?.x ?? 0;
  return points.map((p) => ({
    cx: points.length === 1 ? PAD.l + PW / 2 : linear(p.x, x0, x1, PAD.l, PAD.l + PW),
    cy: linear(p.y, scale.min, scale.max, PAD.t + PH, PAD.t),
  }));
}

// ── Shared pieces ───────────────────────────────────────────────────────────

function DataTable({ headers, rows, caption }: { headers: [string, string]; rows: [string, string][]; caption: string }) {
  const { t } = useI18n();
  return (
    <details className="chart-data">
      <summary>{t('chartShowData')}</summary>
      <table>
        <caption className="sr-only">{caption}</caption>
        <thead>
          <tr>
            <th scope="col">{headers[0]}</th>
            <th scope="col">{headers[1]}</th>
          </tr>
        </thead>
        <tbody>
          {rows.map(([a, b], i) => (
            <tr key={i}>
              <td>{a}</td>
              <td>{b}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </details>
  );
}

function stepKey(e: KeyboardEvent, i: number, n: number, go: (i: number) => void) {
  if (e.key === 'ArrowRight' || e.key === 'ArrowDown') go(Math.min(n - 1, i + 1));
  else if (e.key === 'ArrowLeft' || e.key === 'ArrowUp') go(Math.max(0, i - 1));
  else return;
  e.preventDefault();
}

interface BaseProps {
  /** Accessible name ("Peso corporal"). */
  title: string;
  /** Longer description for screen readers. */
  desc: string;
  /** Axis unit ("kg"). */
  unit: string;
  headers: [string, string];
  formatY: (v: number) => string;
  selected: number;
  onSelect: (i: number) => void;
}

// ── Line chart ──────────────────────────────────────────────────────────────

export function LineChart({ points, title, desc, unit, headers, formatY, selected, onSelect }: BaseProps & { points: ChartPoint[] }) {
  const { locale } = useI18n();
  const id = useId();
  if (points.length === 0) return null;
  const ys = points.map((p) => p.y);
  const scale = niceScale(Math.min(...ys), Math.max(...ys));
  const pos = linePositions(points, scale);
  const sel = Math.min(selected, points.length - 1);
  const path = pos.map((p, i) => `${i === 0 ? 'M' : 'L'}${p.cx.toFixed(1)} ${p.cy.toFixed(1)}`).join(' ');
  const labels = labelIndexes(points.length, 3);
  return (
    <figure className="chart">
      <svg viewBox={`0 0 ${W} ${H}`} role="img" aria-labelledby={`${id}-t ${id}-d`} className="chart-svg">
        <title id={`${id}-t`}>{title}</title>
        <desc id={`${id}-d`}>{desc}</desc>
        <Grid scale={scale} unit={unit} locale={locale} />
        {pos.length > 1 ? <path d={path} className="chart-line" /> : null}
        {labels.map((i) => (
          <text key={i} x={pos[i]!.cx} y={H - 8} className="chart-tick" textAnchor={i === 0 && points.length > 1 ? 'start' : i === points.length - 1 && points.length > 1 ? 'end' : 'middle'}>
            {points[i]!.xLabel}
          </text>
        ))}
        {pos.map((p, i) => (
          <circle key={i} cx={p.cx} cy={p.cy} r={i === sel ? 5 : points.length > 40 ? 0 : 3} className={i === sel ? 'chart-dot sel' : 'chart-dot'} aria-hidden />
        ))}
        {pos.map((p, i) => {
          const left = i === 0 ? p.cx - 12 : (pos[i - 1]!.cx + p.cx) / 2;
          const right = i === pos.length - 1 ? p.cx + 12 : (pos[i + 1]!.cx + p.cx) / 2;
          return (
            <rect
              key={i}
              x={Math.min(left, right)}
              y={PAD.t}
              width={Math.max(Math.abs(right - left), 24)}
              height={PH}
              className="chart-hit"
              tabIndex={0}
              role="button"
              aria-label={points[i]!.readout}
              aria-pressed={i === sel}
              onClick={() => onSelect(i)}
              onFocus={() => onSelect(i)}
              onKeyDown={(e) => stepKey(e, i, points.length, onSelect)}
            />
          );
        })}
      </svg>
      <figcaption className="chart-readout" aria-live="polite">
        <span className="accent">{formatY(points[sel]!.y)}</span> {unit} · {points[sel]!.xLabel}
      </figcaption>
      <DataTable headers={headers} caption={title} rows={points.map((p) => [p.xLabel, `${formatY(p.y)} ${unit}`])} />
    </figure>
  );
}

function Grid({ scale, unit, locale }: { scale: Scale; unit: string; locale: string }) {
  return (
    <g aria-hidden>
      {scale.ticks.map((tick) => {
        const y = linear(tick, scale.min, scale.max, PAD.t + PH, PAD.t);
        return (
          <g key={tick}>
            <line x1={PAD.l} x2={W - PAD.r} y1={y} y2={y} className="chart-grid" />
            <text x={PAD.l - 6} y={y + 4} textAnchor="end" className="chart-tick">
              {compact(tick, locale)}
            </text>
          </g>
        );
      })}
      <text x={PAD.l + 2} y={PAD.t - 3} className="chart-tick chart-unit">
        {unit}
      </text>
    </g>
  );
}

// ── Bar chart ───────────────────────────────────────────────────────────────

export function BarChart({ points, title, desc, unit, headers, formatY, selected, onSelect }: BaseProps & { points: ChartPoint[] }) {
  const { locale } = useI18n();
  const id = useId();
  if (points.length === 0) return null;
  const scale = niceScale(0, Math.max(...points.map((p) => p.y), 1));
  const sel = Math.min(selected, points.length - 1);
  const slot = PW / points.length;
  const bw = Math.min(slot * 0.7, 28);
  const base = PAD.t + PH;
  const labels = labelIndexes(points.length, 4);
  return (
    <figure className="chart">
      <svg viewBox={`0 0 ${W} ${H}`} role="img" aria-labelledby={`${id}-t ${id}-d`} className="chart-svg">
        <title id={`${id}-t`}>{title}</title>
        <desc id={`${id}-d`}>{desc}</desc>
        <Grid scale={scale} unit={unit} locale={locale} />
        {points.map((p, i) => {
          const cx = PAD.l + slot * (i + 0.5);
          const top = linear(p.y, scale.min, scale.max, base, PAD.t);
          return (
            <g key={i}>
              <rect x={cx - bw / 2} y={p.y > 0 ? top : base - 1.5} width={bw} height={p.y > 0 ? base - top : 1.5} rx={2} className={i === sel ? 'chart-bar sel' : 'chart-bar'} aria-hidden />
              <rect
                x={cx - slot / 2}
                y={PAD.t}
                width={slot}
                height={PH + 20}
                className="chart-hit"
                tabIndex={0}
                role="button"
                aria-label={p.readout}
                aria-pressed={i === sel}
                onClick={() => onSelect(i)}
                onFocus={() => onSelect(i)}
                onKeyDown={(e) => stepKey(e, i, points.length, onSelect)}
              />
              {labels.includes(i) ? (
                <text x={cx} y={H - 8} textAnchor="middle" className="chart-tick" aria-hidden>
                  {p.xLabel}
                </text>
              ) : null}
            </g>
          );
        })}
      </svg>
      <figcaption className="chart-readout" aria-live="polite">
        <span className="accent">{formatY(points[sel]!.y)}</span> {unit} · {points[sel]!.xLabel}
      </figcaption>
      <DataTable headers={headers} caption={title} rows={points.map((p) => [p.xLabel, `${formatY(p.y)} ${unit}`])} />
    </figure>
  );
}

// ── Sparkline ───────────────────────────────────────────────────────────────

/** Tiny trend line without axes; needs at least two values to draw. */
export function Sparkline({ values, label }: { values: number[]; label: string }) {
  const [w, h] = [96, 32];
  if (values.length < 2) return null;
  const min = Math.min(...values);
  const max = Math.max(...values);
  const d = values
    .map((v, i) => `${i === 0 ? 'M' : 'L'}${linear(i, 0, values.length - 1, 3, w - 3).toFixed(1)} ${linear(v, min, max, h - 3, 3).toFixed(1)}`)
    .join(' ');
  return (
    <svg viewBox={`0 0 ${w} ${h}`} width={w} height={h} role="img" aria-label={label} className="sparkline">
      <path d={d} className="chart-line" />
    </svg>
  );
}

export function useSelected(length: number): [number, (i: number) => void] {
  const [sel, setSel] = useState<number | null>(null);
  return [sel == null ? Math.max(0, length - 1) : Math.min(sel, Math.max(0, length - 1)), setSel];
}
