import { localDateOf } from '@forge/domain';
import { ChevronRight, ClipboardList, Copy, LogOut, Share2, Trash2, UserPlus, Users } from 'lucide-react';
import { useState } from 'react';
import { Link } from 'react-router';
import { useCoachAthletes, useCoachInvites, useCreateInvite, useRevokeInvite } from '../../api/coachQueries.ts';
import { NetworkError } from '../../api/http.ts';
import { useMe } from '../../api/queries.ts';
import { useI18n } from '../../i18n/index.tsx';
import { queue } from '../../offline/queue.ts';
import { AppBar, AsyncView, ConfirmDialog, Dialog, EmptyState, SectionCard, Spinner } from '../../ui/components.tsx';
import { useToast } from '../../ui/toast.tsx';
import '../../styles/coach.css';
import { AthleteStatus } from './AthleteStatus.tsx';
import { inviteLink } from './helpers.ts';
import { PendingInviteCard } from './PendingInvite.tsx';
import { copyText, shareInvite } from './share.ts';
import { useLogout } from './useLogout.ts';

/** /coach: athletes, invites and the program library. */
export function CoachHomeScreen() {
  const { t } = useI18n();
  const me = useMe().data;
  const athletes = useCoachAthletes();
  const logout = useLogout();
  const [confirmLogout, setConfirmLogout] = useState(false);
  const [invite, setInvite] = useState<string | null>(null);
  const hasAthlete = me?.athlete != null;
  const pending = queue.getState().items.length;
  return (
    <>
      <AppBar
        title={t('coachTitle')}
        actions={
          <button type="button" className="icon-btn" aria-label={t('actionLogout')} onClick={() => (pending > 0 ? setConfirmLogout(true) : void logout())}>
            <LogOut size={22} aria-hidden />
          </button>
        }
      />
      <main className="page no-nav">
        <PendingInviteCard />
        <nav className="list-card" aria-label={t('coachTitle')}>
          <Link className="list-item" to="/coach/programs">
            <ClipboardList size={22} aria-hidden className="muted" />
            <span className="grow">{t('coachProgramsTitle')}</span>
            <ChevronRight size={20} aria-hidden className="muted" />
          </Link>
          {hasAthlete ? (
            <Link className="list-item" to="/home">
              <Users size={22} aria-hidden className="muted" />
              <span className="grow">{t('coachMyTraining')}</span>
              <ChevronRight size={20} aria-hidden className="muted" />
            </Link>
          ) : (
            <Link className="list-item" to="/onboarding">
              <Users size={22} aria-hidden className="muted" />
              <span className="grow">{t('coachCreateAthleteProfile')}</span>
              <ChevronRight size={20} aria-hidden className="muted" />
            </Link>
          )}
        </nav>

        <div className="co-section-head">
          <h2 className="overline">{t('coachAthletes')}</h2>
          <InviteButton onCreated={setInvite} />
        </div>
        <AsyncView query={athletes}>
          {(list) =>
            list.length === 0 ? (
              <EmptyState icon={Users} title={t('coachAthletesEmpty')} body={t('coachAthletesEmptyHint')} />
            ) : (
              <ul className="co-list">
                {list.map((a) => (
                  <li key={a.athleteId}>
                    <Link className="card co-athlete" to={`/coach/athletes/${a.athleteId}`}>
                      <div className="row">
                        <div className="grow">
                          <p className="title-md">{a.displayName}</p>
                          <p className="muted body-sm">{a.activeProgram ? a.activeProgram.name : t('coachNoProgram')}</p>
                        </div>
                        <ChevronRight size={20} aria-hidden className="muted" />
                      </div>
                      <AthleteStatus athlete={a} />
                    </Link>
                  </li>
                ))}
              </ul>
            )
          }
        </AsyncView>
        <OpenInvites onShare={setInvite} />
      </main>
      <InviteDialog code={invite} onClose={() => setInvite(null)} />
      <ConfirmDialog
        open={confirmLogout}
        title={t('actionLogout')}
        body={t('pendingSync', { count: pending })}
        confirmLabel={t('actionLogout')}
        danger
        onConfirm={() => {
          setConfirmLogout(false);
          void logout();
        }}
        onCancel={() => setConfirmLogout(false)}
      />
    </>
  );
}

