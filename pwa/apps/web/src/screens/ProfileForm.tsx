import {
  CardioBaselines,
  ExperienceLevels,
  type AthleteProfileInput,
  type CardioBaseline,
  type ExperienceLevel,
  type WeightUnit,
} from '@forge/domain';
import { useId, useState, type ReactNode } from 'react';
import { useI18n, type I18n } from '../i18n/index.tsx';
import { ATHLETE_GOAL_KEYS, label } from '../i18n/labels.ts';
import { Segmented } from '../ui/components.tsx';

/** Raw form values; numbers stay as typed text until validation. */
export interface ProfileFormValues {
  displayName: string;
  birthYear: string;
  heightCm: string;
  weightKg: string;
  experienceLevel: ExperienceLevel;
  experienceNotes: string;
  gymDaysPerWeek: number;
  cardioBaseline: CardioBaseline;
  currentSport: string;
  injuryNotes: string;
  goals: string[];
  preferredUnit: WeightUnit;
}

type Errors = Partial<Record<'displayName' | 'birthYear' | 'heightCm' | 'weightKg' | 'goals', string>>;

const trimNumber = (v: number | null | undefined) => (v == null ? '' : String(v));
const parseDecimal = (s: string) => {
  const v = Number(s.trim().replace(',', '.'));
  return s.trim() === '' || !Number.isFinite(v) ? null : v;
};

/** Initial values for a new profile. Editable seeds only; no rule depends on them. */
export function profileDefaults(experienceNotes: string): ProfileFormValues {
  return {
    displayName: '',
    birthYear: String(new Date().getFullYear() - 42),
    heightCm: '174',
    weightKg: '84',
    experienceLevel: 'returning',
    experienceNotes,
    gymDaysPerWeek: 4,
    cardioBaseline: 'low',
    currentSport: '',
    injuryNotes: '',
    // Chosen by the athlete: preselecting them gave profiles goals nobody picked.
    goals: [],
    preferredUnit: 'lb',
  };
}

export function valuesFrom(a: AthleteProfileInput): ProfileFormValues {
  return {
    displayName: a.displayName,
    birthYear: trimNumber(a.birthYear),
    heightCm: trimNumber(a.heightCm),
    weightKg: '',
    experienceLevel: a.experienceLevel,
    experienceNotes: a.experienceNotes ?? '',
    gymDaysPerWeek: a.gymDaysPerWeek,
    cardioBaseline: a.cardioBaseline,
    currentSport: a.currentSport ?? '',
    injuryNotes: a.injuryNotes ?? '',
    goals: a.goals,
    preferredUnit: a.preferredUnit,
  };
}

/** Same rules as the Android form, plus at least one goal. Returns field errors, empty when valid. */
export function validateProfile(v: ProfileFormValues, i18n: I18n, withWeight: boolean): Errors {
  const errors: Errors = {};
  const year = new Date().getFullYear();
  if (v.displayName.trim() === '') errors.displayName = i18n.t('validationRequired');
  if (v.birthYear.trim() !== '') {
    const y = Number(v.birthYear);
    if (!Number.isInteger(y) || y < year - 100 || y > year - 10) errors.birthYear = i18n.t('validationRange', { min: year - 100, max: year - 10 });
  }
  if (v.heightCm.trim() !== '') {
    const h = parseDecimal(v.heightCm);
    if (h == null || h < 100 || h > 250) errors.heightCm = i18n.t('validationRange', { min: 100, max: 250 });
  }
  if (withWeight && v.weightKg.trim() !== '') {
    const w = parseDecimal(v.weightKg);
    if (w == null || w < 30 || w > 300) errors.weightKg = i18n.t('validationRange', { min: 30, max: 300 });
  }
  if (!ATHLETE_GOAL_KEYS.some((g) => v.goals.includes(g))) errors.goals = i18n.t('redoGoalsRequired');
  return errors;
}

/** Whether a profile change affects what a suitable program looks like (goals or gym days). */
export function planInputsChanged(a: Pick<AthleteProfileInput, 'goals' | 'gymDaysPerWeek'>, b: Pick<AthleteProfileInput, 'goals' | 'gymDaysPerWeek'>) {
  return a.gymDaysPerWeek !== b.gymDaysPerWeek || [...a.goals].sort().join() !== [...b.goals].sort().join();
}

