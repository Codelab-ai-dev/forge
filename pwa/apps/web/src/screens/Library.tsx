import type { ExerciseDto, MobilityExerciseDto } from '@forge/domain';
import { Search, SearchX } from 'lucide-react';
import { Link, useParams, useSearchParams } from 'react-router';
import { useExercises, useMobility } from '../api/queries.ts';
import { useI18n } from '../i18n/index.tsx';
import { label } from '../i18n/labels.ts';
import { AppBar, AsyncView, EmptyState, SectionCard } from '../ui/components.tsx';

type Tab = 'strength' | 'mobility';

export function LibraryScreen() {
  const i18n = useI18n();
  const { t } = i18n;
  // Tab and search live in the URL so "back" from a detail keeps them.
  const [params, setParams] = useSearchParams();
  const tab: Tab = params.get('tab') === 'mobility' ? 'mobility' : 'strength';
  const query = params.get('q') ?? '';
  const update = (patch: Record<string, string>) => setParams({ tab, q: query, ...patch }, { replace: true });
  const matches = (name: string) => query.trim() === '' || name.toLowerCase().includes(query.trim().toLowerCase());
  const exercises = useExercises();
  const mobility = useMobility();

  return (
    <>
      <AppBar title={t('libraryTitle')} back="/profile" />
      <div className="tabs" role="tablist" style={{ maxWidth: 'var(--content-max)', margin: '0 auto' }}>
        {(['strength', 'mobility'] as const).map((x) => (
          <button
            key={x}
            type="button"
            role="tab"
            id={`tab-${x}`}
            aria-selected={tab === x}
            aria-controls="library-panel"
            onClick={() => update({ tab: x })}
          >
            {x === 'strength' ? t('libraryStrength') : t('libraryMobility')}
          </button>
        ))}
      </div>
      <main className="page" id="library-panel" role="tabpanel" aria-labelledby={`tab-${tab}`}>
        <div className="field" style={{ position: 'relative' }}>
          <label htmlFor="library-search" className="sr-only">
            {t('search')}
          </label>
          <Search size={20} aria-hidden className="muted" style={{ position: 'absolute', left: 12, top: 14 }} />
          <input
            id="library-search"
            type="search"
            className="input"
            style={{ paddingLeft: 40 }}
            placeholder={t('search')}
            value={query}
            onChange={(e) => update({ q: e.target.value })}
          />
        </div>
        {tab === 'strength' ? (
          <AsyncView query={exercises}>
            {(list) => (
              <ItemList
                items={list.filter((e) => matches(e.name))}
                render={(e: ExerciseDto) => ({
                  to: `/profile/library/exercise/${e.id}`,
                  title: e.name,
                  subtitle: e.primaryMuscles.map((m) => label(i18n, 'muscle', m)).join(', '),
                  trailing: label(i18n, 'bodyRegion', e.bodyRegion),
                })}
              />
            )}
          </AsyncView>
        ) : (
          <AsyncView query={mobility}>
            {(list) => (
              <ItemList
                items={list.filter((e) => matches(e.name))}
                render={(e: MobilityExerciseDto) => ({
                  to: `/profile/library/mobility/${e.id}`,
                  title: e.name,
                  subtitle: `${e.zone} · ${e.initialDosage}`,
                })}
              />
            )}
          </AsyncView>
        )}
      </main>
    </>
  );
}

function ItemList<T extends { id: string }>({
  items,
  render,
}: {
  items: T[];
  render: (item: T) => { to: string; title: string; subtitle: string; trailing?: string };
}) {
  const { t } = useI18n();
  if (items.length === 0) return <EmptyState icon={SearchX} title={t('notFound')} />;
  return (
    <ul className="list-card" style={{ listStyle: 'none', padding: 0, margin: 0 }}>
      {items.map((item) => {
        const r = render(item);
        return (
          <li key={item.id}>
            <Link className="list-item" to={r.to}>
              <span className="grow">
                <span style={{ display: 'block' }}>{r.title}</span>
                <span className="muted body-sm">{r.subtitle}</span>
              </span>
              {r.trailing ? <span className="overline">{r.trailing}</span> : null}
            </Link>
          </li>
        );
      })}
    </ul>
  );
}

function Line({ label: name, value }: { label: string; value: string }) {
  return (
    <div style={{ marginBottom: 'var(--space-2)' }}>
      <dt className="body-sm muted">{name}</dt>
      <dd style={{ margin: 0 }}>{value}</dd>
    </div>
  );
}

export function ExerciseDetailScreen() {
  const { id } = useParams();
  const i18n = useI18n();
  const { t } = i18n;
  const query = useExercises();
  const e = query.data?.find((x) => x.id === id);
  return (
    <>
      <AppBar title={e?.name ?? ''} back />
      <main className="page">
        <AsyncView query={query}>
          {() =>
            !e ? (
              <EmptyState icon={SearchX} title={t('notFound')} />
            ) : (
              <>
                <SectionCard title={t('libraryDetails')}>
                  <dl style={{ margin: 0 }}>
                    <Line label={t('primaryMuscles')} value={e.primaryMuscles.map((m) => label(i18n, 'muscle', m)).join(', ')} />
                    {e.secondaryMuscles.length > 0 ? (
                      <Line label={t('secondaryMuscles')} value={e.secondaryMuscles.map((m) => label(i18n, 'muscle', m)).join(', ')} />
                    ) : null}
                    <Line label={t('loadRecording')} value={label(i18n, 'loadType', e.loadType)} />
                    {e.isUnilateral ? <Line label={t('unilateral')} value={t('unilateralHint')} /> : null}
                    <Line label={t('oneRepMaxEstimate')} value={e.allowsOneRepMaxEstimate ? t('oneRepMaxAllowed') : t('oneRepMaxNotAllowed')} />
                  </dl>
                </SectionCard>
                {e.instructions ? (
                  <SectionCard title={t('instructions')}>
                    <p>{e.instructions}</p>
                  </SectionCard>
                ) : null}
              </>
            )
          }
        </AsyncView>
      </main>
    </>
  );
}

export function MobilityDetailScreen() {
  const { id } = useParams();
  const i18n = useI18n();
  const { t } = i18n;
  const query = useMobility();
  const e = query.data?.find((x) => x.id === id);
  return (
    <>
      <AppBar title={e?.name ?? ''} back />
      <main className="page">
        <AsyncView query={query}>
          {() =>
            !e ? (
              <EmptyState icon={SearchX} title={t('notFound')} />
            ) : (
              <>
                {(
                  [
                    [t('libraryDetails'), `${e.description}\n\n${t('zone')}: ${e.zone} · ${t('level')}: ${label(i18n, 'mobilityLevel', e.level)}`],
                    [t('instructions'), e.instructions],
                    [t('initialDosage'), e.initialDosage],
                    [t('commonErrors'), e.commonErrors],
                    [t('variants'), e.variants],
                    ...(e.sourceReference ? [[t('reference'), e.sourceReference]] : []),
                  ] as [string, string][]
                ).map(([title, text]) => (
                  <SectionCard key={title} title={title}>
                    <p style={{ whiteSpace: 'pre-line' }}>{text}</p>
                  </SectionCard>
                ))}
              </>
            )
          }
        </AsyncView>
      </main>
    </>
  );
}
