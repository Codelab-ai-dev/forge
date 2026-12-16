import { useQueryClient } from '@tanstack/react-query';
import { Download, LogOut, Trash2 } from 'lucide-react';
import { useRef, useState } from 'react';
import { useNavigate } from 'react-router';
import { downloadExport, useAuthConfig, useEndSession } from '../../api/accountQueries.ts';
import { ApiError, NetworkError, post } from '../../api/http.ts';
import { keys, useMe } from '../../api/queries.ts';
import { useI18n } from '../../i18n/index.tsx';
import { queue } from '../../offline/queue.ts';
import { ConfirmDialog, Dialog, SectionCard, Spinner, StatusPill } from '../../ui/components.tsx';
import { useToast } from '../../ui/toast.tsx';
import '../../styles/account.css';
import { NewPasswordFields, passwordProblem } from './PasswordFields.tsx';
import { useResendVerification } from './useResendVerification.ts';

/** Account card of the profile: email, password, data export, deletion and sign-out. */
export function AccountSection() {
  const { t } = useI18n();
  const me = useMe();
  const config = useAuthConfig();
  const toast = useToast();
  const { resend, busy: resending } = useResendVerification();
  const [dialog, setDialog] = useState<null | 'password' | 'delete'>(null);
  const [exporting, setExporting] = useState<null | 'json' | 'csv'>(null);
  const trigger = useRef<HTMLElement | null>(null);
  const user = me.data?.user;
  if (!user) return null;

  const open = (which: 'password' | 'delete') => (e: React.MouseEvent<HTMLElement>) => {
    trigger.current = e.currentTarget;
    setDialog(which);
  };
  const close = () => {
    setDialog(null);
    setTimeout(() => trigger.current?.focus(), 0);
  };

  const doExport = async (format: 'json' | 'csv') => {
    if (exporting) return;
    if (!navigator.onLine) return toast(t('needsConnection'));
    setExporting(format);
    try {
      await downloadExport(format);
      toast(t('accountExportDone'));
    } catch (err) {
      toast(err instanceof NetworkError ? t('needsConnection') : t('accountExportFailed'));
    } finally {
      setExporting(null);
    }
  };

  return (
    <>
      <SectionCard title={t('accountSecurityTitle')}>
        <div className="stack-lg">
          <div className="stack">
            <p className="body-sm" style={{ overflowWrap: 'anywhere' }}>
              {user.email}
            </p>
            <div className="row-wrap">
              <StatusPill tone={user.emailVerified ? 'accent' : 'warning'}>
                {user.emailVerified ? t('accountEmailVerified') : t('accountEmailUnverified')}
              </StatusPill>
              {!user.emailVerified && config.data?.emailEnabled ? (
                <button type="button" className="btn btn-text" onClick={() => void resend()} disabled={resending}>
                  {resending ? <Spinner small /> : null}
                  {t('accountResend')}
                </button>
              ) : null}
            </div>
          </div>
          <button type="button" className="btn btn-outlined" onClick={open('password')}>
            {t('accountChangePassword')}
          </button>
        </div>
      </SectionCard>

      <SectionCard title={t('accountDataTitle')}>
        <div className="stack">
          <p className="body-sm muted">{t('accountDataBody')}</p>
          <div className="row-wrap">
            {(['json', 'csv'] as const).map((f) => (
              <button key={f} type="button" className="btn btn-outlined" disabled={exporting !== null} onClick={() => void doExport(f)}>
                {exporting === f ? <Spinner small /> : <Download size={20} aria-hidden />}
                {f === 'json' ? t('accountDownloadJson') : t('accountDownloadCsv')}
              </button>
            ))}
          </div>
        </div>
      </SectionCard>

      <SectionCard title={t('account')}>
        <div className="stack-lg">
          <LogoutButton />
          <div className="danger-zone stack">
            <h3 className="danger-zone-title">{t('accountDangerTitle')}</h3>
            <p className="body-sm muted">{t('accountDeleteBody')}</p>
            <button type="button" className="btn btn-outlined btn-danger-outline" onClick={open('delete')}>
              <Trash2 size={20} aria-hidden />
              {t('accountDeleteAction')}
            </button>
          </div>
        </div>
      </SectionCard>

      {dialog === 'password' ? <ChangePasswordDialog onClose={close} /> : null}
      {dialog === 'delete' ? <DeleteDialog onClose={close} onExport={(f) => void doExport(f)} /> : null}
    </>
  );
}

function LogoutButton() {
  const { t } = useI18n();
  const qc = useQueryClient();
  const navigate = useNavigate();
  const [confirm, setConfirm] = useState(false);
  const pending = queue.getState().items.length;
  const logout = async () => {
    setConfirm(false);
    try {
      await post('/api/auth/logout');
    } catch {
      /* the cookie is cleared server-side when reachable; local data goes anyway */
    }
    queue.clear();
    qc.clear();
    qc.setQueryData(keys.me, null);
    navigate('/login', { replace: true });
  };
  return (
    <>
      <button type="button" className="btn btn-outlined" onClick={() => (pending > 0 ? setConfirm(true) : void logout())}>
        <LogOut size={20} aria-hidden />
        {t('actionLogout')}
      </button>
      <ConfirmDialog
        open={confirm}
        title={t('actionLogout')}
        body={t('pendingSync', { count: pending })}
        confirmLabel={t('actionLogout')}
        danger
        onConfirm={() => void logout()}
        onCancel={() => setConfirm(false)}
      />
    </>
  );
}

