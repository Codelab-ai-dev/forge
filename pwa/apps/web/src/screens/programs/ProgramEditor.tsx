import type { ProgramDocument } from '@forge/domain';
import { CloudOff, Save, SearchX, TriangleAlert } from 'lucide-react';
import { useCallback, useEffect, useMemo, useReducer, useRef, useState, useSyncExternalStore } from 'react';
import { useBlocker, useParams } from 'react-router';
import { describeServerIssue } from './serverIssue.ts';
import { ApiError, NetworkError } from '../../api/http.ts';
import { useProgramDocument, useSaveProgram } from '../../api/programQueries.ts';
import { useMe, useProgram } from '../../api/queries.ts';
import { useI18n } from '../../i18n/index.tsx';
import { AppBar, ConfirmDialog, EmptyState, ErrorView, Spinner } from '../../ui/components.tsx';
import { useToast } from '../../ui/toast.tsx';
import '../../styles/programs.css';
import { editorReducer, initEditor, isDirty, issuesByPath, validateDocument, type IssueSection } from './editorLogic.ts';
import { GeneralSection } from './GeneralSection.tsx';
import { PhasesSection } from './PhasesSection.tsx';
import { SessionsSection } from './SessionsSection.tsx';

const subscribeOnline = (cb: () => void) => {
  window.addEventListener('online', cb);
  window.addEventListener('offline', cb);
  return () => {
    window.removeEventListener('online', cb);
    window.removeEventListener('offline', cb);
  };
};
const useOnline = () => useSyncExternalStore(subscribeOnline, () => navigator.onLine, () => true);

const SECTIONS: IssueSection[] = ['general', 'phases', 'sessions'];

export function ProgramEditorScreen() {
  const { id = '' } = useParams();
  const { t } = useI18n();
  const me = useMe();
  const online = useOnline();
  const doc = useProgramDocument(id);
  const fallback = me.data?.athlete ? '/profile/programs' : '/coach/programs';
  const back = typeof window !== 'undefined' && window.history.length > 1 ? true : fallback;

  let body;
  if (doc.data !== undefined) body = <Editor key={id} id={id} initial={doc.data} reload={async () => (await doc.refetch()).data} online={online} />;
  else if (!online && doc.fetchStatus === 'paused') {
    body = <EmptyState icon={CloudOff} title={t('editorOfflineTitle')} body={t('editorOfflineBody')} />;
  } else if (doc.isError) {
    const notFound = doc.error instanceof ApiError && doc.error.status === 404;
    body = notFound ? (
      <EmptyState icon={SearchX} title={t('notFound')} />
    ) : doc.error instanceof NetworkError ? (
      <EmptyState icon={CloudOff} title={t('editorOfflineTitle')} body={t('editorOfflineBody')} action={<button type="button" className="btn btn-outlined" onClick={() => void doc.refetch()}>{t('actionRetry')}</button>} />
    ) : (
      <ErrorView error={doc.error} onRetry={() => void doc.refetch()} />
    );
  } else body = <Spinner />;

  if (doc.data !== undefined) return body;
  return (
    <>
      <AppBar title={t('editorTitle')} back={back} />
      <main className="page no-nav">{body}</main>
    </>
  );
}

