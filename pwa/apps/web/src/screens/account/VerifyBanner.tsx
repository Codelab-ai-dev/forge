import { MailWarning, X } from 'lucide-react';
import { useState } from 'react';
import { useAuthConfig } from '../../api/accountQueries.ts';
import { useMe } from '../../api/queries.ts';
import { useI18n } from '../../i18n/index.tsx';
import { Spinner } from '../../ui/components.tsx';
import '../../styles/account.css';
import { useResendVerification } from './useResendVerification.ts';

const storageKey = (userId: string) => `forge.verifyBanner.dismissed.${userId}`;

function wasDismissed(userId: string): boolean {
  try {
    return localStorage.getItem(storageKey(userId)) === '1';
  } catch {
    return false;
  }
}

/** Asks signed-in users with an unverified address to confirm it. Dismissal is remembered per user. */
export function VerifyBanner() {
  const { t } = useI18n();
  const me = useMe();
  const config = useAuthConfig();
  const { resend, busy } = useResendVerification();
  const [dismissed, setDismissed] = useState<string | null>(null);
  const user = me.data?.user;
  if (!user || user.emailVerified || !config.data?.emailEnabled) return null;
  if (dismissed === user.id || wasDismissed(user.id)) return null;

  const dismiss = () => {
    try {
      localStorage.setItem(storageKey(user.id), '1');
    } catch {
      /* private mode: dismissal lasts until reload */
    }
    setDismissed(user.id);
  };

  return (
    <section className="verify-banner" aria-label={t('accountVerifyBannerTitle')}>
      <MailWarning size={20} aria-hidden className="verify-banner-icon" />
      <div className="grow stack">
        <p className="verify-banner-title">{t('accountVerifyBannerTitle')}</p>
        <p className="body-sm muted">{t('accountVerifyBannerBody', { email: user.email })}</p>
        <div className="row-wrap">
          <button type="button" className="btn btn-tonal" onClick={() => void resend()} disabled={busy}>
            {busy ? <Spinner small /> : null}
            {t('accountResend')}
          </button>
        </div>
      </div>
      <button type="button" className="icon-btn" aria-label={t('actionClose')} onClick={dismiss}>
        <X size={20} aria-hidden />
      </button>
    </section>
  );
}
