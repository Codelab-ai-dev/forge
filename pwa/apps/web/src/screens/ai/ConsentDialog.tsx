import { ShieldCheck } from 'lucide-react';
import { useI18n } from '../../i18n/index.tsx';
import { Dialog, Spinner } from '../../ui/components.tsx';
import { aiErrorKey } from './errors.ts';

/** Explains what leaves the device before the first generation. */
export function ConsentDialog({ open, busy, error, onAccept, onClose }: { open: boolean; busy: boolean; error: unknown; onAccept: () => void; onClose: () => void }) {
  const { t } = useI18n();
  return (
    <Dialog
      open={open}
      sheet
      onClose={onClose}
      title={t('aiConsentTitle')}
      actions={
        <>
          <button type="button" className="btn btn-text" onClick={onClose}>
            {t('actionCancel')}
          </button>
          <button type="button" className="btn btn-filled" style={{ minHeight: 'var(--touch)' }} disabled={busy} onClick={onAccept}>
            {busy ? <Spinner small /> : <ShieldCheck size={20} aria-hidden />}
            {t('aiConsentAccept')}
          </button>
        </>
      }
    >
      <div className="stack-lg">
        <p>{t('aiConsentBody')}</p>
        <p className="muted body-sm">{t('aiConsentBody2')}</p>
        {error ? (
          <p className="field-error" role="alert">
            {t(aiErrorKey(error))}
          </p>
        ) : null}
      </div>
    </Dialog>
  );
}
