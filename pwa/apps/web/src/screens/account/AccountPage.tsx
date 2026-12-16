import type { ReactNode } from 'react';
import { Link } from 'react-router';
import { useMe } from '../../api/queries.ts';
import { useI18n } from '../../i18n/index.tsx';
import '../../styles/account.css';

/** Full-page layout of the email-link screens, with a way back that depends on the session. */
export function AccountPage({ title, children }: { title: string; children: ReactNode }) {
  const { t } = useI18n();
  const me = useMe();
  const signedIn = !!me.data;
  return (
    <main className="page no-nav" style={{ minHeight: '100dvh', justifyContent: 'center', maxWidth: 440 }}>
      <div className="stack" style={{ marginBottom: 'var(--space-5)' }}>
        <p className="brand" aria-hidden>
          FORGE
        </p>
      </div>
      <section className="card stack-lg" aria-labelledby="account-page-title">
        <h1 className="title" id="account-page-title">
          {title}
        </h1>
        {children}
      </section>
      <Link className="btn btn-text" to={signedIn ? '/home' : '/login'} replace style={{ alignSelf: 'center' }}>
        {signedIn ? t('accountBackHome') : t('accountBackLogin')}
      </Link>
    </main>
  );
}