export function toProfileInput(v: ProfileFormValues): AthleteProfileInput {
  const blank = (s: string) => (s.trim() === '' ? null : s.trim());
  return {
    displayName: v.displayName.trim(),
    birthYear: v.birthYear.trim() === '' ? null : Number(v.birthYear),
    heightCm: parseDecimal(v.heightCm),
    experienceLevel: v.experienceLevel,
    experienceNotes: blank(v.experienceNotes),
    gymDaysPerWeek: v.gymDaysPerWeek,
    cardioBaseline: v.cardioBaseline,
    currentSport: blank(v.currentSport),
    injuryNotes: blank(v.injuryNotes),
    goals: ATHLETE_GOAL_KEYS.filter((g) => v.goals.includes(g)),
    preferredUnit: v.preferredUnit,
  };
}

export const weightOf = (v: ProfileFormValues) => parseDecimal(v.weightKg);

/** Form state plus "validate on submit, then live" behaviour. */
export function useProfileForm(initial: ProfileFormValues, withWeight: boolean) {
  const i18n = useI18n();
  const [values, setValues] = useState(initial);
  const [submitted, setSubmitted] = useState(false);
  const errors = submitted ? validateProfile(values, i18n, withWeight) : {};
  return {
    values,
    errors,
    set: <K extends keyof ProfileFormValues>(key: K, value: ProfileFormValues[K]) => setValues((v) => ({ ...v, [key]: value })),
    /** Marks the form submitted; true when valid. */
    check: () => {
      setSubmitted(true);
      const e = validateProfile(values, i18n, withWeight);
      const first = Object.keys(e)[0];
      if (first) document.getElementById(`profile-${first}`)?.focus();
      return !first;
    },
  };
}

function Field({ id, label: text, error, help, children }: { id: string; label: string; error?: string; help?: string; children: ReactNode }) {
  return (
    <div className="field">
      <label htmlFor={id}>{text}</label>
      {children}
      {error ? (
        <span className="field-error" id={`${id}-error`}>
          {error}
        </span>
      ) : help ? (
        <span className="help" id={`${id}-help`}>
          {help}
        </span>
      ) : null}
    </div>
  );
}

