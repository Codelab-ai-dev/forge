import type { AuthConfigDto, MeResponse } from '@forge/domain';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { Link, useNavigate, useSearchParams } from 'react-router';
import { ApiError, get, NetworkError, post } from '../api/http.ts';
import { keys } from '../api/queries.ts';
import { useI18n } from '../i18n/index.tsx';
import { queue } from '../offline/queue.ts';
import { Spinner } from '../ui/components.tsx';

/** Where to go after signing in: only the OAuth consent screen, so links cannot send users elsewhere. */
export function safeNext(next: string | null): string | null {
  return next != null && next.startsWith('/oauth/authorize?') && !next.includes('//') ? next : null;
}

/** Sign-in and account creation share one form. */
export function AuthScreen({ mode }: { mode: 'login' | 'register' }) {
  const { t, locale } = useI18n();
  const qc = useQueryClient();
  const navigate = useNavigate();
  const config = useQuery({ queryKey: ['authConfig'], queryFn: () => get<AuthConfigDto>('/api/auth/config') });
  const allowRegistration = config.data?.allowRegistration ?? true;
  const emailEnabled = config.data?.emailEnabled ?? false;
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const isLogin = mode === 'login';
  const next = safeNext(useSearchParams()[0].get('next'));

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    setBusy(true);
    setError(null);
    try {
      const me = await post<MeResponse>(isLogin ? '/api/auth/login' : '/api/auth/register', isLogin ? { email, password } : { email, password, locale });
      // A different account must not inherit another user's pending changes or cache.
      const previous = qc.getQueryData<MeResponse | null>(keys.me);
      if (previous && previous.user.id !== me.user.id) {
        queue.clear();
        qc.clear();
      }
      qc.setQueryData(keys.me, me);
      void queue.flush();
      navigate(next ?? (me.athlete ? '/home' : '/onboarding'), { replace: true });
    } catch (err) {
      setBusy(false);
      if (err instanceof NetworkError) return setError(t('needsConnection'));
      if (err instanceof ApiError) {
        if (err.code === 'invalid_credentials') return setError(t('authInvalid'));
        if (err.code === 'email_taken') return setError(t('authEmailTaken'));
        if (err.code === 'registration_closed') return setError(t('authRegistrationClosed'));
        if (err.status === 429) return setError(t('authTooMany'));
        if (err.code === 'invalid_request' && !isLogin) return setError(t('passwordHint'));
      }
      setError(t('saveFailed', { error: err instanceof Error ? err.message : String(err) }));
    }
  };

  return (
    <main className="page no-nav" style={{ minHeight: '100dvh', justifyContent: 'center', maxWidth: 440 }}>
      <div className="stack" style={{ marginBottom: 'var(--space-5)' }}>
        <p className="brand" aria-hidden>
          FORGE
        </p>
        <p className="muted">{t('appTagline')}</p>
      </div>
      <form className="card stack-lg" onSubmit={(e) => void submit(e)} noValidate={false}>
        <h1 className="title">{isLogin ? t('authLoginTitle') : t('authRegisterTitle')}</h1>
        <div className="field">
          <label htmlFor="auth-email">{t('fieldEmail')}</label>
          <input
            id="auth-email"
            className="input"
            type="email"
            autoComplete={isLogin ? 'username' : 'email'}
            required
            value={email}
            onChange={(e) => setEmail(e.target.value)}
          />
        </div>
        <div className="field">
          <label htmlFor="auth-password">{t('fieldPassword')}</label>
          <input
            id="auth-password"
            className="input"
            type="password"
            autoComplete={isLogin ? 'current-password' : 'new-password'}
            required
            minLength={isLogin ? 1 : 10}
            maxLength={200}
            aria-describedby={isLogin ? undefined : 'auth-password-help'}
            value={password}
            onChange={(e) => setPassword(e.target.value)}
          />
          {!isLogin ? (
            <span className="help" id="auth-password-help">
              {t('passwordHint')}
            </span>
          ) : null}
        </div>
        {isLogin && emailEnabled ? (
          <Link className="btn btn-text" to="/forgot-password" style={{ alignSelf: 'flex-start' }}>
            {t('accountForgotLink')}
          </Link>
        ) : null}
        <p className="field-error" role="alert" style={{ minHeight: '1.2em' }}>
          {error ?? ''}
        </p>
        <button type="submit" className="btn btn-filled btn-block" disabled={busy}>
          {busy ? <Spinner small /> : null}
          {isLogin ? t('authLoginAction') : t('authRegisterAction')}
        </button>
      </form>
      {isLogin ? (
        allowRegistration ? (
          <Link className="btn btn-text" to={next ? `/register?next=${encodeURIComponent(next)}` : '/register'} replace style={{ alignSelf: 'center' }}>
            {t('authNoAccount')}
          </Link>
        ) : null
      ) : (
        <Link className="btn btn-text" to={next ? `/login?next=${encodeURIComponent(next)}` : '/login'} replace style={{ alignSelf: 'center' }}>
          {t('authHaveAccount')}
        </Link>
      )}
    </main>
  );
}
