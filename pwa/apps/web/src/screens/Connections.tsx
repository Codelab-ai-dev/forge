import type { CreateMcpKeyResponse, McpConnectionDto, McpScope, MeResponse, OAuthAuthorizeAnswer, OAuthAuthorizeInfo } from '@forge/domain';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { Check, Copy, KeyRound, Plug, ShieldCheck, Trash2 } from 'lucide-react';
import { useEffect, useState } from 'react';
import { Link, useLocation } from 'react-router';
import { ApiError, del, get, NetworkError, post } from '../api/http.ts';
import { useMe } from '../api/queries.ts';
import { useI18n } from '../i18n/index.tsx';
import { AppBar, ConfirmDialog, Dialog, EmptyState, ErrorView, SectionCard, Spinner, StatusPill } from '../ui/components.tsx';
import { useToast } from '../ui/toast.tsx';

const connectionsKey = ['mcp', 'connections'] as const;

const errorText = (t: (k: never, v?: Record<string, string>) => string, e: unknown) => {
  const tr = t as (k: string, v?: Record<string, string>) => string;
  if (e instanceof NetworkError) return tr('needsConnection');
  if (e instanceof ApiError && e.code === 'unknown_client') return tr('mcpErrUnknownClient');
  if (e instanceof ApiError && e.code === 'bad_redirect') return tr('mcpErrBadRedirect');
  if (e instanceof ApiError && e.code === 'too_many_keys') return tr('mcpErrTooManyKeys');
  return tr('saveFailed', { error: e instanceof Error ? e.message : String(e) });
};

function CopyField({ id, label, value }: { id: string; label: string; value: string }) {
  const { t } = useI18n();
  const [copied, setCopied] = useState(false);
  const copy = async () => {
    try {
      await navigator.clipboard.writeText(value);
      setCopied(true);
      setTimeout(() => setCopied(false), 2000);
    } catch {
      (document.getElementById(id) as HTMLInputElement | null)?.select();
    }
  };
  return (
    <div className="field">
      <label htmlFor={id}>{label}</label>
      <div className="row" style={{ gap: 'var(--space-2)' }}>
        <input id={id} className="input grow tabular" readOnly value={value} onFocus={(e) => e.target.select()} style={{ minWidth: 0 }} />
        <button type="button" className="btn btn-tonal" onClick={() => void copy()} aria-label={t('mcpCopy')}>
          {copied ? <Check size={18} aria-hidden /> : <Copy size={18} aria-hidden />}
          {copied ? t('mcpCopied') : t('mcpCopy')}
        </button>
      </div>
    </div>
  );
}

const scopeKey = (s: McpScope) => (s === 'forge.read' ? 'mcpScopeRead' : 'mcpScopeDrafts');

