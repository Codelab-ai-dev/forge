import { Minus, Plus } from 'lucide-react';
import { useId, useState, type ReactNode } from 'react';
import { useI18n } from '../../i18n/index.tsx';
import { parseIntOrNull, type ValidationIssue } from './editorLogic.ts';

/** Inline validation messages of a field. */
export function Issues({ issues }: { issues?: ValidationIssue[] }) {
  const { t } = useI18n();
  if (!issues?.length) return null;
  return (
    <>
      {issues.map((i) => (
        <span key={i.code + JSON.stringify(i.values ?? {})} className="field-error" role="alert">
          {t(`editorIssue${i.code}` as never, i.values)}
        </span>
      ))}
    </>
  );
}

interface NumFieldProps {
  label: string;
  value: number | null;
  onChange: (v: number | null) => void;
  /** Blank means "none" (null); otherwise a blank entry leaves the value as is. */
  nullable?: boolean;
  min?: number;
  max?: number;
  step?: number;
  /** Show −/+ buttons (touch friendly), otherwise only the numeric keypad. */
  stepper?: boolean;
  issues?: ValidationIssue[];
  suffix?: string;
  /** Report typed values only when the field loses focus (for edits with side effects). */
  deferred?: boolean;
}

/** Whole-number input with the numeric keypad on phones and optional steppers. */
export function NumField({ label, value, onChange, nullable, min = 0, max = 9999, step = 1, stepper, issues, suffix, deferred }: NumFieldProps) {
  const { number } = useI18n();
  const id = useId();
  const [draft, setDraft] = useState<string | null>(null);
  const shown = draft ?? (value == null ? '' : String(value));
  const bump = (dir: -1 | 1) => {
    const base = value ?? (dir > 0 ? min - step : min + step);
    onChange(Math.min(max, Math.max(min, base + dir * step)));
    setDraft(null);
  };
  return (
    <div className="field pe-num">
      <label htmlFor={id}>{label}</label>
      <div className="pe-num-row">
        {stepper ? (
          <button type="button" className="icon-btn tonal" aria-label={`${label} −${number(step)}`} disabled={value != null && value <= min} onClick={() => bump(-1)}>
            <Minus size={18} aria-hidden />
          </button>
        ) : null}
        <input
          id={id}
          className="input tabular"
          inputMode="numeric"
          pattern="[0-9]*"
          autoComplete="off"
          aria-invalid={issues?.length ? true : undefined}
          placeholder={nullable ? '—' : undefined}
          value={shown}
          onFocus={(e) => requestAnimationFrame(() => e.target.select())}
          onChange={(e) => {
            const text = e.target.value;
            setDraft(text);
            if (deferred) return;
            const parsed = parseIntOrNull(text);
            if (parsed === undefined) return;
            if (parsed === null) {
              if (nullable) onChange(null);
              return;
            }
            onChange(parsed);
          }}
          onBlur={() => {
            if (deferred && draft != null) {
              const parsed = parseIntOrNull(draft);
              if (parsed != null) onChange(Math.min(max, Math.max(min, parsed)));
              else if (parsed === null && nullable) onChange(null);
            }
            setDraft(null);
          }}
          onKeyDown={(e) => {
            if (e.key === 'Enter') (e.target as HTMLInputElement).blur();
          }}
        />
        {stepper ? (
          <button type="button" className="icon-btn tonal" aria-label={`${label} +${number(step)}`} disabled={value != null && value >= max} onClick={() => bump(1)}>
            <Plus size={18} aria-hidden />
          </button>
        ) : null}
      </div>
      {suffix ? <span className="help">{suffix}</span> : null}
      <Issues issues={issues} />
    </div>
  );
}

export function TextField({
  label,
  value,
  onChange,
  issues,
  multiline,
  placeholder,
  maxLength,
}: {
  label: string;
  value: string;
  onChange: (v: string) => void;
  issues?: ValidationIssue[];
  multiline?: boolean;
  placeholder?: string;
  maxLength?: number;
}) {
  const id = useId();
  const common = {
    id,
    value,
    placeholder,
    maxLength,
    'aria-invalid': issues?.length ? (true as const) : undefined,
    onChange: (e: { target: { value: string } }) => onChange(e.target.value),
  };
  return (
    <div className="field">
      <label htmlFor={id}>{label}</label>
      {multiline ? <textarea className="textarea" rows={3} {...common} /> : <input className="input" {...common} />}
      <Issues issues={issues} />
    </div>
  );
}

export function SelectField<T extends string | number>({
  label,
  value,
  options,
  onChange,
}: {
  label: string;
  value: T;
  options: { value: T; label: ReactNode }[];
  onChange: (v: T) => void;
}) {
  const id = useId();
  return (
    <div className="field">
      <label htmlFor={id}>{label}</label>
      <select
        id={id}
        className="select"
        value={String(value)}
        onChange={(e) => onChange((typeof value === 'number' ? Number(e.target.value) : e.target.value) as T)}
      >
        {options.map((o) => (
          <option key={String(o.value)} value={String(o.value)}>
            {o.label}
          </option>
        ))}
      </select>
    </div>
  );
}

export function CheckField({ label, checked, onChange }: { label: string; checked: boolean; onChange: (v: boolean) => void }) {
  return (
    <label className="pe-check">
      <input type="checkbox" checked={checked} onChange={(e) => onChange(e.target.checked)} />
      <span>{label}</span>
    </label>
  );
}
