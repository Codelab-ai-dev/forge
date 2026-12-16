import { useQueryClient } from '@tanstack/react-query';
import { useEffect, useRef, useState } from 'react';
import { Link, useSearchParams } from 'react-router';
import { ApiError, NetworkError, post } from '../../api/http.ts';
import { keys } from '../../api/queries.ts';
import { useI18n } from '../../i18n/index.tsx';
import { Spinner } from '../../ui/components.tsx';
import { AccountPage } from './AccountPage.tsx';

type State = 'verifying' | 'verified' | 'invalid' | 'offline' | 'error';

export function VerifyEmailScreen() {
  const { t } = useI18n();
  const [params] = useSearchParams();
  const token = params.get('token') ?? '';
  const qc = useQueryClient();
  const [state, setState] = useState<State>(token ? 'verifying' : 'invalid');
  const [attempt, setAttempt] = useState(0);
  // Tokens are single use: StrictMode runs the effect twice, only one request may go out per attempt.
  const sent = useRef(-1);

  useEffect(() => {
    if (!token || sent.current === attempt) return;
    sent.current = attempt;
    post('/api/auth/verify', { token })
      .then(() => {
        setState('verified');
        void qc.invalidateQueries({ queryKey: keys.me });
      })
      .catch((err) => {
        if (err instanceof ApiError && err.code === 'invalid_token') setState('invalid');
        else if (err instanceof NetworkError) setState('offline');
        else setState('error');
      });
  }, [token, attempt, qc]);

  const retry = () => {
    setState('verifying');
    setAttempt((n) => n + 1);
  };

  return (
    <AccountPage title={t('accountVerifyTitle')}>
      {state === 'verifying' ? (
        <p className="row" role="status">
          <Spinner small /> {t('accountVerifying')}
        </p>
      ) : state === 'verified' ? (
        <p role="status">{t('accountVerified')}</p>
      ) : state === 'invalid' ? (
        <>
          <p role="alert">{t('accountVerifyInvalid')}</p>
          <Link className="btn btn-tonal btn-block" to="/profile">
            {t('accountVerifyResendFromProfile')}
          </Link>
        </>
      ) : (
        <>
          <p role="alert">{state === 'offline' ? t('needsConnection') : t('accountGenericError')}</p>
          <button type="button" className="btn btn-tonal btn-block" onClick={retry}>
            {t('actionRetry')}
          </button>
        </>
      )}
    </AccountPage>
  );
}
