import type { UseQueryResult } from '@tanstack/react-query';
import { ArrowLeft, CloudOff, Minus, Plus, TriangleAlert } from 'lucide-react';
import {
  createContext,
  useContext,
  useEffect,
  useId,
  useRef,
  useState,
  type ComponentType,
  type ReactNode,
} from 'react';
import { useNavigate } from 'react-router';
import { ApiError, NetworkError } from '../api/http.ts';
import { useI18n } from '../i18n/index.tsx';

type Icon = ComponentType<{ size?: number; 'aria-hidden'?: boolean | 'true' }>;

// ── App bar ─────────────────────────────────────────────────────────────────

/**
 * True when a screen is shown inside another screen's frame (the coach's view
 * of an athlete), which already has the page header and tabs: a top-level app
 * bar (no back) is then omitted, and a sub-page's becomes a compact bar.
 */
export const EmbeddedContext = createContext(false);

export function AppBar({ title, back, actions }: { title: ReactNode; back?: boolean | string; actions?: ReactNode }) {
  const { t } = useI18n();
  const navigate = useNavigate();
  const embedded = useContext(EmbeddedContext);
  if (embedded) {
    if (!back) return null;
    return (
      <div className="appbar appbar-embedded">
        <div className="appbar-inner">
          <button
            type="button"
            className="icon-btn"
            aria-label={t('actionBack')}
            onClick={() => (typeof back === 'string' ? navigate(back) : navigate(-1))}
          >
            <ArrowLeft size={22} aria-hidden />
          </button>
          <div className="appbar-title">
            <h2>{title}</h2>
          </div>
          {actions}
        </div>
      </div>
    );
  }
  return (
    <header className="appbar">
      <div className="appbar-inner">
        {back ? (
          <button
            type="button"
            className="icon-btn"
            aria-label={t('actionBack')}
            onClick={() => (typeof back === 'string' ? navigate(back) : window.history.length > 1 ? navigate(-1) : navigate('/home'))}
          >
            <ArrowLeft size={22} aria-hidden />
          </button>
        ) : null}
        <div className="appbar-title">
          <h1>{title}</h1>
        </div>
        {actions}
      </div>
    </header>
  );
}

// ── Cards ───────────────────────────────────────────────────────────────────

export function SectionCard({
  title,
  icon: IconC,
  trailing,
  highlight,
  children,
  labelledBy,
}: {
  title?: ReactNode;
  icon?: Icon;
  trailing?: ReactNode;
  highlight?: boolean;
  children: ReactNode;
  labelledBy?: string;
}) {
  const id = useId();
  return (
    <section className={`card${highlight ? ' highlight' : ''}`} aria-labelledby={title ? (labelledBy ?? id) : undefined}>
      {title || trailing ? (
        <div className="card-head">
          {IconC ? (
            <span className="tone-muted" style={{ display: 'flex' }}>
              <IconC size={18} aria-hidden />
            </span>
          ) : null}
          <h2 className="overline" id={id}>
            {title}
          </h2>
          {trailing}
        </div>
      ) : null}
      {children}
    </section>
  );
}

export function MetricTile({ value, caption }: { value: ReactNode; caption: ReactNode }) {
  return (
    <div>
      <div className="metric-value">{value}</div>
      <div className="metric-caption">{caption}</div>
    </div>
  );
}

export type Tone = 'accent' | 'warning' | 'error' | 'muted';

export function StatusPill({ tone, children }: { tone: Tone; children: ReactNode }) {
  return <span className={`pill tone-${tone}`}>{children}</span>;
}

export function ProgressBar({ value, label, thin }: { value: number; label?: string; thin?: boolean }) {
  const pct = Math.round(Math.min(1, Math.max(0, value)) * 100);
  return (
    <div
      className={`progress${thin ? ' thin' : ''}`}
      role="progressbar"
      aria-valuemin={0}
      aria-valuemax={100}
      aria-valuenow={pct}
      aria-label={label}
    >
      <div style={{ width: `${pct}%` }} />
    </div>
  );
}

// ── States ──────────────────────────────────────────────────────────────────

export function EmptyState({
  icon: IconC,
  title,
  body,
  action,
}: {
  icon: Icon;
  title: ReactNode;
  body?: ReactNode;
  action?: ReactNode;
}) {
  return (
    <div className="empty">
      <IconC size={56} aria-hidden />
      <h2 className="title-md" style={{ fontSize: '1.125rem' }}>
        {title}
      </h2>
      {body ? <p className="muted body-sm">{body}</p> : null}
      {action}
    </div>
  );
}

export function Spinner({ small }: { small?: boolean }) {
  const { t } = useI18n();
  return <div className={`spinner${small ? ' small' : ''}`} role="status" aria-label={t('loading')} />;
}