function ChangePasswordDialog({ onClose }: { onClose: () => void }) {
  const { t } = useI18n();
  const toast = useToast();
  const [current, setCurrent] = useState('');
  const [password, setPassword] = useState('');
  const [confirm, setConfirm] = useState('');
  const [show, setShow] = useState(false);
  const [busy, setBusy] = useState(false);
  const [currentError, setCurrentError] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (busy) return;
    setShow(true);
    if (passwordProblem(password, confirm)) return;
    setBusy(true);
    setCurrentError(null);
    setError(null);
    try {
      await post('/api/auth/password/change', { currentPassword: current, newPassword: password });
      toast(t('accountPasswordChanged'));
      onClose();
    } catch (err) {
      if (err instanceof ApiError && err.code === 'wrong_password') setCurrentError(t('accountWrongPassword'));
      else if (err instanceof NetworkError) setError(t('needsConnection'));
      else if (err instanceof ApiError && err.status === 429) setError(t('authTooMany'));
      else setError(t('accountGenericError'));
      setBusy(false);
    }
  };

  return (
    <Dialog
      open
      onClose={onClose}
      title={t('accountChangePassword')}
      actions={
        <>
          <button type="button" className="btn btn-text" onClick={onClose}>
            {t('actionCancel')}
          </button>
          <button type="submit" form="change-password-form" className="btn btn-filled" disabled={busy}>
            {busy ? <Spinner small /> : null}
            {t('actionSave')}
          </button>
        </>
      }
    >
      <form id="change-password-form" className="stack-lg" onSubmit={(e) => void submit(e)} noValidate>
        <div className="field">
          <label htmlFor="cp-current">{t('accountCurrentPassword')}</label>
          <input
            id="cp-current"
            className="input"
            type="password"
            autoComplete="current-password"
            required
            maxLength={200}
            value={current}
            aria-invalid={currentError ? true : undefined}
            aria-describedby="cp-current-error"
            onChange={(e) => setCurrent(e.target.value)}
          />
          <p className="field-error" id="cp-current-error" role="alert" style={{ minHeight: '1.2em' }}>
            {currentError ?? ''}
          </p>
        </div>
        <NewPasswordFields idPrefix="cp" password={password} confirm={confirm} onPassword={setPassword} onConfirm={setConfirm} show={show} />
        <p className="field-error" role="alert" style={{ minHeight: '1.2em' }}>
          {error ?? ''}
        </p>
      </form>
    </Dialog>
  );
}

function DeleteDialog({ onClose, onExport }: { onClose: () => void; onExport: (f: 'json' | 'csv') => void }) {
  const { t } = useI18n();
  const toast = useToast();
  const navigate = useNavigate();
  const endSession = useEndSession();
  const [password, setPassword] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const pending = queue.getState().items.length;

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (busy || !password) return;
    setBusy(true);
    setError(null);
    try {
      await post('/api/account/delete', { password });
      endSession({ clearQueue: true });
      toast(t('accountDeleted'));
      navigate('/login', { replace: true });
    } catch (err) {
      if (err instanceof ApiError && err.code === 'wrong_password') setError(t('accountWrongPassword'));
      else if (err instanceof NetworkError) setError(t('needsConnection'));
      else setError(t('accountGenericError'));
      setBusy(false);
    }
  };

  return (
    <Dialog
      open
      onClose={onClose}
      title={t('accountDeleteTitle')}
      actions={
        <>
          <button type="button" className="btn btn-text" onClick={onClose}>
            {t('actionCancel')}
          </button>
          <button type="submit" form="delete-account-form" className="btn btn-danger" disabled={busy || !password}>
            {busy ? <Spinner small /> : null}
            {t('accountDeleteConfirm')}
          </button>
        </>
      }
    >
      <form id="delete-account-form" className="stack-lg" onSubmit={(e) => void submit(e)}>
        <p>{t('accountDeleteWarning')}</p>
        {pending > 0 ? <p className="tone-warning-text">{t('pendingSync', { count: pending })}</p> : null}
        <div className="row-wrap">
          <button type="button" className="btn btn-tonal" onClick={() => onExport('json')}>
            {t('accountDownloadJson')}
          </button>
        </div>
        <div className="field">
          <label htmlFor="del-password">{t('accountDeletePassword')}</label>
          <input
            id="del-password"
            className="input"
            type="password"
            autoComplete="current-password"
            required
            maxLength={200}
            value={password}
            aria-invalid={error ? true : undefined}
            aria-describedby="del-error"
            onChange={(e) => setPassword(e.target.value)}
          />
          <p className="field-error" id="del-error" role="alert" style={{ minHeight: '1.2em' }}>
            {error ?? ''}
          </p>
        </div>
      </form>
    </Dialog>
  );
}