/** /profile/connections: the MCP address, how to connect each assistant, and the connections. */
export function ConnectionsScreen() {
  const i18n = useI18n();
  const { t } = i18n;
  const qc = useQueryClient();
  const toast = useToast();
  const list = useQuery({ queryKey: connectionsKey, queryFn: () => get<McpConnectionDto[]>('/api/mcp/connections') });
  const [name, setName] = useState('');
  const [created, setCreated] = useState<CreateMcpKeyResponse | null>(null);
  const [removing, setRemoving] = useState<McpConnectionDto | null>(null);
  const url = `${window.location.origin}/mcp`;
  const createKey = useMutation({
    mutationFn: (n: string) => post<CreateMcpKeyResponse>('/api/mcp/keys', { name: n }),
    onSuccess: (r) => {
      setName('');
      setCreated(r);
      void qc.invalidateQueries({ queryKey: connectionsKey });
    },
    onError: (e) => toast(errorText(t as never, e)),
  });
  const remove = useMutation({
    mutationFn: (id: string) => del(`/api/mcp/connections/${id}`),
    onSuccess: () => {
      toast(t('mcpDisconnected'));
      void qc.invalidateQueries({ queryKey: connectionsKey });
    },
    onError: (e) => toast(errorText(t as never, e)),
  });
  const when = (iso: string) => new Intl.DateTimeFormat(i18n.locale, { dateStyle: 'medium', timeStyle: 'short' }).format(new Date(iso));

  return (
    <>
      <AppBar title={t('mcpTitle')} back="/profile" />
      <main className="page stack-lg">
        <p className="body-sm">{t('mcpIntro')}</p>
        <SectionCard title={t('mcpServerTitle')}>
          <div className="stack">
            <CopyField id="mcp-url" label={t('mcpServerUrl')} value={url} />
            <ul className="body-sm stack" style={{ margin: 0, paddingLeft: 'var(--space-4)' }}>
              <li>{t('mcpHowClaude')}</li>
              <li>{t('mcpHowChatGpt')}</li>
              <li className="stack" style={{ gap: 'var(--space-1)' }}>
                <span>{t('mcpHowCli')}</span>
                <code className="mcp-cmd">claude mcp add --transport http forge {url}</code>
                <code className="mcp-cmd">gemini mcp add --transport http forge {url}</code>
              </li>
              <li>{t('mcpHowKey')}</li>
            </ul>
            <p className="muted body-sm">{t('mcpPrivacy')}</p>
          </div>
        </SectionCard>

        <SectionCard title={t('mcpConnectionsTitle')}>
          {list.isPending ? (
            <Spinner />
          ) : list.isError ? (
            <ErrorView error={list.error} onRetry={() => void list.refetch()} />
          ) : list.data.length === 0 ? (
            <EmptyState icon={Plug} title={t('mcpNone')} />
          ) : (
            <ul className="stack" style={{ listStyle: 'none', margin: 0, padding: 0 }}>
              {list.data.map((c) => (
                <li key={c.id} className="row" style={{ alignItems: 'flex-start', gap: 'var(--space-3)' }}>
                  {c.kind === 'key' ? <KeyRound size={22} aria-hidden className="muted" /> : <Plug size={22} aria-hidden className="muted" />}
                  <div className="grow stack" style={{ gap: 'var(--space-1)', minWidth: 0, overflowWrap: 'anywhere' }}>
                    <strong>{c.name}</strong>
                    <div className="row-wrap">
                      <StatusPill tone="muted">{c.kind === 'key' ? t('mcpKindKey') : t('mcpKindOauth')}</StatusPill>
                      {c.scopes.includes('forge.drafts') ? <StatusPill tone="accent">{t('mcpScopeDraftsShort')}</StatusPill> : null}
                    </div>
                    <span className="muted body-sm">
                      {t('mcpCreated', { date: when(c.createdAt) })} · {c.lastUsedAt ? t('mcpLastUsed', { date: when(c.lastUsedAt) }) : t('mcpNeverUsed')}
                    </span>
                  </div>
                  <button type="button" className="btn btn-text" onClick={() => setRemoving(c)} disabled={remove.isPending}>
                    <Trash2 size={18} aria-hidden />
                    {t('mcpDisconnect')}
                  </button>
                </li>
              ))}
            </ul>
          )}
        </SectionCard>

        <SectionCard title={t('mcpKeysTitle')}>
          <form
            className="stack"
            onSubmit={(e) => {
              e.preventDefault();
              if (name.trim()) createKey.mutate(name.trim());
            }}
          >
            <p className="body-sm muted">{t('mcpKeysBody')}</p>
            <div className="field">
              <label htmlFor="mcp-key-name">{t('mcpKeyName')}</label>
              <input id="mcp-key-name" className="input" maxLength={60} value={name} placeholder="Muse" onChange={(e) => setName(e.target.value)} />
            </div>
            <button type="submit" className="btn btn-tonal" disabled={!name.trim() || createKey.isPending} style={{ alignSelf: 'flex-start' }}>
              {createKey.isPending ? <Spinner small /> : <KeyRound size={18} aria-hidden />}
              {t('mcpKeyCreate')}
            </button>
          </form>
        </SectionCard>
      </main>

      <Dialog
        open={created != null}
        onClose={() => setCreated(null)}
        title={t('mcpKeyCreatedTitle')}
        actions={
          <button type="button" className="btn btn-filled" onClick={() => setCreated(null)}>
            {t('mcpKeySaved')}
          </button>
        }
      >
        {created ? (
          <div className="stack">
            <p className="body-sm">{t('mcpKeyCreatedBody')}</p>
            <CopyField id="mcp-key" label={created.connection.name} value={created.token} />
            <p className="muted body-sm">{t('mcpKeyHeader')}</p>
          </div>
        ) : null}
      </Dialog>
      <ConfirmDialog
        open={removing != null}
        title={t('mcpDisconnectTitle', { name: removing?.name ?? '' })}
        body={t('mcpDisconnectBody')}
        confirmLabel={t('mcpDisconnect')}
        danger
        onCancel={() => setRemoving(null)}
        onConfirm={() => {
          if (removing) remove.mutate(removing.id);
          setRemoving(null);
        }}
      />
    </>
  );
}

