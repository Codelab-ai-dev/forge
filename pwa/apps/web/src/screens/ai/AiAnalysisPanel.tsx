import type { AiAnalysisDto, AiLocale } from '@forge/domain';
import type { UseMutationResult, UseQueryResult } from '@tanstack/react-query';
import { RefreshCw, Sparkles } from 'lucide-react';
import { useState } from 'react';
import { useAiConfig, useSetConsent } from '../../api/aiQueries.ts';
import { useI18n } from '../../i18n/index.tsx';
import { SectionCard, Spinner } from '../../ui/components.tsx';
import { useReadOnly } from '../coach/CoachContext.tsx';
import { AiReportCard } from './AiReportCard.tsx';
import { ConsentDialog } from './ConsentDialog.tsx';
import { aiErrorKey, canGenerate } from './errors.ts';
import '../../styles/ai.css';

/**
 * Stored AI analysis with on-demand generation. Hidden when AI is off; read-only
 * (no buttons, "no analysis yet" when empty) in the coach's view.
 */
export function AiAnalysisPanel({
  title,
  query,
  mutation,
}: {
  title: string;
  query: UseQueryResult<AiAnalysisDto | null>;
  mutation: UseMutationResult<AiAnalysisDto, Error, AiLocale>;
}) {
  const { t, locale } = useI18n();
  const readOnly = useReadOnly();
  const config = useAiConfig();
  const consent = useSetConsent();
  const [asking, setAsking] = useState(false);
  const cfg = config.data;
  if (!cfg?.enabled) return null;

  const allowed = canGenerate(cfg, readOnly);
  const analysis = query.data ?? null;
  const exhausted = cfg.remaining <= 0;
  const pending = mutation.isPending;

  const run = () => mutation.mutate(locale);
  const start = () => {
    if (!cfg.consented) {
      consent.reset();
      setAsking(true);
    } else run();
  };
  const accept = () =>
    consent.mutate(true, {
      onSuccess: () => {
        setAsking(false);
        run();
      },
    });

  return (
    <SectionCard title={title}>
      <div className="stack-lg">
        {query.isPending && query.data === undefined ? (
          <p className="muted body-sm" role="status">
            {t('aiLoading')}
          </p>
        ) : analysis ? (
          <AiReportCard analysis={analysis} title={title} />
        ) : (
          allowed ? null : <p className="muted body-sm">{t('aiNone')}</p>
        )}

        {allowed ? (
          <div className="stack">
            <div className="ai-status" role="status" aria-live="polite">
              {pending ? (
                <span className="ai-progress">
                  <Spinner small />
                  <span>{t('aiGenerating')}</span>
                </span>
              ) : null}
            </div>
            {mutation.isError ? (
              <p className="field-error" role="alert">
                {t(aiErrorKey(mutation.error))}
              </p>
            ) : null}
            {query.isPending && query.data === undefined ? null : (
              <div className="row-wrap">
                <button
                  type="button"
                  className={`btn ${analysis ? 'btn-outlined' : 'btn-filled'}`}
                  style={{ minHeight: 'var(--touch)' }}
                  disabled={pending || exhausted}
                  onClick={start}
                >
                  {analysis ? <RefreshCw size={20} aria-hidden /> : <Sparkles size={20} aria-hidden />}
                  {analysis ? t('aiRegenerate') : t('aiGenerate')}
                </button>
              </div>
            )}
            <p className="help">{exhausted ? t('aiQuotaNone', { limit: cfg.dailyLimit }) : t('aiQuotaLeft', { remaining: cfg.remaining, limit: cfg.dailyLimit })}</p>
          </div>
        ) : null}
      </div>
      {allowed ? <ConsentDialog open={asking} busy={consent.isPending} error={consent.error} onAccept={accept} onClose={() => setAsking(false)} /> : null}
    </SectionCard>
  );
}
