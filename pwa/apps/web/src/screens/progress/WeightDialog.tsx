import { today, type WeightUnit } from '@forge/domain';
import { useState } from 'react';
import { NetworkError } from '../../api/http.ts';
import { useAddWeight } from '../../api/progressQueries.ts';
import { useI18n } from '../../i18n/index.tsx';
import { Dialog, Spinner } from '../../ui/components.tsx';
import { useToast } from '../../ui/toast.tsx';
import { kgToUnit, parseWeightInput, weightRange } from './helpers.ts';
import '../../styles/progress.css';

/** Registers a body weight typed in the athlete's unit; the API always gets kg. */
export function WeightDialog({ open, onClose, unit, initialKg }: { open: boolean; onClose: () => void; unit: WeightUnit; initialKg?: number | null }) {
  return open ? <WeightForm onClose={onClose} unit={unit} initialKg={initialKg ?? null} /> : null;
}

function WeightForm({ onClose, unit, initialKg }: { onClose: () => void; unit: WeightUnit; initialKg: number | null }) {
  const i18n = useI18n();
  const { t } = i18n;
  const toast = useToast();
  const add = useAddWeight();
  const [text, setText] = useState('');
  const [date, setDate] = useState(today());
  const [touched, setTouched] = useState(false);
  const parsed = parseWeightInput(text, unit);
  const [min, max] = weightRange(unit);
  const dateOk = /^\d{4}-\d{2}-\d{2}$/.test(date) && date <= today();
  const valueError = !touched || parsed.ok ? null : parsed.reason === 'empty' ? t('pgWeightErrEmpty') : parsed.reason === 'invalid' ? t('pgWeightErrInvalid') : t('pgWeightErrRange', { min, max, unit });

  const submit = () => {
    setTouched(true);
    if (!parsed.ok || !dateOk) return;
    add.mutate(
      { measuredOn: date, weightKg: parsed.kg },
      {
        onSuccess: () => {
          toast(t('pgWeightSaved'));
          onClose();
        },
      },
    );
  };

  return (
    <Dialog
      open
      sheet
      onClose={onClose}
      title={t('pgWeightAdd')}
      actions={
        <>
          <button type="button" className="btn btn-text" onClick={onClose}>
            {t('actionCancel')}
          </button>
          <button type="submit" form="weight-form" className="btn btn-filled" style={{ minHeight: 'var(--touch)' }} disabled={add.isPending}>
            {add.isPending ? <Spinner small /> : null}
            {t('actionSave')}
          </button>
        </>
      }
    >
      <form
        id="weight-form"
        className="pg-stack"
        noValidate
        onSubmit={(e) => {
          e.preventDefault();
          submit();
        }}
      >
        <div className="field">
          <label htmlFor="weight-value">{t('pgWeightValue', { unit })}</label>
          <input
            id="weight-value"
            className="input"
            inputMode="decimal"
            autoComplete="off"
            lang={i18n.locale}
            autoFocus
            placeholder={initialKg != null ? i18n.number(kgToUnit(initialKg, unit), 1) : undefined}
            value={text}
            aria-invalid={valueError != null}
            aria-describedby="weight-value-help"
            onChange={(e) => {
              setText(e.target.value);
              add.reset();
            }}
            onBlur={() => setTouched(true)}
          />
          <span id="weight-value-help" className={valueError ? 'field-error' : 'help'} role={valueError ? 'alert' : undefined}>
            {valueError ?? t('pgWeightReplace')}
          </span>
        </div>
        <div className="field">
          <label htmlFor="weight-date">{t('pgDate')}</label>
          <input id="weight-date" type="date" className="input" value={date} max={today()} aria-invalid={!dateOk} onChange={(e) => setDate(e.target.value)} />
          {!dateOk ? <span className="field-error">{t('pgWeightDateInvalid')}</span> : null}
        </div>
        {add.isError ? (
          <p className="field-error" role="alert">
            {add.error instanceof NetworkError ? t('needsConnection') : t('saveFailed', { error: add.error instanceof Error ? add.error.message : String(add.error) })}
          </p>
        ) : null}
      </form>
    </Dialog>
  );
}
