import { ScienceLink } from "./Science.tsx";
import type { AthleteDto, MeResponse } from '@forge/domain';
import { useQueryClient } from '@tanstack/react-query';
import { BellRing, BookOpen, ChevronRight, ChartGantt, Pencil, Plug, RefreshCw, RotateCcw, Smartphone, Volume2 } from 'lucide-react';
import { useState } from 'react';
import { Link, useNavigate } from 'react-router';
import { NetworkError, put } from '../api/http.ts';
import { keys, useActiveProgram, useMe } from '../api/queries.ts';
import { useI18n, type Locale, type MessageKey } from '../i18n/index.tsx';
import { label } from '../i18n/labels.ts';
import { isIOS, usePush, type PushUiState } from '../lib/push.ts';
import { notificationsSupported, previewCue, requestNotifications, VIBRATION_PATTERNS } from '../lib/timers.ts';
import { settings, useSettings } from '../lib/settings.ts';
import { AppBar, Dialog, MetricTile, SectionCard, Segmented, Spinner } from '../ui/components.tsx';
import { useToast } from '../ui/toast.tsx';
import type { RedoPlanState } from './RedoPlan.tsx';
import '../styles/alerts.css';
import { AccountSection } from './account/AccountSection.tsx';
import { CoachSection } from './coach/CoachSection.tsx';
import { AiConsentSetting } from './ai/AiConsentSetting.tsx';
import { planInputsChanged, ProfileForm, toProfileInput, useProfileForm, valuesFrom } from './ProfileForm.tsx';

export function ProfileScreen() {
  const i18n = useI18n();
  const { t } = i18n;
  const me = useMe().data;
  const athlete = me?.athlete;
  if (!me || !athlete) return <Spinner />;
  const age = athlete.birthYear == null ? null : new Date().getFullYear() - athlete.birthYear;
  return (
    <div className="log">
      <AppBar title={t('navProfile')} />
      <main className="page">
        <SectionCard
          title={t('profileAthlete')}
          trailing={
            <Link className="btn btn-text" to="/profile/edit">
              <Pencil size={18} aria-hidden />
              {t('actionEdit')}
            </Link>
          }
        >
          <p className="headline-sm">{athlete.displayName}</p>
          <div className="row-wrap" style={{ gap: 'var(--space-5)', marginTop: 'var(--space-3)' }}>
            {age != null ? <MetricTile value={`≈${age}`} caption={t('profileAge')} /> : null}
            {athlete.heightCm != null ? <MetricTile value={i18n.number(athlete.heightCm)} caption={t('fieldHeightCm')} /> : null}
            <MetricTile value={athlete.gymDaysPerWeek} caption={t('fieldGymDays')} />
          </div>
          <p className="body-sm" style={{ marginTop: 'var(--space-3)', whiteSpace: 'pre-line' }}>
            {[
              label(i18n, 'experience', athlete.experienceLevel),
              `${t('fieldCardioBaseline')}: ${label(i18n, 'cardioBaseline', athlete.cardioBaseline)}`,
              athlete.goals.length > 0 ? athlete.goals.map((g) => label(i18n, 'goal', g)).join(', ') : null,
            ]
              .filter(Boolean)
              .join('\n')}
          </p>
        </SectionCard>
        <nav className="list-card" aria-label={t('navProfile')}>
          <Link className="list-item" to="/profile/redo">
            <RotateCcw size={22} aria-hidden className="muted" />
            <span className="grow">
              <span style={{ display: 'block' }}>{t('redoTitle')}</span>
              <span className="muted body-sm">{t('redoHint')}</span>
            </span>
            <ChevronRight size={20} aria-hidden className="muted" />
          </Link>
          <Link className="list-item" to="/profile/programs">
            <ChartGantt size={22} aria-hidden className="muted" />
            <span className="grow">{t('programsTitle')}</span>
            <ChevronRight size={20} aria-hidden className="muted" />
          </Link>
          <Link className="list-item" to="/profile/library">
            <BookOpen size={22} aria-hidden className="muted" />
            <span className="grow">{t('libraryTitle')}</span>
            <ChevronRight size={20} aria-hidden className="muted" />
          </Link>
          <Link className="list-item" to="/profile/connections">
            <Plug size={22} aria-hidden className="muted" />
            <span className="grow">
              <span style={{ display: 'block' }}>{t('mcpTitle')}</span>
              <span className="muted body-sm">{t('mcpHint')}</span>
            </span>
            <ChevronRight size={20} aria-hidden className="muted" />
          </Link>
        </nav>
        <CoachSection />
        <DeviceSettings />
        <ScienceLink /><AiConsentSetting />
        <AccountSection />
        <p className="muted body-sm">{t('disclaimer')}</p>
      </main>
    </div>
  );
}

