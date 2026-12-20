import { today, type MeResponse, type OnboardingRequest } from '@forge/domain';
import { useQueryClient } from '@tanstack/react-query';
import { Flag } from 'lucide-react';
import { useRef, useState } from 'react';
import { useNavigate } from 'react-router';
import { ApiError, NetworkError, post } from '../api/http.ts';
import { useBlueprints } from '../api/programQueries.ts';
import { keys } from '../api/queries.ts';
import { useI18n } from '../i18n/index.tsx';
import { ProgressBar, Spinner } from '../ui/components.tsx';
import { useToast } from '../ui/toast.tsx';
import { ProfileForm, profileDefaults, toProfileInput, useProfileForm, weightOf } from './ProfileForm.tsx';
import { RestoreEntry } from './account/RestoreEntry.tsx';
import { nextMonday, ProgramChoice, type ProgramPick } from './programs/ProgramChoice.tsx';
import { CoachOnlyEntry } from './coach/CoachOnlyEntry.tsx';

export function OnboardingScreen() {
  const i18n = useI18n();
  const { t } = i18n;
  const qc = useQueryClient();
  const navigate = useNavigate();
  const toast = useToast();
  const blueprints = useBlueprints();
  const list = blueprints.data ?? [];
  const [picked, setPick] = useState<ProgramPick | null>(null);
  // The first built-in program is preselected.
  const pick: ProgramPick = picked ?? (list[0] ? { kind: 'blueprint', key: list[0].key } : { kind: 'none' });
  const form = useProfileForm(profileDefaults(t('defaultExperienceNotes')), true);
  const [step, setStep] = useState(0);
  const [start, setStart] = useState(() => nextMonday(today()));
  const [saving, setSaving] = useState(false);
  const heading = useRef<HTMLHeadingElement>(null);

  const go = (s: number) => {
    setStep(s);
    window.scrollTo({ top: 0 });
    requestAnimationFrame(() => heading.current?.focus());
  };

  const next = () => {
    if (step === 1 && !form.check()) return;
    go(step + 1);
  };

  const finish = async () => {
    if (!form.check()) return go(1);
    setSaving(true);
    const body: OnboardingRequest = {
      profile: toProfileInput(form.values),
      initialWeightKg: weightOf(form.values),
      today: today(),
      program: pick.kind === 'blueprint' ? { blueprintKey: pick.key, start } : null,
    };
    try {
      const me = await post<MeResponse>('/api/onboarding', body);
      qc.setQueryData<MeResponse | null>(keys.me, me);
      await qc.invalidateQueries();
      // The AI builds the program after the athlete exists (it needs the profile).
      navigate(pick.kind === 'ai' ? '/onboarding/ai' : '/home', { replace: true });
    } catch (e) {
      setSaving(false);
      if (e instanceof ApiError && e.code === 'athlete_exists') {
        await qc.invalidateQueries({ queryKey: keys.me });
        return navigate('/home', { replace: true });
      }
      toast(e instanceof NetworkError ? t('needsConnection') : t('saveFailed', { error: e instanceof Error ? e.message : String(e) }));
    }
  };

  return (
    <div className="app">
      <ProgressBar value={(step + 1) / 3} label={`${step + 1} / 3`} />
      <main className="page no-nav with-bar" style={{ paddingTop: 'max(var(--space-5), env(safe-area-inset-top))' }}>
        {step === 0 ? (
          <section className="stack-lg" style={{ paddingTop: 'var(--space-6)' }}>
            <h1 className="brand" ref={heading} tabIndex={-1}>
              FORGE
            </h1>
            <p className="title">{t('appTagline')}</p>
            <p>{t('onboardingWelcomeBody')}</p>
            <p className="muted body-sm">{t('disclaimer')}</p>
            <RestoreEntry />
            <CoachOnlyEntry />
          </section>
        ) : step === 1 ? (
          <section className="stack-lg">
            <div className="stack">
              <h1 className="headline" ref={heading} tabIndex={-1}>
                {t('onboardingProfileTitle')}
              </h1>
              <p className="muted">{t('onboardingProfileBody')}</p>
            </div>
            <ProfileForm form={form} showWeight />
          </section>
        ) : (
          <section className="stack-lg">
            <div className="stack">
              <h1 className="headline" ref={heading} tabIndex={-1}>
                {t('onboardingProgramTitle')}
              </h1>
              <p className="muted">{t('onboardingProgramBody')}</p>
            </div>
            <ProgramChoice
              list={list}
              pick={pick}
              onPick={setPick}
              start={start}
              onStart={setStart}
              none={{ title: t('onboardingNoProgram'), hint: t('onboardingNoProgramHint') }}
            />
          </section>
        )}
      </main>
      <div className="action-bar">
        <div className="action-bar-inner row">
          {step > 0 ? (
            <button type="button" className="btn btn-outlined" disabled={saving} onClick={() => go(step - 1)}>
              {t('actionBack')}
            </button>
          ) : null}
          <span className="grow" />
          {step < 2 ? (
            <button type="button" className="btn btn-filled" onClick={next}>
              {step === 0 ? t('onboardingStart') : t('actionContinue')}
            </button>
          ) : (
            <button type="button" className="btn btn-filled" disabled={saving} onClick={() => void finish()}>
              {saving ? <Spinner small /> : <Flag size={20} aria-hidden />}
              {t('onboardingFinish')}
            </button>
          )}
        </div>
      </div>
    </div>
  );
}
