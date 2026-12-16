import { BellRing, CircleCheck, Download, EllipsisVertical, Share, SquarePlus, Smartphone, WifiOff } from 'lucide-react';
import { useState, type ReactNode } from 'react';
import { useI18n } from '../i18n/index.tsx';
import { useInstallState } from '../lib/install.ts';
import { AppBar, SectionCard } from '../ui/components.tsx';
import '../styles/install.css';

function Step({ n, icon, children }: { n: number; icon: ReactNode; children: ReactNode }) {
  return (
    <li className="install-step">
      <span className="install-step-num" aria-hidden>
        {n}
      </span>
      <span className="accent" style={{ display: 'flex', minHeight: 32, alignItems: 'center' }} aria-hidden>
        {icon}
      </span>
      <p className="grow">{children}</p>
    </li>
  );
}

/** /profile/install: how to install the app on this device. */
export function InstallScreen() {
  const { t } = useI18n();
  const s = useInstallState();
  const [failed, setFailed] = useState(false);

  return (
    <>
      <AppBar title={t('installTitle')} back="/profile" />
      <main className="page">
        {s.installed ? (
          <SectionCard title={t('installDone')} icon={CircleCheck}>
            <p>{t('installDoneBody')}</p>
            {s.platform === 'android' ? <p className="muted body-sm" style={{ marginTop: 'var(--space-3)' }}>{t('installShortcutsHint')}</p> : null}
          </SectionCard>
        ) : (
          <>
            {s.canPrompt && s.platform !== 'ios' ? (
              <SectionCard title={t('installTitle')} icon={Download}>
                <button
                  type="button"
                  className="btn btn-filled btn-block"
                  style={{ minHeight: 56 }}
                  onClick={async () => setFailed(!(await s.prompt()))}
                >
                  <Download size={20} aria-hidden />
                  {t('installButton')}
                </button>
                {failed ? <p className="muted body-sm" role="status" style={{ marginTop: 'var(--space-3)' }}>{t('installPromptFailed')}</p> : null}
              </SectionCard>
            ) : null}

            {s.platform === 'ios' ? (
              <SectionCard title={t('installIosTitle')} icon={Smartphone}>
                <ol className="install-steps">
                  <Step n={1} icon={<Share size={24} />}>{t('installIosStep1')}</Step>
                  <Step n={2} icon={<SquarePlus size={24} />}>{t('installIosStep2')}</Step>
                  <Step n={3} icon={<Smartphone size={24} />}>{t('installIosStep3')}</Step>
                </ol>
                {s.isIOSNonSafari ? <p className="muted body-sm" style={{ marginTop: 'var(--space-3)' }}>{t('installIosOtherBrowser')}</p> : null}
              </SectionCard>
            ) : null}

            {s.platform === 'android' && !s.canPrompt ? (
              <SectionCard title={t('installAndroidTitle')} icon={EllipsisVertical}>
                <p>{t('installAndroidSteps')}</p>
              </SectionCard>
            ) : null}

            {s.platform === 'desktop' && !s.canPrompt ? (
              <SectionCard title={t('installTitle')} icon={Download}>
                <p>{t('installDesktopBody')}</p>
              </SectionCard>
            ) : null}

            {s.platform === 'other' ? (
              <SectionCard title={t('installTitle')} icon={Download}>
                <p>{t('installOtherBody')}</p>
              </SectionCard>
            ) : null}

            <SectionCard title={t('installWhyTitle')} icon={BellRing}>
              <ul className="install-why">
                <li><Smartphone size={16} aria-hidden className="install-step-icon" /> {t('installWhyFullscreen')}</li>
                <li><WifiOff size={16} aria-hidden className="install-step-icon" /> {t('installWhyOffline')}</li>
                <li><BellRing size={16} aria-hidden className="install-step-icon" /> {t('installWhyPush')}</li>
              </ul>
            </SectionCard>
          </>
        )}
      </main>
    </>
  );
}