/** /oauth/authorize: an assistant asks to connect; the signed-in user allows or denies it. */
export function OAuthConsentScreen() {
  const { t } = useI18n();
  const location = useLocation();
  const me = useMe();
  const search = location.search;
  const signedIn = me.data != null;
  const info = useQuery({
    queryKey: ['oauth', search],
    queryFn: () => get<OAuthAuthorizeInfo>(`/api/oauth/authorize${search}`),
    enabled: signedIn,
    retry: false,
    staleTime: Infinity,
  });
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const errorRedirect = info.data?.errorRedirect;
  useEffect(() => {
    if (errorRedirect) window.location.replace(errorRedirect);
  }, [errorRedirect]);

  const answer = async (approve: boolean) => {
    const q = new URLSearchParams(search);
    const body: OAuthAuthorizeAnswer = {
      clientId: q.get('client_id') ?? '',
      redirectUri: q.get('redirect_uri') ?? '',
      responseType: q.get('response_type') ?? '',
      codeChallenge: q.get('code_challenge') ?? '',
      codeChallengeMethod: q.get('code_challenge_method') ?? '',
      scope: q.get('scope') ?? '',
      state: q.get('state') ?? '',
      resource: q.get('resource') ?? '',
      approve,
    };
    setBusy(true);
    setError(null);
    try {
      const r = await post<{ redirectTo: string }>('/api/oauth/authorize', body);
      window.location.assign(r.redirectTo);
    } catch (e) {
      setBusy(false);
      setError(errorText(t as never, e));
    }
  };

  let body;
  if (me.data === undefined && !me.isError) body = <Spinner />;
  else if (!signedIn) {
    body = (
      <div className="card stack-lg">
        <p>{t('mcpConsentSignIn')}</p>
        <Link className="btn btn-filled" to={`/login?next=${encodeURIComponent(location.pathname + search)}`}>
          {t('authLoginTitle')}
        </Link>
      </div>
    );
  } else if (info.isError) {
    body = <EmptyState icon={ShieldCheck} title={t('mcpConsentInvalid')} body={errorText(t as never, info.error)} />;
  } else if (!info.data || errorRedirect) body = <Spinner />;
  else {
    const d = info.data;
    const user = (me.data as MeResponse).user;
    body = (
      <div className="stack-lg">
        <div className="stack">
          <h1 className="headline-sm">{t('mcpConsentTitle', { name: d.clientName })}</h1>
          <p className="muted body-sm">{t('mcpConsentReturn', { host: d.redirectHost })}</p>
        </div>
        <div className="card stack">
          <strong>{t('mcpConsentCan')}</strong>
          <ul className="body-sm stack" style={{ margin: 0, paddingLeft: 'var(--space-4)' }}>
            {d.scopes.map((s) => (
              <li key={s}>{t(scopeKey(s))}</li>
            ))}
          </ul>
          <strong>{t('mcpConsentCannot')}</strong>
          <p className="body-sm">{t('mcpConsentCannotBody')}</p>
        </div>
        <p className="body-sm muted">{t('mcpConsentPrivacy')}</p>
        <p className="body-sm muted">{t('mcpConsentAccount', { email: user.email })}</p>
        {error ? (
          <p className="field-error" role="alert">
            {error}
          </p>
        ) : null}
        <div className="row-wrap">
          <button type="button" className="btn btn-filled" style={{ minHeight: 'var(--touch)' }} disabled={busy} onClick={() => void answer(true)}>
            {busy ? <Spinner small /> : <ShieldCheck size={20} aria-hidden />}
            {t('mcpConsentAllow')}
          </button>
          <button type="button" className="btn btn-outlined" disabled={busy} onClick={() => void answer(false)}>
            {t('actionCancel')}
          </button>
        </div>
      </div>
    );
  }
  return (
    <main className="page no-nav" style={{ minHeight: '100dvh', maxWidth: 520, paddingTop: 'max(var(--space-6), env(safe-area-inset-top))' }}>
      <p className="brand" aria-hidden>
        FORGE
      </p>
      {body}
    </main>
  );
}
