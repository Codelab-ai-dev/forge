import { useState } from 'react';
import { ApiError, NetworkError, post } from '../../api/http.ts';
import { useI18n } from '../../i18n/index.tsx';
import { Spinner } from '../../ui/components.tsx';
import { AccountPage } from './AccountPage.tsx';

export function ForgotPasswordScreen() {
  const { t, locale } = useI18n();
  const [email, setEmail] = useState('');
  const [busy, setBusy] = useState(false);
  const [sent, setSent] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (busy) return;
    setBusy(true);
    setError(null);
    try {
      await post('/api/auth/password/forgot', { email: email.trim(), locale });
      setSent(true);
    } catch (err) {
      if (err instanceof NetworkError) setError(t('needsConnection'));
      else if (err instanceof ApiError && err.status === 429) setError(t('authTooMany'));
      else setError(t('accountGenericError'));
    } finally {
      setBusy(false);
    }
  };

  return (
    <AccountPage title={t('accountForgotTitle')}>
      {sent ? (
        <p role="status">{t('accountForgotSent')}</p>
      ) : (
        <form className="stack-lg" onSubmit={(e) => void submit(e)}>
          <p className="muted body-sm">{t('accountForgotBody')}</p>
          <div className="field">
            <label htmlFor="forgot-email">{t('fieldEmail')}</label>
            <input
              id="forgot-email"
              className="input"
              type="email"
              autoComplete="email"
              required
              value={email}
              aria-invalid={error ? true : undefined}
              aria-describedby="forgot-error"
              onChange={(e) => setEmail(e.target.value)}
            />
            <p className="field-error" id="forgot-error" role="alert" style={{ minHeight: '1.2em' }}>
              {error ?? ''}
            </p>
          </div>
          <button type="submit" className="btn btn-filled btn-block" disabled={busy}>
            {busy ? <Spinner small /> : null}
            {t('accountForgotAction')}
          </button>
        </form>
      )}
    </AccountPage>
  );
}