function Editor({ id, initial, reload, online }: { id: string; initial: ProgramDocument; reload: () => Promise<ProgramDocument | undefined>; online: boolean }) {
  const i18n = useI18n();
  const { t } = i18n;
  const toast = useToast();
  const me = useMe();
  const program = useProgram(id);
  const save = useSaveProgram(id);
  const [state, dispatch] = useReducer(editorReducer, initial, initEditor);
  const [section, setSection] = useState<IssueSection>('general');
  const [error, setError] = useState<string | null>(null);
  const dirty = isDirty(state);
  const issues = useMemo(() => validateDocument(state.doc), [state.doc]);
  const byPath = useMemo(() => issuesByPath(issues), [issues]);
  const counts = useMemo(() => Object.fromEntries(SECTIONS.map((s) => [s, issues.filter((i) => i.section === s).length])) as Record<IssueSection, number>, [issues]);
  const latest = useRef(state.doc);
  latest.current = state.doc;

  // Leaving with unsaved edits: in-app navigation and tab close.
  const blocker = useBlocker(({ currentLocation, nextLocation }) => dirty && currentLocation.pathname !== nextLocation.pathname);
  useEffect(() => {
    if (!dirty) return;
    const handler = (e: BeforeUnloadEvent) => {
      e.preventDefault();
      e.returnValue = '';
    };
    window.addEventListener('beforeunload', handler);
    return () => window.removeEventListener('beforeunload', handler);
  }, [dirty]);

  const onSave = useCallback(async () => {
    if (issues.length > 0) {
      setSection(issues[0]!.section);
      setError(null);
      toast(t('editorFixIssues', { count: issues.length }));
      return;
    }
    const sent = state.doc;
    setError(null);
    try {
      await save.mutateAsync(sent);
    } catch (e) {
      // Edits stay in the form; only the banner changes.
      setError(e instanceof NetworkError ? t('needsConnection') : e instanceof ApiError && e.code === 'invalid_program' ? (e.issue ? describeServerIssue(e.issue, t as (k: string, v?: Record<string, string | number>) => string) : t('editorServerUnknown')) : t('saveFailed', { error: e instanceof Error ? e.message : String(e) }));
      return;
    }
    // Reload to pick up the ids the server gave to new sessions.
    let fresh: ProgramDocument | undefined;
    try {
      fresh = await reload();
    } catch {
      fresh = undefined;
    }
    if (latest.current === sent) dispatch({ type: 'reset', doc: fresh ?? sent });
    else dispatch({ type: 'saved', baseline: sent }); // edited while saving: keep those edits
    toast(t('editorSaved'));
  }, [issues, state.doc, save, reload, toast, t]);

  const active = program.data?.program.status === 'active';
  const fallback = me.data?.athlete ? '/profile/programs' : '/coach/programs';
  const tabs = SECTIONS.map((s) => ({ key: s, label: t(s === 'general' ? 'editorTabGeneral' : s === 'phases' ? 'editorTabPhases' : 'editorTabSessions') }));

  return (
    <>
      <AppBar title={state.doc.name.trim() || t('editorTitle')} back={window.history.length > 1 ? true : fallback} />
      {!online ? (
        <div className="banner warn" role="status">
          <CloudOff size={18} aria-hidden />
          <span className="grow">{t('editorOfflineEditing')}</span>
        </div>
      ) : null}
      <main className="page with-bar pe-page">
        {active ? (
          <p className="pe-note" role="note">
            {t('editorActiveNote')}
          </p>
        ) : null}
        {error ? (
          <div className="pe-error" role="alert">
            <TriangleAlert size={20} aria-hidden />
            <span className="grow">
              <strong>{t('editorSaveFailed')}</strong>
              <br />
              {error}
            </span>
          </div>
        ) : null}
        <div className="tabs pe-tabs" role="tablist" aria-label={t('editorTitle')}>
          {tabs.map((tab) => (
            <button key={tab.key} type="button" role="tab" id={`pe-tab-${tab.key}`} aria-selected={section === tab.key} aria-controls="pe-panel" onClick={() => setSection(tab.key)}>
              {tab.label}
              {counts[tab.key] > 0 ? <span className="pe-badge" aria-label={t('editorIssueCount', { count: counts[tab.key] })}>{counts[tab.key]}</span> : null}
            </button>
          ))}
        </div>
        <div id="pe-panel" role="tabpanel" aria-labelledby={`pe-tab-${section}`} className="stack-lg">
          {section === 'general' ? (
            <GeneralSection doc={state.doc} dispatch={dispatch} issues={byPath} />
          ) : section === 'phases' ? (
            <PhasesSection doc={state.doc} dispatch={dispatch} issues={byPath} />
          ) : (
            <SessionsSection doc={state.doc} dispatch={dispatch} issues={byPath} />
          )}
        </div>
      </main>
      <div className="action-bar">
        <div className="action-bar-inner row">
          <span className="grow body-sm muted" role="status">
            {save.isPending ? t('editorSaving') : dirty ? t('editorUnsaved') : t('editorUpToDate')}
          </span>
          <button type="button" className="btn btn-filled" disabled={!dirty || save.isPending || !online} onClick={() => void onSave()}>
            {save.isPending ? <Spinner small /> : <Save size={20} aria-hidden />}
            {t('actionSave')}
          </button>
        </div>
      </div>
      <ConfirmDialog
        open={blocker.state === 'blocked'}
        title={t('editorLeaveTitle')}
        body={t('editorLeaveBody')}
        confirmLabel={t('editorLeaveConfirm')}
        danger
        onCancel={() => blocker.reset?.()}
        onConfirm={() => blocker.proceed?.()}
      />
    </>
  );
}