function DeviceSettings() {
  const { t, locale } = useI18n();
  const s = useSettings();
  const [denied, setDenied] = useState(() => notificationsSupported() && Notification.permission === 'denied');
  const supported = notificationsSupported();
  const canVibrate = typeof navigator !== 'undefined' && 'vibrate' in navigator && !isIOS();
  return (
    <SectionCard title={t('settingsTitle')}>
      <PushSettings locale={locale} />
      <label className="switch-row">
        <input
          type="checkbox"
          role="switch"
          checked={s.restNotifications && !denied}
          disabled={!supported || denied}
          onChange={async (e) => {
            if (!e.target.checked) return settings.update({ restNotifications: false });
            const permission = await requestNotifications();
            setDenied(permission === 'denied');
            settings.update({ restNotifications: permission === 'granted' });
          }}
        />
        <span>
          <span style={{ display: 'block' }}>{t('settingsNotifications')}</span>
          <span className="help">{denied ? t('settingsNotificationsDenied') : t('settingsNotificationsHint')}</span>
        </span>
      </label>
      <label className="switch-row">
        <input type="checkbox" role="switch" checked={s.keepAwake} onChange={(e) => settings.update({ keepAwake: e.target.checked })} />
        <span>{t('settingsKeepAwake')}</span>
      </label>

      <div className="alerts-group">
        <label className="switch-row">
          <input type="checkbox" role="switch" checked={s.sound} onChange={(e) => settings.update({ sound: e.target.checked })} />
          <span>
            <span style={{ display: 'block' }}>{t('alertsSound')}</span>
            <span className="help">{t('alertsCuesHint')}</span>
          </span>
        </label>
        {s.sound ? (
          <>
            <label className="alerts-field">
              <span className="alerts-label">
                {t('alertsVolume')} · {Math.round(s.soundVolume * 100)}%
              </span>
              <input
                className="range"
                type="range"
                min={0}
                max={1}
                step={0.05}
                value={s.soundVolume}
                onChange={(e) => settings.update({ soundVolume: Number(e.target.value) })}
                onPointerUp={() => previewCue(s.soundTone, s.soundVolume)}
              />
            </label>
            <div className="alerts-inline">
              <Segmented
                label={t('alertsTone')}
                value={s.soundTone}
                options={[
                  { value: 'double', label: t('alertsToneDouble') },
                  { value: 'bell', label: t('alertsToneBell') },
                  { value: 'low', label: t('alertsToneLow') },
                ]}
                onChange={(soundTone) => {
                  settings.update({ soundTone });
                  previewCue(soundTone, s.soundVolume);
                }}
              />
              <button type="button" className="btn btn-outlined" onClick={() => previewCue(s.soundTone, s.soundVolume)}>
                <Volume2 size={20} aria-hidden />
                {t('alertsToneTest')}
              </button>
            </div>
          </>
        ) : null}
      </div>

      <div className="alerts-group">
        <label className="switch-row">
          <input
            type="checkbox"
            role="switch"
            checked={s.vibration && canVibrate}
            disabled={!canVibrate}
            onChange={(e) => settings.update({ vibration: e.target.checked })}
          />
          <span>
            <span style={{ display: 'block' }}>{t('alertsVibration')}</span>
            <span className="help">{!canVibrate ? (isIOS() ? t('alertsVibrationIos') : t('alertsVibrationUnsupported')) : t('alertsCuesHint')}</span>
          </span>
        </label>
        {canVibrate && s.vibration ? (
          <Segmented
            label={t('alertsVibrationPattern')}
            value={s.vibrationPattern}
            options={[
              { value: 'short', label: t('alertsVibrationShort') },
              { value: 'long', label: t('alertsVibrationLong') },
            ]}
            onChange={(vibrationPattern) => {
              settings.update({ vibrationPattern });
              navigator.vibrate?.(VIBRATION_PATTERNS[vibrationPattern]);
            }}
          />
        ) : null}
      </div>

      <div className="alerts-group">
        <div className="alerts-field">
          <span className="alerts-label">{t('alertsHandedness')}</span>
          <Segmented
            label={t('alertsHandedness')}
            value={s.handedness}
            options={[
              { value: 'right', label: t('alertsHandRight') },
              { value: 'left', label: t('alertsHandLeft') },
            ]}
            onChange={(handedness) => settings.update({ handedness })}
          />
        </div>
        <Link className="list-item alerts-link" to="/profile/install">
          <Smartphone size={22} aria-hidden className="muted" />
          <span className="grow">{t('alertsInstallLink')}</span>
          <ChevronRight size={20} aria-hidden className="muted" />
        </Link>
      </div>
    </SectionCard>
  );
}