export function ProfileForm({ form, showWeight }: { form: ReturnType<typeof useProfileForm>; showWeight: boolean }) {
  const i18n = useI18n();
  const { t } = i18n;
  const { values: v, errors, set } = form;
  const daysId = useId();
  const described = (key: keyof Errors, help?: boolean) =>
    errors[key] ? `profile-${key}-error` : help ? `profile-${key}-help` : undefined;
  return (
    <div className="stack-lg">
      <Field id="profile-displayName" label={t('fieldName')} error={errors.displayName}>
        <input
          id="profile-displayName"
          className="input"
          autoComplete="given-name"
          autoCapitalize="words"
          value={v.displayName}
          aria-invalid={!!errors.displayName}
          aria-describedby={described('displayName')}
          onChange={(e) => set('displayName', e.target.value)}
        />
      </Field>
      <div className="grid-2">
        <Field id="profile-birthYear" label={t('fieldBirthYear')} error={errors.birthYear}>
          <input
            id="profile-birthYear"
            className="input"
            inputMode="numeric"
            value={v.birthYear}
            aria-invalid={!!errors.birthYear}
            aria-describedby={described('birthYear')}
            onChange={(e) => set('birthYear', e.target.value.replace(/\D/g, ''))}
          />
        </Field>
        <Field id="profile-heightCm" label={t('fieldHeightCm')} error={errors.heightCm}>
          <input
            id="profile-heightCm"
            className="input"
            inputMode="decimal"
            value={v.heightCm}
            aria-invalid={!!errors.heightCm}
            aria-describedby={described('heightCm')}
            onChange={(e) => set('heightCm', e.target.value.replace(/[^0-9.,]/g, ''))}
          />
        </Field>
      </div>
      {showWeight ? (
        <Field id="profile-weightKg" label={t('fieldWeightKg')} error={errors.weightKg} help={t('fieldWeightHelper')}>
          <input
            id="profile-weightKg"
            className="input"
            inputMode="decimal"
            value={v.weightKg}
            aria-invalid={!!errors.weightKg}
            aria-describedby={described('weightKg', true)}
            onChange={(e) => set('weightKg', e.target.value.replace(/[^0-9.,]/g, ''))}
          />
        </Field>
      ) : null}
      <Field id="profile-experience" label={t('fieldExperience')}>
        <select
          id="profile-experience"
          className="select"
          value={v.experienceLevel}
          onChange={(e) => set('experienceLevel', e.target.value as ExperienceLevel)}
        >
          {ExperienceLevels.map((x) => (
            <option key={x} value={x}>
              {label(i18n, 'experience', x)}
            </option>
          ))}
        </select>
      </Field>
      <Field id="profile-notes" label={t('fieldExperienceNotes')}>
        <textarea id="profile-notes" className="textarea" rows={2} value={v.experienceNotes} onChange={(e) => set('experienceNotes', e.target.value)} />
      </Field>
      <div className="field">
        <label htmlFor={daysId}>{t('fieldGymDays')}</label>
        <input
          id={daysId}
          type="range"
          className="range"
          min={1}
          max={7}
          step={1}
          value={v.gymDaysPerWeek}
          aria-valuetext={t('daysPerWeek', { count: v.gymDaysPerWeek })}
          onChange={(e) => set('gymDaysPerWeek', Number(e.target.value))}
        />
        <span className="help">{t('daysPerWeek', { count: v.gymDaysPerWeek })}</span>
      </div>
      <div className="field">
        <span className="label">{t('fieldWeightUnit')}</span>
        <div>
          <Segmented<WeightUnit>
            label={t('fieldWeightUnit')}
            value={v.preferredUnit}
            onChange={(u) => set('preferredUnit', u)}
            options={[
              { value: 'lb', label: 'lb' },
              { value: 'kg', label: 'kg' },
            ]}
          />
        </div>
      </div>
      <Field id="profile-cardio" label={t('fieldCardioBaseline')}>
        <select id="profile-cardio" className="select" value={v.cardioBaseline} onChange={(e) => set('cardioBaseline', e.target.value as CardioBaseline)}>
          {CardioBaselines.map((x) => (
            <option key={x} value={x}>
              {label(i18n, 'cardioBaseline', x)}
            </option>
          ))}
        </select>
      </Field>
      <Field id="profile-sport" label={t('fieldCurrentSport')}>
        <input id="profile-sport" className="input" placeholder={t('fieldNoneHint')} value={v.currentSport} onChange={(e) => set('currentSport', e.target.value)} />
      </Field>
      <Field id="profile-injuries" label={t('fieldInjuries')}>
        <textarea
          id="profile-injuries"
          className="textarea"
          rows={2}
          placeholder={t('fieldNoneHint')}
          value={v.injuryNotes}
          onChange={(e) => set('injuryNotes', e.target.value)}
        />
      </Field>
      <fieldset id="profile-goals" tabIndex={-1} aria-describedby={described('goals')} style={{ border: 0, padding: 0, margin: 0 }}>
        <legend className="label" style={{ fontSize: '0.875rem', fontWeight: 600, color: 'var(--text-2)', marginBottom: 6 }}>
          {t('fieldGoals')}
        </legend>
        <div className="row-wrap">
          {ATHLETE_GOAL_KEYS.map((g) => {
            const on = v.goals.includes(g);
            return (
              <button
                key={g}
                type="button"
                className="chip"
                aria-pressed={on}
                onClick={() => set('goals', on ? v.goals.filter((x) => x !== g) : [...v.goals, g])}
              >
                {label(i18n, 'goal', g)}
              </button>
            );
          })}
        </div>
        {errors.goals ? (
          <span className="field-error" id="profile-goals-error" role="alert" style={{ display: 'block', marginTop: 'var(--space-2)' }}>
            {errors.goals}
          </span>
        ) : null}
      </fieldset>
    </div>
  );
}