function InviteButton({ onCreated }: { onCreated: (code: string) => void }) {
  const { t } = useI18n();
  const toast = useToast();
  const create = useCreateInvite();
  return (
    <button
      type="button"
      className="btn btn-tonal"
      disabled={create.isPending}
      onClick={() =>
        create.mutate(undefined, {
          onSuccess: (inv) => onCreated(inv.code),
          onError: (e) =>
            toast(
              e instanceof NetworkError
                ? t('needsConnection')
                : (e as { code?: string }).code === 'too_many_invites'
                  ? t('coachTooManyInvites')
                  : t('coachActionFailed'),
            ),
        })
      }
    >
      {create.isPending ? <Spinner small /> : <UserPlus size={18} aria-hidden />}
      {t('coachInvite')}
    </button>
  );
}

function OpenInvites({ onShare }: { onShare: (code: string) => void }) {
  const { t, shortDate } = useI18n();
  const toast = useToast();
  const invites = useCoachInvites();
  const revoke = useRevokeInvite();
  const [revoking, setRevoking] = useState<string | null>(null);
  const list = invites.data ?? [];
  if (list.length === 0) return null;
  return (
    <SectionCard title={t('coachOpenInvites')}>
      <ul className="co-list">
        {list.map((i) => (
          <li key={i.code} className="co-row">
            <div className="grow">
              <p className="co-code-text">{i.code}</p>
              <p className="muted body-sm">{t('coachInviteExpires', { date: shortDate(localDateOf(new Date(i.expiresAt))) })}</p>
            </div>
            <button type="button" className="icon-btn" aria-label={t('coachInviteShare')} onClick={() => onShare(i.code)}>
              <Share2 size={20} aria-hidden />
            </button>
            <button type="button" className="icon-btn" aria-label={t('coachInviteRevoke')} onClick={() => setRevoking(i.code)}>
              <Trash2 size={20} aria-hidden />
            </button>
          </li>
        ))}
      </ul>
      <ConfirmDialog
        open={revoking != null}
        title={t('coachInviteRevoke')}
        body={t('coachInviteRevokeBody', { code: revoking ?? '' })}
        confirmLabel={t('coachInviteRevoke')}
        danger
        onCancel={() => setRevoking(null)}
        onConfirm={() => {
          const code = revoking;
          setRevoking(null);
          if (!code) return;
          revoke.mutate(code, {
            onSuccess: () => toast(t('coachInviteRevoked')),
            onError: (e) => toast(e instanceof NetworkError ? t('needsConnection') : t('coachActionFailed')),
          });
        }}
      />
    </SectionCard>
  );
}

/** Code and link of an invite, with share (or copy) actions. */
function InviteDialog({ code, onClose }: { code: string | null; onClose: () => void }) {
  const { t } = useI18n();
  const toast = useToast();
  const link = code ? inviteLink(window.location.origin, code) : '';
  const notify = (o: Awaited<ReturnType<typeof copyText>>) => {
    if (o === 'copied') toast(t('coachCopied'));
    else if (o === 'failed') toast(t('coachCopyFailed'));
  };
  return (
    <Dialog
      open={code != null}
      onClose={onClose}
      sheet
      title={t('coachInviteReady')}
      actions={
        <button type="button" className="btn btn-text" onClick={onClose}>
          {t('actionClose')}
        </button>
      }
    >
      <div className="stack">
        <p className="muted body-sm">{t('coachInviteHint')}</p>
        <p className="co-code-big" aria-label={t('coachInviteCode')}>
          {code}
        </p>
        <p className="body-sm co-link">{link}</p>
        <div className="co-actions">
          <button
            type="button"
            className="btn btn-filled"
            onClick={() => void shareInvite(code!, t('coachInviteMessage', { code: code!, link }), t('coachInviteTitle')).then(notify)}
          >
            <Share2 size={18} aria-hidden />
            {t('coachInviteShare')}
          </button>
          <button type="button" className="btn btn-outlined" onClick={() => void copyText(link).then(notify)}>
            <Copy size={18} aria-hidden />
            {t('coachCopyLink')}
          </button>
        </div>
      </div>
    </Dialog>
  );
}
