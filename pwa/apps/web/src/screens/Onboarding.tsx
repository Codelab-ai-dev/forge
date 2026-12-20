import {
  addDays,
  generateSchedule,
  programBlueprints,
  isLocalDate,
  isoWeekday,
  today,
  type LocalDate,
  type MeResponse,
  type OnboardingRequest,
} from '@forge/domain';
import { useQueryClient } from '@tanstack/react-query';
import { CalendarDays, Flag, Sparkles, Trophy } from 'lucide-react';
import { useRef, useState } from 'react';
import { useNavigate } from 'react-router';
import { ApiError, NetworkError, post } from '../api/http.ts';
import { useAiConfig } from '../api/aiQueries.ts';
import { useBlueprints } from '../api/programQueries.ts';
import { keys } from '../api/queries.ts';
import { useI18n } from '../i18n/index.tsx';
import { ProgressBar, Spinner } from '../ui/components.tsx';
import { useToast } from '../ui/toast.tsx';
import { ProfileForm, profileDefaults, toProfileInput, useProfileForm, weightOf } from './ProfileForm.tsx';
import { RestoreEntry } from './account/RestoreEntry.tsx';
import { CoachOnlyEntry } from './coach/CoachOnlyEntry.tsx';

const nextMonday = (d: LocalDate) => (isoWeekday(d) === 1 ? d : addDays(d, 8 - isoWeekday(d)));

export function OnboardingScreen() {
  const i18n = useI18n();
  const { t } = i18n;
  const qc = useQueryClient();
  const navigate = useNavigate();
  const toast = useToast();
  const blueprints = useBlueprints();
  const [blueprintKey, setBlueprintKey] = useState<string | null>(null);
  const list = blueprints.data ?? [];
  const program = list.find((b) => b.key === blueprintKey) ?? list[0];
  const form = useProfileForm(profileDefaults(t('defaultExperienceNotes')), true);
  const [step, setStep] = useState(0);
  const aiEnabled = useAiConfig().data?.enabled === true;
  const [withProgram, setWithProgram] = useState(true);
  const [useAi, setUseAi] = useState(false);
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
      program: withProgram && !useAi && program ? { blueprintKey: program.key, start } : null,
    };
    try {
      const me = await post<MeResponse>('/api/onboarding', body);
      qc.setQueryData<MeResponse | null>(keys.me, me);
      await qc.invalidateQueries();
      // The AI builds the program after the athlete exists (it needs the profile).
      navigate(useAi && aiEnabled ? '/onboarding/ai' : '/home', { replace: true });
    } catch (e) {
      setSaving(false);
      if (e instanceof ApiError && e.code === 'athlete_exists') {
        await qc.invalidateQueries({ queryKey: keys.me });
        return navigate('/home', { replace: true });
      }
      toast(e instanceof NetworkError ? t('needsConnection') : t('saveFailed', { error: e instanceof Error ? e.message : String(e) }));
    }
  };

  const today0 = today();
  // Only the bundled blueprints have their sessions locally; others show the start date.
  const bundled = program ? programBlueprints[program.key]?.() : undefined;
  const firstWeek = bundled
    ? generateSchedule({ start, durationWeeks: 1, templates: bundled.templates.map((x) => ({ templateId: x.name, weekday: x.weekday })) })[0]
    : undefined;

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
            <fieldset className="list-card" style={{ border: 0, padding: 0, margin: 0 }}>
              <legend className="sr-only">{t('onboardingProgramTitle')}</legend>
              {list.map((b) => (
                <label key={b.key} className="radio-card">
                  <input
                    type="radio"
                    name="program"
                    checked={withProgram && !useAi && program?.key === b.key}
                    onChange={() => {
                      setBlueprintKey(b.key);
                      setWithProgram(true);
                      setUseAi(false);
                    }}
                  />
                  <span>
                    <span className="title-md" style={{ display: 'block' }}>
                      {b.name}
                    </span>
                    <span className="muted body-sm">{t('programsTemplateSummary', { weeks: b.durationWeeks, days: b.strengthDaysPerWeek })}</span>
                  </span>
                </label>
              ))}
              {aiEnabled ? (
                <label className="radio-card">
                  <input
                    type="radio"
                    name="program"
                    checked={withProgram && useAi}
                    onChange={() => {
                      setWithProgram(true);
                      setUseAi(true);
                    }}
                  />
                  <span>
                    <span className="title-md" style={{ display: 'flex', alignItems: 'center', gap: 'var(--space-2)' }}>
                      <Sparkles size={18} aria-hidden />
                      {t('aiProgramOption')}
                    </span>
                    <span className="muted body-sm">{t('aiProgramOptionHint')}</span>
                  </span>
                </label>
              ) : null}
              <label className="radio-card">
                <input type="radio" name="program" checked={!withProgram} onChange={() => { setWithProgram(false); setUseAi(false); }} />
                <span>
                  <span className="title-md" style={{ display: 'block' }}>
                    {t('onboardingNoProgram')}
                  </span>
                  <span className="muted body-sm">{t('onboardingNoProgramHint')}</span>
                </span>
              </label>
            </fieldset>
            {withProgram && !useAi && program ? (
              <>
                <p className="body-sm">{program.description}</p>
                <div className="field">
                  <label htmlFor="onboarding-start">{t('onboardingStartDate')}</label>
                  <input
                    id="onboarding-start"
                    type="date"
                    className="input"
                    value={start}
                    min={addDays(today0, -28)}
                    max={addDays(today0, 365)}
                    onChange={(e) => isLocalDate(e.target.value) && setStart(e.target.value)}
                  />
                  <span className="help">{i18n.longDate(start)}</span>
                </div>
                <dl className="list-card" style={{ margin: 0 }}>
                  <div className="list-item" style={{ cursor: 'default' }}>
                    <CalendarDays size={22} aria-hidden className="muted" />
                    <div>
                      <dt className="title-md">{t('onboardingFirstSession')}</dt>
                      <dd className="muted body-sm" style={{ margin: 0 }}>
                        {firstWeek ? `${firstWeek.templateId} · ${i18n.shortDate(firstWeek.date)}` : i18n.shortDate(start)}
                      </dd>
                    </div>
                  </div>
                  <div className="list-item" style={{ cursor: 'default' }}>
                    <Trophy size={22} aria-hidden className="muted" />
                    <div>
                      <dt className="title-md">{t('onboardingEndsOn')}</dt>
                      <dd className="muted body-sm" style={{ margin: 0 }}>
                        {i18n.longDate(addDays(start, program.durationWeeks * 7 - 1))}
                      </dd>
                    </div>
                  </div>
                </dl>
              </>
            ) : null}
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
