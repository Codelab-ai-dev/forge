import { Link, Navigate, useNavigate } from 'react-router';
import { useAiConfig } from '../../api/aiQueries.ts';
import { useI18n } from '../../i18n/index.tsx';
import { Spinner } from '../../ui/components.tsx';
import { AiProgramForm } from './AiProgramForm.tsx';
import '../../styles/ai.css';

/** /onboarding/ai: the AI builds a program from the profile, then it opens in the preview. */
export function AiProgramScreen() {
  const { t } = useI18n();
  const config = useAiConfig();
  const navigate = useNavigate();
  if (config.data && !config.data.enabled) return <Navigate to="/home" replace />;
  return (
    <div className="app">
      <main className="page no-nav" style={{ paddingTop: 'max(var(--space-5), env(safe-area-inset-top))' }}>
        <section className="stack-lg">
          <div className="stack">
            <h1 className="headline">{t('aiProgramTitle')}</h1>
            <p className="muted">{t('aiProgramIntro')}</p>
          </div>
          {!config.data ? (
            <Spinner />
          ) : (
            <AiProgramForm
              submitLabel={t('aiProgramCreate')}
              onCreated={(program) => navigate(`/programs/${program.id}/preview`)}
              extraActions={
                <>
                  <Link className="btn btn-outlined" to="/profile/programs">
                    {t('aiProgramBuiltIn')}
                  </Link>
                  <Link className="btn btn-text" to="/home" replace>
                    {t('aiProgramSkip')}
                  </Link>
                </>
              }
            />
          )}
        </section>
      </main>
    </div>
  );
}
