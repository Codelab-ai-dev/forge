import { today, type AthleteDto, type MeResponse, type StartProgramResponse } from '@forge/domain';
import { useQueryClient } from '@tanstack/react-query';
import { Check } from 'lucide-react';
import { useRef, useState } from 'react';
import { useLocation, useNavigate } from 'react-router';
import { NetworkError, post, put } from '../api/http.ts';
import { useBlueprints } from '../api/programQueries.ts';
import { keys, useActiveProgram, useMe } from '../api/queries.ts';
import { useI18n } from '../i18n/index.tsx';
import { AppBar, Spinner } from '../ui/components.tsx';
import { useToast } from '../ui/toast.tsx';
import { ProfileForm, toProfileInput, useProfileForm, valuesFrom } from './ProfileForm.tsx';
import { nextMonday, ProgramChoice, type ProgramPick } from './programs/ProgramChoice.tsx';

/** Router state of /profile/redo: start on the program step (the profile was just saved). */
export interface RedoPlanState {
  step?: 'program';
}

/**
 * /profile/redo: the onboarding questions again, filled in with the current
 * profile. Starting another program pauses the active one; history is kept.
 */
export function RedoPlanScreen() {
  const athlete = useMe().data?.athlete;
  if (!athlete) return <Spinner />;
  return <RedoPlan athlete={athlete} />;
}

function RedoPlan({ athlete }: { athlete: AthleteDto }) {
  const i18n = useI18n();
  const { t } = i18n;
  const qc = useQueryClient();
  const navigate = useNavigate();
  const toast = useToast();
  const initial = useLocation().state as RedoPlanState | null;
  const list = useBlueprints().data ?? [];
  const active = useActiveProgram().data?.program;
  const form = useProfileForm(valuesFrom(athlete), false);
  const [step, setStep] = useState<'profile' | 'program'>(initial?.step ?? 'profile');
  // Nothing preselected: replacing the program must be a deliberate choice.
  const [pick, setPick] = useState<ProgramPick | null>(null);
  const [start, setStart] = useState(() => nextMonday(today()));
  const [saving, setSaving] = useState(false);
  const heading = useRef<HTMLHeadingElement>(null);

  const go = (s: 'profile' | 'program') => {
    setStep(s);
    window.scrollTo({ top: 0 });
    requestAnimationFrame(() => heading.current?.focus());
  };

  const finish = async () => {
    if (!pick) return;
    if (!form.check()) return go('profile');
    setSaving(true);
    try {
      const updated = await put<AthleteDto>('/api/athlete', toProfileInput(form.values));
      qc.setQueryData<MeResponse | null>(keys.me, (me) => (me ? { ...me, athlete: updated } : me));
      // The AI screen builds the program from the profile just saved.
      if (pick.kind === 'ai') return navigate('/onboarding/ai', { replace: true });
      if (pick.kind === 'none') {
        toast(t('redoSaved'));
        return navigate('/profile', { replace: true });
      }
      const r = await post<StartProgramResponse>('/api/programs/import', { blueprintKey: pick.key, start });
      await qc.invalidateQueries();
      toast(t('programStarted', { date: i18n.shortDate(r.program.startDate ?? start) }));
      navigate('/home', { replace: true });
    } catch (e) {
      setSaving(false);
      toast(e instanceof NetworkError ? t('needsConnection') : t('saveFailed', { error: e instanceof Error ? e.message : String(e) }));
    }
  };

  return (
    <>
      <AppBar title={t('redoTitle')} back="/profile" />
      <main className="page no-nav with-bar">
        {step === 'profile' ? (
          <section className="stack-lg">
            <div className="stack">
              <h2 className="headline" ref={heading} tabIndex={-1}>
                {t('onboardingProfileTitle')}
              </h2>
              <p className="muted">{t('redoProfileBody')}</p>
            </div>
            <ProfileForm form={form} showWeight={false} />
          </section>
        ) : (
          <section className="stack-lg">
            <div className="stack">
              <h2 className="headline" ref={heading} tabIndex={-1}>
                {t('redoProgramTitle')}
              </h2>
              <p className="muted">{active ? t('redoProgramBody', { name: active.name }) : t('onboardingProgramBody')}</p>
            </div>
            <ProgramChoice
              list={list}
              pick={pick}
              onPick={setPick}
              start={start}
              onStart={setStart}
              none={
                active
                  ? { title: t('redoKeep'), hint: active.name }
                  : { title: t('redoNoProgram'), hint: t('onboardingNoProgramHint') }
              }
            />
          </section>
        )}
      </main>
      <div className="action-bar">
        <div className="action-bar-inner row">
          {step === 'program' ? (
            <button type="button" className="btn btn-outlined" disabled={saving} onClick={() => go('profile')}>
              {t('actionBack')}
            </button>
          ) : null}
          <span className="grow" />
          {step === 'profile' ? (
            <button type="button" className="btn btn-filled" onClick={() => form.check() && go('program')}>
              {t('actionContinue')}
            </button>
          ) : (
            <button type="button" className="btn btn-filled" disabled={saving || !pick} onClick={() => void finish()}>
              {saving ? <Spinner small /> : <Check size={20} aria-hidden />}
              {pick?.kind === 'ai' ? t('actionContinue') : t('redoFinish')}
            </button>
          )}
        </div>
      </div>
    </>
  );
}
