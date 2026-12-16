import { Search } from 'lucide-react';
import { useDeferredValue, useMemo, useState } from 'react';
import { useExercises, useMobility } from '../../api/queries.ts';
import { useI18n } from '../../i18n/index.tsx';
import { label } from '../../i18n/labels.ts';
import { Dialog, ErrorView, Spinner } from '../../ui/components.tsx';

const fold = (s: string) => s.normalize('NFD').replace(/\p{Diacritic}/gu, '').toLowerCase();
const MAX_SHOWN = 50;

interface Item {
  id: string;
  name: string;
  detail: string;
}

/** Searchable sheet over the exercise library (or the mobility one). */
export function ExercisePicker({ kind, onPick, onClose }: { kind: 'exercise' | 'mobility'; onPick: (id: string) => void; onClose: () => void }) {
  const i18n = useI18n();
  const { t } = i18n;
  const exercises = useExercises();
  const mobility = useMobility();
  const query = kind === 'mobility' ? mobility : exercises;
  const [text, setText] = useState('');
  const deferred = useDeferredValue(text);
  const items = useMemo<Item[]>(() => {
    if (kind === 'mobility') return (mobility.data ?? []).map((m) => ({ id: m.id, name: m.name, detail: `${m.zone} · ${label(i18n, 'mobilityLevel', m.level)}` }));
    return (exercises.data ?? []).map((e) => ({ id: e.id, name: e.name, detail: `${label(i18n, 'bodyRegion', e.bodyRegion)} · ${label(i18n, 'loadType', e.loadType)}` }));
  }, [kind, exercises.data, mobility.data, i18n]);
  const needle = fold(deferred.trim());
  const matches = needle ? items.filter((x) => fold(x.name).includes(needle) || fold(x.detail).includes(needle)) : items;
  return (
    <Dialog open sheet onClose={onClose} title={kind === 'mobility' ? t('editorPickMobility') : t('editorPickExercise')} actions={<button type="button" className="btn btn-text" onClick={onClose}>{t('actionClose')}</button>}>
      <div className="stack">
        <div className="pe-search">
          <Search size={18} aria-hidden />
          <input className="input" type="search" value={text} onChange={(e) => setText(e.target.value)} placeholder={t('search')} aria-label={t('search')} autoComplete="off" />
        </div>
        {query.data === undefined ? (
          query.isError ? <ErrorView error={query.error} onRetry={() => void query.refetch()} /> : <Spinner />
        ) : matches.length === 0 ? (
          <p className="muted body-sm">{t('editorPickEmpty')}</p>
        ) : (
          <ul className="list-card pe-pick" style={{ listStyle: 'none', padding: 0, margin: 0 }}>
            {matches.slice(0, MAX_SHOWN).map((x) => (
              <li key={x.id}>
                <button type="button" className="list-item" onClick={() => onPick(x.id)}>
                  <span className="grow">
                    <span className="title-md" style={{ display: 'block' }}>{x.name}</span>
                    <span className="muted body-sm">{x.detail}</span>
                  </span>
                </button>
              </li>
            ))}
          </ul>
        )}
        {matches.length > MAX_SHOWN ? <p className="muted body-sm">{t('editorPickMore', { count: matches.length - MAX_SHOWN })}</p> : null}
      </div>
    </Dialog>
  );
}
