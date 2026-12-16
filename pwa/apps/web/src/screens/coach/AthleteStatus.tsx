import type { CoachAthleteDto } from '@forge/domain';
import { CircleCheck, ShieldAlert, TriangleAlert } from 'lucide-react';
import { useI18n } from '../../i18n/index.tsx';
import { ProgressBar, StatusPill } from '../../ui/components.tsx';
import { statusKey, statusTone } from '../recovery/helpers.ts';
import '../../styles/coach.css';
import { adherenceFraction, adherencePercent } from './helpers.ts';

const ICONS = { normal: CircleCheck, caution: TriangleAlert, priorityRecovery: ShieldAlert } as const;

/** Adherence bar, last session and latest check-in chip of one athlete. */
export function AthleteStatus({ athlete }: { athlete: CoachAthleteDto }) {
  const { t, shortDate } = useI18n();
  const pct = adherencePercent(athlete.adherence);
  const status = athlete.latestCheckin?.status ?? null;
  const Icon = status ? ICONS[status] : null;
  return (
    <div className="co-status">
      <div className="co-adherence">
        <ProgressBar thin value={adherenceFraction(athlete.adherence) ?? 0} label={t('coachAdherence')} />
        <p className="body-sm muted">
          {athlete.adherence.scheduled === 0
            ? t('coachAdherenceNone')
            : t('coachAdherenceValue', { done: athlete.adherence.done, scheduled: athlete.adherence.scheduled, percent: pct ?? 0 })}
        </p>
      </div>
      <div className="row-wrap" style={{ alignItems: 'center', gap: 'var(--space-2)' }}>
        <span className="body-sm muted">
          {athlete.lastSessionOn ? t('coachLastSession', { date: shortDate(athlete.lastSessionOn) }) : t('coachNoSessions')}
        </span>
        {status && Icon ? (
          <StatusPill tone={statusTone(status)}>
            <span className="rc-pill-icon">
              <Icon size={14} aria-hidden />
            </span>
            {t(statusKey(status))}
          </StatusPill>
        ) : athlete.latestCheckin ? (
          <StatusPill tone="muted">{t('coachCheckinNoStatus')}</StatusPill>
        ) : (
          <StatusPill tone="muted">{t('coachNoCheckin')}</StatusPill>
        )}
      </div>
    </div>
  );
}
