import { CircleHelp, ExternalLink } from 'lucide-react';
import { useState } from 'react';
import { useExercises, useMobility } from '../../api/queries.ts';
import { useI18n } from '../../i18n/index.tsx';
import { Dialog } from '../../ui/components.tsx';

/**
 * Video search for an exercise. A search instead of a fixed video: it never goes stale
 * and also works for custom exercises. Always in Spanish, the language of the library.
 */
export const videoSearchUrl = (name: string) =>
  `https://www.youtube.com/results?search_query=${encodeURIComponent(`${name} técnica ejercicio`)}`;

/**
 * "How to do it" button of an exercise: opens its instructions (available offline
 * once the library is cached) and a link to example videos.
 */
export function ExerciseGuide({ exerciseId, name, isMobility = false }: { exerciseId: string; name: string; isMobility?: boolean }) {
  const { t } = useI18n();
  const [open, setOpen] = useState(false);
  return (
    <>
      <button type="button" className="chip guide-chip" aria-haspopup="dialog" aria-label={t('guideOpenFor', { name })} onClick={() => setOpen(true)}>
        <CircleHelp size={18} aria-hidden />
        {t('guideOpen')}
      </button>
      <Dialog
        open={open}
        onClose={() => setOpen(false)}
        title={name}
        sheet
        actions={
          <button type="button" className="btn btn-text" onClick={() => setOpen(false)}>
            {t('actionClose')}
          </button>
        }
      >
        <div className="stack-lg">
          {isMobility ? <MobilityText id={exerciseId} /> : <StrengthText id={exerciseId} />}
          <div className="stack">
            <a className="btn btn-tonal btn-block" href={videoSearchUrl(name)} target="_blank" rel="noopener noreferrer">
              <ExternalLink size={20} aria-hidden />
              {t('guideVideos')}
            </a>
            <p className="help">{t('guideVideosHint')}</p>
          </div>
        </div>
      </Dialog>
    </>
  );
}

function StrengthText({ id }: { id: string }) {
  const query = useExercises();
  return <GuideText pending={query.isPending} instructions={query.data?.find((x) => x.id === id)?.instructions} />;
}

function MobilityText({ id }: { id: string }) {
  const query = useMobility();
  const e = query.data?.find((x) => x.id === id);
  return <GuideText pending={query.isPending} instructions={e?.instructions} errors={e?.commonErrors} />;
}

function GuideText({ pending, instructions, errors }: { pending: boolean; instructions?: string | null; errors?: string | null }) {
  const { t } = useI18n();
  if (!instructions) {
    return (
      <p className="muted" role="status">
        {pending ? t('guideLoading') : t('guideNone')}
      </p>
    );
  }
  return (
    <div className="stack">
      <p style={{ whiteSpace: 'pre-line' }}>{instructions}</p>
      {errors ? (
        <>
          <h3 className="overline">{t('commonErrors')}</h3>
          <p style={{ whiteSpace: 'pre-line' }}>{errors}</p>
        </>
      ) : null}
    </div>
  );
}
