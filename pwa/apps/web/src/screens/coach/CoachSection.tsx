import { ChevronRight, ClipboardList, UserMinus, Users } from 'lucide-react';
import { useState } from 'react';
import { Link, useNavigate } from 'react-router';
import { useEnableCoach, useMyCoaches, useRemoveCoach } from '../../api/coachQueries.ts';
import { NetworkError } from '../../api/http.ts';
import { useMe } from '../../api/queries.ts';
import { useI18n } from '../../i18n/index.tsx';
import { ConfirmDialog, SectionCard, Spinner } from '../../ui/components.tsx';
import { useToast } from '../../ui/toast.tsx';
import '../../styles/coach.css';
import { invitePath, normalizeInviteCode, savePendingInvite } from './helpers.ts';
import { PendingInviteCard } from './PendingInvite.tsx';

/** Profile: coach mode switch, the athlete's coaches and a field for an invite code. */
export function CoachSection() {
  return (
    <>
      <PendingInviteCard />
      <CoachMode />
      <MyCoaches />
    </>
  );
}

function CoachMode() {
  const { t } = useI18n();
  const toast = useToast();
  const isCoach = useMe().data?.user.isCoach ?? false;
  const enable = useEnableCoach();
  if (isCoach) {
    return (
      <nav className="list-card" aria-label={t('coachModeTitle')}>
        <Link className="list-item" to="/coach">
          <ClipboardList size={22} aria-hidden className="muted" />
          <span className="grow">{t('coachOpenPanel')}</span>
          <ChevronRight size={20} aria-hidden className="muted" />
        </Link>
      </nav>
    );
  }
  return (
    <SectionCard title={t('coachModeTitle')} icon={ClipboardList}>
      <p className="body-sm muted">{t('coachModeBody')}</p>
      <div style={{ height: 'var(--space-3)' }} />
      <button
        type="button"
        className="btn btn-tonal"
        disabled={enable.isPending}
        onClick={() =>
          enable.mutate(undefined, {
            onSuccess: () => toast(t('coachEnabled')),
            onError: (e) => toast(e instanceof NetworkError ? t('needsConnection') : t('coachEnableFailed')),
          })
        }
      >
        {enable.isPending ? <Spinner small /> : null}
        {t('coachEnable')}
      </button>
    </SectionCard>
  );
}

function MyCoaches() {
  const { t, shortDate } = useI18n();
  const toast = useToast();
  const navigate = useNavigate();
  const coaches = useMyCoaches();
  const remove = useRemoveCoach();
  const [removing, setRemoving] = useState<{ linkId: string; name: string } | null>(null);
  const [code, setCode] = useState('');
  const [invalid, setInvalid] = useState(false);
  const submit = (e: React.FormEvent) => {
    e.preventDefault();
    const c = normalizeInviteCode(code);
    if (!c) return setInvalid(true);
    savePendingInvite(c);
    navigate(invitePath(c));
  };
  const list = coaches.data ?? [];
  return (
    <SectionCard title={t('coachMyCoaches')} icon={Users}>
      {coaches.isPending && coaches.data === undefined ? (
        <Spinner small />
      ) : list.length === 0 ? (
        <p className="body-sm muted">{t('coachMyCoachesEmpty')}</p>
      ) : (
        <ul className="co-list">
          {list.map((c) => (
            <li key={c.linkId} className="co-row">
              <div className="grow">
                <p className="title-md">{c.coachName}</p>
                <p className="muted body-sm">
                  {c.coachEmail} · {t('coachLinkedOn', { date: shortDate(c.linkedAt.slice(0, 10)) })}
                </p>
              </div>
              <button type="button" className="btn btn-text" onClick={() => setRemoving({ linkId: c.linkId, name: c.coachName })}>
                <UserMinus size={18} aria-hidden />
                {t('coachRemoveAccess')}
              </button>
            </li>
          ))}
        </ul>
      )}
      <form className="co-code" onSubmit={submit} noValidate>
        <div className="field">
          <label htmlFor="co-code-input">{t('coachHaveCode')}</label>
          <input
            id="co-code-input"
            className="input co-code-input"
            autoCapitalize="characters"
            autoComplete="off"
            spellCheck={false}
            maxLength={64}
            value={code}
            aria-invalid={invalid}
            onChange={(e) => {
              setCode(e.target.value);
              setInvalid(false);
            }}
          />
          {invalid ? (
            <p className="field-error" role="alert">
              {t('coachCodeInvalid')}
            </p>
          ) : null}
        </div>
        <button type="submit" className="btn btn-outlined" disabled={code.trim() === ''}>
          {t('coachCodeGo')}
        </button>
      </form>
      <ConfirmDialog
        open={removing != null}
        title={t('coachRemoveAccessTitle')}
        body={t('coachRemoveAccessBody', { name: removing?.name ?? '' })}
        confirmLabel={t('coachRemoveAccess')}
        danger
        onCancel={() => setRemoving(null)}
        onConfirm={() => {
          const target = removing;
          setRemoving(null);
          if (!target) return;
          remove.mutate(target.linkId, {
            onSuccess: () => toast(t('coachAccessRemoved')),
            onError: (e) => toast(e instanceof NetworkError ? t('needsConnection') : t('coachActionFailed')),
          });
        }}
      />
    </SectionCard>
  );
}
