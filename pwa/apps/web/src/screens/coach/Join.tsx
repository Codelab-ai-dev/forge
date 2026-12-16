import { TriangleAlert, UserCheck } from 'lucide-react';
import { useEffect } from 'react';
import { Link, useNavigate, useParams } from 'react-router';
import { useAcceptInvite, useInvitePreview } from '../../api/coachQueries.ts';
import { ApiError, NetworkError } from '../../api/http.ts';
import { useMe } from '../../api/queries.ts';
import { useI18n } from '../../i18n/index.tsx';
import { AppBar, EmptyState, ErrorView, SectionCard, Spinner } from '../../ui/components.tsx';
import { useToast } from '../../ui/toast.tsx';
import '../../styles/coach.css';
import { clearPendingInvite, normalizeInviteCode, savePendingInvite } from './helpers.ts';

/** /join/:code: an athlete accepts a coach's invite. Open in any account state. */
export function JoinScreen() {
  const { t } = useI18n();
  const { code: raw = '' } = useParams();
  const code = normalizeInviteCode(raw);
  const me = useMe();
  const preview = useInvitePreview(code ?? '');

  const invalid = code == null || (preview.error instanceof ApiError && preview.error.status === 404);

  // Remember the code through sign-in / onboarding detours; forget a dead one.
  useEffect(() => {
    if (code && !invalid) savePendingInvite(code);
    if (invalid) clearPendingInvite();
  }, [code, invalid]);

  const back = me.data ? (me.data.athlete ? '/profile' : me.data.user.isCoach ? '/coach' : '/onboarding') : '/login';

  return (
    <>
      <AppBar title={t('coachJoinTitle')} back={back} />
      <main className="page no-nav">
        {invalid ? (
          <InvalidInvite />
        ) : preview.data === undefined ? (
          preview.isError ? <ErrorView error={preview.error} onRetry={() => void preview.refetch()} /> : <Spinner />
        ) : (
          <>
            <SectionCard highlight>
              <p className="overline">{t('coachJoinFrom')}</p>
              <p className="headline-sm">{preview.data.coachName}</p>
              <p className="body-sm muted" style={{ marginTop: 'var(--space-2)' }}>
                {t('coachJoinExplain', { name: preview.data.coachName })}
              </p>
            </SectionCard>
            {me.data === undefined ? (
              me.isError ? <ErrorView error={me.error} onRetry={() => void me.refetch()} /> : <Spinner />
            ) : me.data === null ? (
              <SignedOut />
            ) : me.data.athlete == null ? (
              <NeedsProfile isCoach={me.data.user.isCoach} />
            ) : (
              <Accept code={code!} coachName={preview.data.coachName} />
            )}
          </>
        )}
      </main>
    </>
  );
}

function InvalidInvite() {
  const { t } = useI18n();
  return <EmptyState icon={TriangleAlert} title={t('coachJoinInvalid')} body={t('coachJoinInvalidHint')} />;
}

function SignedOut() {
  const { t } = useI18n();
  return (
    <SectionCard>
      <p className="body-sm">{t('coachJoinSignIn')}</p>
      <div className="co-actions">
        <Link className="btn btn-filled" to="/login">
          {t('authLoginAction')}
        </Link>
        <Link className="btn btn-outlined" to="/register">
          {t('authRegisterAction')}
        </Link>
      </div>
      <p className="muted body-sm">{t('coachJoinSignInHint')}</p>
    </SectionCard>
  );
}

function NeedsProfile({ isCoach }: { isCoach: boolean }) {
  const { t } = useI18n();
  return (
    <SectionCard>
      <p className="body-sm">{t('coachJoinNeedsProfile')}</p>
      <div className="co-actions">
        <Link className="btn btn-filled" to="/onboarding">
          {t('coachCreateAthleteProfile')}
        </Link>
        {isCoach ? (
          <Link className="btn btn-text" to="/coach">
            {t('coachBackToPanel')}
          </Link>
        ) : null}
      </div>
    </SectionCard>
  );
}

function Accept({ code, coachName }: { code: string; coachName: string }) {
  const { t } = useI18n();
  const toast = useToast();
  const navigate = useNavigate();
  const accept = useAcceptInvite();
  const error = accept.error;
  const message =
    error == null
      ? null
      : error instanceof ApiError && error.status === 404
        ? t('coachJoinInvalid')
        : error instanceof ApiError && error.code === 'own_invite'
          ? t('coachJoinOwn')
          : error instanceof NetworkError
            ? t('needsConnection')
            : t('coachActionFailed');
  return (
    <SectionCard>
      <button
        type="button"
        className="btn btn-filled btn-block"
        disabled={accept.isPending || (error instanceof ApiError && error.status === 404) || (error instanceof ApiError && error.code === 'own_invite')}
        onClick={() =>
          accept.mutate(code, {
            onSuccess: () => {
              clearPendingInvite();
              toast(t('coachJoinDone', { name: coachName }));
              navigate('/profile', { replace: true });
            },
          })
        }
      >
        {accept.isPending ? <Spinner small /> : <UserCheck size={20} aria-hidden />}
        {t('coachJoinAccept')}
      </button>
      {message ? (
        <p className="field-error" role="alert" style={{ marginTop: 'var(--space-3)' }}>
          {message}
        </p>
      ) : null}
    </SectionCard>
  );
}