function PushSettings({ locale }: { locale: Locale }) {
  const { t } = useI18n();
  const toast = useToast();
  const push = usePush(locale);
  const { state } = push;
  const checked = state === 'on';
  const disabled = push.busy || state !== 'on' && state !== 'off';
  const note: Partial<Record<PushUiState, MessageKey>> = {
    loading: 'alertsPushLoading',
    unsupported: 'alertsPushUnsupported',
    'ios-install': 'alertsPushIosInstall',
    denied: 'alertsPushDenied',
    'server-disabled': 'alertsPushServerOff',
    offline: 'alertsPushOffline',
    error: 'alertsPushError',
  };
  const noteKey = note[state];
  const runTest = async () => {
    const result = await push.test();
    toast(t(result === 'sent' ? 'alertsPushTestSent' : result === 'none' ? 'alertsPushTestNone' : 'alertsPushTestFailed'));
  };
  return (
    <div className="alerts-field" style={{ marginBottom: 'var(--space-2)' }}>
      <label className="switch-row">
        <input type="checkbox" role="switch" checked={checked} disabled={disabled} onChange={(e) => void push.toggle(e.target.checked)} />
        <span>
          <span style={{ display: 'block' }}>{t('alertsPushTitle')}</span>
          <span className="help">{t('alertsPushHint')}</span>
        </span>
        {push.busy ? <Spinner small /> : null}
      </label>
      {noteKey ? (
        <p className={`alerts-note${state === 'denied' || state === 'error' || state === 'offline' ? ' is-warning' : ''}`} role="status">
          {t(noteKey)}
        </p>
      ) : null}
      <div className="alerts-actions">
        {state === 'ios-install' ? (
          <Link className="btn btn-outlined" to="/profile/install">
            <Smartphone size={20} aria-hidden />
            {t('alertsInstallLink')}
          </Link>
        ) : null}
        {state === 'offline' || state === 'error' ? (
          <button type="button" className="btn btn-outlined" onClick={push.retry}>
            <RefreshCw size={20} aria-hidden />
            {t('alertsRetry')}
          </button>
        ) : null}
        {state === 'on' ? (
          <button type="button" className="btn btn-outlined" onClick={() => void runTest()}>
            <BellRing size={20} aria-hidden />
            {t('alertsPushTest')}
          </button>
        ) : null}
      </div>
    </div>
  );
}

export function EditProfileScreen() {
  const me = useMe().data;
  if (!me?.athlete) return <Spinner />;
  return <EditProfileForm athlete={me.athlete} />;
}

function EditProfileForm({ athlete }: { athlete: AthleteDto }) {
  const { t } = useI18n();
  const qc = useQueryClient();
  const navigate = useNavigate();
  const toast = useToast();
  const form = useProfileForm(valuesFrom(athlete), false);
  const [saving, setSaving] = useState(false);
  const activeProgram = useActiveProgram().data?.program;
  /** Saved a change the active program does not follow: offer to redo the plan. */
  const [mismatch, setMismatch] = useState(false);
  const save = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!form.check()) return;
    setSaving(true);
    try {
      const updated = await put<AthleteDto>('/api/athlete', toProfileInput(form.values));
      qc.setQueryData<MeResponse | null>(keys.me, (me) => (me ? { ...me, athlete: updated } : me));
      if (activeProgram && planInputsChanged(athlete, updated)) {
        setSaving(false);
        setMismatch(true);
      } else navigate(-1);
    } catch (err) {
      setSaving(false);
      toast(err instanceof NetworkError ? t('needsConnection') : t('saveFailed', { error: err instanceof Error ? err.message : String(err) }));
    }
  };
  return (
    <div className="log">
    <form onSubmit={(e) => void save(e)} noValidate>
      <AppBar
        title={t('profileEdit')}
        back
        actions={
          <button type="submit" className="btn btn-text" disabled={saving}>
            {saving ? <Spinner small /> : null}
            {t('actionSave')}
          </button>
        }
      />
      <main className="page">
        <ProfileForm form={form} showWeight={false} />
        <button type="submit" className="btn btn-filled btn-block" disabled={saving} style={{ marginTop: 'var(--space-4)' }}>
          {t('actionSave')}
        </button>
      </main>
    </form>
    <Dialog
      open={mismatch}
      onClose={() => navigate(-1)}
      title={t('redoMismatchTitle')}
      actions={
        <>
          <button type="button" className="btn btn-text" onClick={() => navigate(-1)}>
            {t('redoNotNow')}
          </button>
          <button type="button" className="btn btn-filled" onClick={() => navigate('/profile/redo', { replace: true, state: { step: 'program' } satisfies RedoPlanState })}>
            {t('redoTitle')}
          </button>
        </>
      }
    >
      <p>{t('redoMismatchBody', { name: activeProgram?.name ?? '' })}</p>
    </Dialog>
    </div>
  );
}
