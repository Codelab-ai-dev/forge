import { useNavigate } from 'react-router';
import { NetworkError } from '../../api/http.ts';
import { useEnableCoach } from '../../api/coachQueries.ts';
import { useMe } from '../../api/queries.ts';
import { useI18n } from '../../i18n/index.tsx';
import { useToast } from '../../ui/toast.tsx';
import '../../styles/coach.css';

/** Onboarding step 0: skip the athlete profile and use the coach area only. */
export function CoachOnlyEntry() {
  const { t } = useI18n();
  const toast = useToast();
  const navigate = useNavigate();
  const isCoach = useMe().data?.user.isCoach ?? false;
  const enable = useEnableCoach();
  if (isCoach) {
    return (
      <button type="button" className="btn btn-text co-entry" onClick={() => navigate('/coach')}>
        {t('coachBackToPanel')}
      </button>
    );
  }
  return (
    <div className="co-entry">
      <button
        type="button"
        className="btn btn-text"
        disabled={enable.isPending}
        onClick={() =>
          enable.mutate(undefined, {
            onSuccess: () => navigate('/coach', { replace: true }),
            onError: (e) => toast(e instanceof NetworkError ? t('needsConnection') : t('coachEnableFailed')),
          })
        }
      >
        {t('coachOnlyEntry')}
      </button>
      <p className="muted body-sm">{t('coachOnlyEntryHint')}</p>
    </div>
  );
}
