import { useQueryClient } from '@tanstack/react-query';
import { ArchiveRestore } from 'lucide-react';
import { useRef, useState } from 'react';
import type { AccountExport } from '@forge/domain';
import { importAccount } from '../../api/accountQueries.ts';
import { ApiError, NetworkError } from '../../api/http.ts';
import { checkExportText, countRows, MAX_IMPORT_BYTES } from '../../lib/accountFiles.ts';
import { useI18n } from '../../i18n/index.tsx';
import { Dialog, Spinner } from '../../ui/components.tsx';
import { useToast } from '../../ui/toast.tsx';
import '../../styles/account.css';

/** Onboarding shortcut: restore a JSON export instead of starting from scratch. */
export function RestoreEntry() {
  const { t, locale } = useI18n();
  const qc = useQueryClient();
  const toast = useToast();
  const input = useRef<HTMLInputElement>(null);
  const [pending, setPending] = useState<AccountExport | null>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const pick = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    e.target.value = '';
    if (!file) return;
    setError(null);
    if (file.size > MAX_IMPORT_BYTES) return setError(t('accountRestoreTooBig'));
    const check = checkExportText(await file.text());
    if (!check.ok) return setError(check.reason === 'not_json' ? t('accountRestoreNotJson') : check.reason === 'version' ? t('accountRestoreVersion') : t('accountRestoreInvalid'));
    setPending(check.data);
  };

  const confirm = async () => {
    if (!pending || busy) return;
    setBusy(true);
    setError(null);
    try {
      await importAccount(pending);
      toast(t('accountRestoreDone'));
      setPending(null);
      // The user now has an athlete: the gate moves to /home.
      await qc.invalidateQueries();
    } catch (err) {
      setPending(null);
      if (err instanceof NetworkError) setError(t('needsConnection'));
      else if (err instanceof ApiError && err.code === 'invalid_export') setError(t('accountRestoreInvalid'));
      else if (err instanceof ApiError && err.code === 'already_imported') setError(t('accountRestoreAlready'));
      else if (err instanceof ApiError && err.code === 'account_not_empty') setError(t('accountRestoreNotEmpty'));
      else if (err instanceof ApiError && err.status === 413) setError(t('accountRestoreTooBig'));
      else setError(t('accountGenericError'));
    } finally {
      setBusy(false);
    }
  };

  const date = pending?.exportedAt ? new Date(pending.exportedAt) : null;
  const dateText = date && !isNaN(date.getTime()) ? new Intl.DateTimeFormat(locale, { dateStyle: 'long' }).format(date) : '—';

  return (
    <div className="stack">
      <input ref={input} type="file" accept=".json,application/json" hidden onChange={(e) => void pick(e)} aria-label={t('accountRestoreFile')} />
      <button type="button" className="btn btn-outlined" onClick={() => input.current?.click()} disabled={busy}>
        <ArchiveRestore size={20} aria-hidden />
        {t('accountRestoreAction')}
      </button>
      <p className="field-error" role="alert" style={{ minHeight: '1.2em' }}>
        {error ?? ''}
      </p>
      <Dialog
        open={pending !== null}
        onClose={() => setPending(null)}
        title={t('accountRestoreConfirmTitle')}
        actions={
          <>
            <button type="button" className="btn btn-text" onClick={() => setPending(null)}>
              {t('actionCancel')}
            </button>
            <button type="button" className="btn btn-filled" disabled={busy} onClick={() => void confirm()}>
              {busy ? <Spinner small /> : null}
              {t('accountRestoreConfirm')}
            </button>
          </>
        }
      >
        {pending ? (
          <p className="muted" style={{ overflowWrap: 'anywhere' }}>
            {t('accountRestoreConfirmBody', { email: pending.email || '—', date: dateText, rows: countRows(pending) })}
          </p>
        ) : null}
      </Dialog>
    </div>
  );
}
