import { Ticket, X } from 'lucide-react';
import { useState } from 'react';
import { Link } from 'react-router';
import { useI18n } from '../../i18n/index.tsx';
import { SectionCard } from '../../ui/components.tsx';
import '../../styles/coach.css';
import { clearPendingInvite, invitePath, readPendingInvite } from './helpers.ts';

/** Reminder of an invite opened before signing in or finishing onboarding. */
export function PendingInviteCard() {
  const { t } = useI18n();
  const [code, setCode] = useState(() => readPendingInvite());
  if (!code) return null;
  return (
    <SectionCard
      title={t('coachPendingTitle')}
      icon={Ticket}
      highlight
      trailing={
        <button
          type="button"
          className="icon-btn"
          aria-label={t('coachPendingDismiss')}
          onClick={() => {
            clearPendingInvite();
            setCode(null);
          }}
        >
          <X size={20} aria-hidden />
        </button>
      }
    >
      <p className="body-sm muted">{t('coachPendingBody')}</p>
      <div style={{ height: 'var(--space-3)' }} />
      <Link className="btn btn-filled" to={invitePath(code)}>
        {t('coachPendingOpen')}
      </Link>
    </SectionCard>
  );
}