export function ErrorView({ error, onRetry }: { error: unknown; onRetry?: () => void }) {
  const { t } = useI18n();
  const offline = error instanceof NetworkError;
  const notFound = error instanceof ApiError && error.status === 404;
  return (
    <EmptyState
      icon={offline ? CloudOff : TriangleAlert}
      title={offline ? t('offlineNoData') : notFound ? t('notFound') : t('errorTitle')}
      body={offline || notFound ? undefined : error instanceof Error ? error.message : String(error)}
      action={
        onRetry && !notFound ? (
          <button type="button" className="btn btn-outlined" onClick={onRetry}>
            {t('actionRetry')}
          </button>
        ) : undefined
      }
    />
  );
}

/** Loading, error and data states of a query; cached data wins over errors. */
export function AsyncView<T>({ query, children }: { query: UseQueryResult<T>; children: (data: T) => ReactNode }) {
  if (query.data !== undefined) return <>{children(query.data)}</>;
  if (query.isError) return <ErrorView error={query.error} onRetry={() => void query.refetch()} />;
  if (query.isPending && query.fetchStatus === 'paused') return <ErrorView error={new NetworkError(null)} onRetry={() => void query.refetch()} />;
  return <Spinner />;
}

// ── Inputs ──────────────────────────────────────────────────────────────────

export function Segmented<T extends string>({
  value,
  options,
  onChange,
  label,
}: {
  value: T;
  options: { value: T; label: ReactNode }[];
  onChange: (v: T) => void;
  label: string;
}) {
  return (
    <div className="segmented" role="radiogroup" aria-label={label}>
      {options.map((o) => (
        <button key={o.value} type="button" role="radio" aria-checked={o.value === value} onClick={() => onChange(o.value)}>
          {o.label}
        </button>
      ))}
    </div>
  );
}

/**
 * Big − value + control used to log sets. The value can also be typed.
 * [format] renders the number, [parse] reads what was typed.
 */
export function NumberStepper({
  label,
  value,
  step,
  min = 0,
  max = 9999,
  decimals = 0,
  onChange,
}: {
  label: string;
  value: number;
  step: number;
  min?: number;
  max?: number;
  decimals?: number;
  onChange: (v: number) => void;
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
  return (
    <div className="stepper">
      <label htmlFor={id} className="overline">
        {label}
      </label>
      <div className="row">
        <button
          type="button"
          className="icon-btn tonal"
          aria-label={`${label} −${number(step, decimals)}`}
          disabled={value <= min}
          onClick={() => onChange(clamp(value - step))}
        >
          <Minus size={20} aria-hidden />
        </button>
        <input
          id={id}
          inputMode={decimals > 0 ? 'decimal' : 'numeric'}
          lang={locale}
          value={draft ?? number(value, decimals)}
          onFocus={(e) => {
            setDraft(number(value, decimals));
            requestAnimationFrame(() => e.target.select());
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
        <button
          type="button"
          className="icon-btn tonal"
          aria-label={`${label} +${number(step, decimals)}`}
          disabled={value >= max}
          onClick={() => onChange(clamp(value + step))}
        >
          <Plus size={20} aria-hidden />
        </button>
      </div>
    </div>
  );
}

// ── Dialogs ─────────────────────────────────────────────────────────────────

/** Native modal dialog: focus trap, Escape and backdrop come from the browser. */
export function Dialog({
  open,
  onClose,
  title,
  children,
  actions,
  sheet,
}: {
  open: boolean;
  onClose: () => void;
  title: ReactNode;
  children?: ReactNode;
  actions?: ReactNode;
  sheet?: boolean;
}) {
  const ref = useRef<HTMLDialogElement>(null);
  const titleId = useId();
  // Closing from code (open → false) must not report a user dismissal:
  // another dialog may be opening in its place.
  const closingFromCode = useRef(false);
  useEffect(() => {
    const d = ref.current;
    if (!d) return;
    if (open && !d.open) d.showModal();
    if (!open && d.open) {
      closingFromCode.current = true;
      d.close();
    }
  }, [open]);
  return (
    <dialog
      ref={ref}
      className={sheet ? 'sheet' : 'modal'}
      aria-labelledby={titleId}
      onClose={() => {
        if (closingFromCode.current) closingFromCode.current = false;
        else onClose();
      }}
      onClick={(e) => {
        if (e.target === ref.current) onClose();
      }}
    >
      {open ? (
        <>
          <h2 id={titleId}>{title}</h2>
          {children}
          {actions ? <div className="dialog-actions">{actions}</div> : null}
        </>
      ) : null}
    </dialog>
  );
}

export function ConfirmDialog({
  open,
  title,
  body,
  confirmLabel,
  danger,
  onConfirm,
  onCancel,
}: {
  open: boolean;
  title: ReactNode;
  body: ReactNode;
  confirmLabel: string;
  danger?: boolean;
  onConfirm: () => void;
  onCancel: () => void;
}) {
  const { t } = useI18n();
  return (
    <Dialog
      open={open}
      onClose={onCancel}
      title={title}
      actions={
        <>
          <button type="button" className="btn btn-text" onClick={onCancel}>
            {t('actionCancel')}
          </button>
          <button type="button" className={`btn ${danger ? 'btn-danger' : 'btn-filled'}`} onClick={onConfirm}>
            {confirmLabel}
          </button>
        </>
      }
    >
      <p className="muted">{body}</p>
    </Dialog>
  );
}
