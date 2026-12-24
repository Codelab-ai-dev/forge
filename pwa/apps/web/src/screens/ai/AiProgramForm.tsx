import {ScienceLink} from '../Science.tsx';
import type { ProgramDto } from '@forge/domain';
import { Sparkles } from 'lucide-react';
import { useState, type ReactNode } from 'react';
import { useAiConfig, useGenerateProgram, useSetConsent } from '../../api/aiQueries.ts';
import { useI18n } from '../../i18n/index.tsx';
import { Spinner } from '../../ui/components.tsx';
import { ConsentDialog } from './ConsentDialog.tsx';
import { aiErrorKey } from './errors.ts';
import '../../styles/ai.css';

export const AI_NOTES_MAX = 500;

/**
 * Notes + generate button for an AI-built program, with consent, loading and
 * error states. [extraActions] render next to the button (and next to Retry on error).
 */
export function AiProgramForm({
  submitLabel,
  onCreated,
  extraActions,
}: {
  submitLabel: string;
  onCreated: (program: ProgramDto) => void;
  extraActions?: ReactNode;
}) {
  const { t, locale } = useI18n();
  const config = useAiConfig();
  const consent = useSetConsent();
  const generate = useGenerateProgram();
  const [notes, setNotes] = useState('');
  const [asking, setAsking] = useState(false);
  const cfg = config.data;
  const pending = generate.isPending;
  const exhausted = cfg != null && cfg.remaining <= 0;

  const run = () => generate.mutate({ locale, notes: notes.trim() === '' ? null : notes.trim() }, { onSuccess: onCreated });
  const start = () => {
    if (cfg && !cfg.consented) {
      consent.reset();
      setAsking(true);
    } else run();
  };

  return (
    <div className="stack-lg">
      <ScienceLink /><div className="field">
        <label htmlFor="ai-program-notes">{t('aiProgramNotes')}</label>
        <textarea
          id="ai-program-notes"
          className="input textarea"
          rows={3}
          maxLength={AI_NOTES_MAX}
          value={notes}
          disabled={pending}
          onChange={(e) => setNotes(e.target.value)}
          aria-describedby="ai-program-notes-help"
        />
        <span className="help" id="ai-program-notes-help">
          {t('aiProgramNotesHelp', { count: notes.length })}
        </span>
      </div>
      <div className="ai-status" role="status" aria-live="polite">
        {pending ? (
          <span className="ai-progress">
            <Spinner small />
            <span>{t('aiGeneratingProgram')}</span>
          </span>
        ) : null}
      </div>
      {generate.isError ? (
        <p className="field-error" role="alert">
          {t(aiErrorKey(generate.error))}
        </p>
      ) : null}
      <div className="row-wrap ai-program-actions">
        <button type="button" className="btn btn-filled" style={{ minHeight: 'var(--touch)' }} disabled={pending || exhausted || !cfg} onClick={start}>
          {pending ? <Spinner small /> : <Sparkles size={20} aria-hidden />}
          {generate.isError ? t('aiProgramRetry') : submitLabel}
        </button>
        {extraActions}
      </div>
      {cfg ? <p className="help">{exhausted ? t('aiQuotaNone', { limit: cfg.dailyLimit }) : t('aiQuotaLeft', { remaining: cfg.remaining, limit: cfg.dailyLimit })}</p> : null}
      <ConsentDialog
        open={asking}
        busy={consent.isPending}
        error={consent.error}
        onClose={() => setAsking(false)}
        onAccept={() =>
          consent.mutate(true, {
            onSuccess: () => {
              setAsking(false);
              run();
            },
          })
        }
      />
    </div>
  );
}
