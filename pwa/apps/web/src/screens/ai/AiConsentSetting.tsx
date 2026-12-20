import { useState } from 'react';
import { useAiConfig, useSetConsent } from '../../api/aiQueries.ts';
import { useI18n } from '../../i18n/index.tsx';
import { SectionCard } from '../../ui/components.tsx';
import { useToast } from '../../ui/toast.tsx';
import { ConsentDialog } from './ConsentDialog.tsx';
import { aiErrorKey } from './errors.ts';

/** Profile toggle to grant or withdraw the permission to send data to the AI provider. */
export function AiConsentSetting() {
  const { t } = useI18n();
  const config = useAiConfig();
  const consent = useSetConsent();
  const toast = useToast();
  const [asking, setAsking] = useState(false);
  const cfg = config.data;
  if (!cfg?.enabled) return null;
  return (
    <SectionCard title={t('aiSettingTitle')}>
      <label className="switch-row">
        <input
          type="checkbox"
          role="switch"
          checked={cfg.consented}
          disabled={consent.isPending}
          onChange={(e) => {
            if (e.target.checked) {
              consent.reset();
              setAsking(true);
            } else consent.mutate(false, { onSuccess: () => toast(t('aiConsentWithdrawn')) });
          }}
        />
        <span>
          <span style={{ display: 'block' }}>{t('aiSettingLabel')}</span>
          <span className="help">{t('aiSettingHint')}</span>
        </span>
      </label>
      {consent.isError && !asking ? (
        <p className="field-error" role="alert">
          {t(aiErrorKey(consent.error))}
        </p>
      ) : null}
      <ConsentDialog
        open={asking}
        busy={consent.isPending}
        error={consent.error}
        onClose={() => setAsking(false)}
        onAccept={() =>
          consent.mutate(true, {
            onSuccess: () => {
              setAsking(false);
              toast(t('aiConsentGranted'));
            },
          })
        }
      />
    </SectionCard>
  );
}
