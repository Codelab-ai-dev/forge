import { useState } from 'react';
import { Link, useSearchParams } from 'react-router';
import { ApiError, NetworkError, post } from '../../api/http.ts';
import { useEndSession } from '../../api/accountQueries.ts';
import { useI18n } from '../../i18n/index.tsx';
import { Spinner } from '../../ui/components.tsx';
import { AccountPage } from './AccountPage.tsx';
import { NewPasswordFields, passwordProblem } from './PasswordFields.tsx';

export function ResetPasswordScreen() {
  const { t } = useI18n();
  const [params] = useSearchParams();
  const token = params.get('token') ?? '';
  const endSession = useEndSession();
  const [password, setPassword] = useState('');
  const [confirm, setConfirm] = useState('');
  const [show, setShow] = useState(false);
  const [busy, setBusy] = useState(false);
  const [done, setDone] = useState(false);
  const [invalid, setInvalid] = useState(!token);
  const [error, setError] = useState<string | null>(null);

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (busy) return;
    setShow(true);
    if (passwordProblem(password, confirm)) return;
    setBusy(true);
    setError(null);
    try {
      await post('/api/auth/password/reset', { token, password });
      // Every session was revoked on the server. The offline queue stays: the same user signs back in.
      endSession();
      setDone(true);
    } catch (err) {
      if (err instanceof ApiError && err.code === 'invalid_token') setInvalid(true);
      else if (err instanceof NetworkError) setError(t('needsConnection'));
      else if (err instanceof ApiError && err.status === 429) setError(t('authTooMany'));
      else setError(t('accountGenericError'));
    } finally {
      setBusy(false);
    }
  };

  if (done)
    return (
      <AccountPage title={t('accountResetDoneTitle')}>
        <p role="status">{t('accountResetDone')}</p>
        <Link className="btn btn-filled btn-block" to="/login" replace>
          {t('authLoginAction')}
        </Link>
      </AccountPage>
    );

  if (invalid)
    return (
      <AccountPage title={t('accountResetInvalidTitle')}>
        <p role="alert">{t('accountResetInvalid')}</p>
        <Link className="btn btn-filled btn-block" to="/forgot-password" replace>
          {t('accountRequestNewLink')}
        </Link>
      </AccountPage>
    );

  return (
    <AccountPage title={t('accountResetTitle')}>
      <form className="stack-lg" onSubmit={(e) => void submit(e)} noValidate>
        <NewPasswordFields idPrefix="reset" password={password} confirm={confirm} onPassword={setPassword} onConfirm={setConfirm} show={show} />
        <p className="field-error" role="alert" style={{ minHeight: '1.2em' }}>
          {error ?? ''}
        </p>
        <button type="submit" className="btn btn-filled btn-block" disabled={busy}>
          {busy ? <Spinner small /> : null}
          {t('accountResetAction')}
        </button>
      </form>
    </AccountPage>
  );
}
