import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react';
import { createMemoryRouter, RouterProvider } from 'react-router';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { keys } from '../src/api/queries.ts';
import en from '../src/i18n/web.mcp.en.json';
import es from '../src/i18n/es.json';
import mcpEs from '../src/i18n/web.mcp.es.json';
import { I18nProvider } from '../src/i18n/index.tsx';
import { safeNext } from '../src/screens/Auth.tsx';
import { ConnectionsScreen, OAuthConsentScreen } from '../src/screens/Connections.tsx';
import { ToastProvider } from '../src/ui/toast.tsx';

const calls: { method: string; path: string; body: any }[] = [];
let responses: Record<string, { status: number; body: unknown }> = {};
const assign = vi.fn();
const replace = vi.fn();

beforeEach(() => {
  calls.length = 0;
  responses = {};
  assign.mockReset();
  replace.mockReset();
  window.scrollTo = () => {};
  vi.stubGlobal('location', { ...window.location, origin: 'https://forgetr.site', assign, replace });
  HTMLDialogElement.prototype.showModal ??= function (this: HTMLDialogElement) {
    this.open = true;
  };
  HTMLDialogElement.prototype.close ??= function (this: HTMLDialogElement) {
    this.open = false;
  };
  vi.stubGlobal('fetch', async (input: string, init: RequestInit = {}) => {
    const u = new URL(String(input), 'http://x');
    const method = init.method ?? 'GET';
    calls.push({ method, path: u.pathname + u.search, body: init.body ? JSON.parse(String(init.body)) : undefined });
    const r = responses[`${method} ${u.pathname}`] ?? { status: 200, body: null };
    return new Response(JSON.stringify(r.body), { status: r.status, headers: { 'content-type': 'application/json' } });
  });
});
afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

function open(path: string, element: React.ReactNode, signedIn = true) {
  const qc = new QueryClient({ defaultOptions: { queries: { staleTime: Infinity, retry: false } } });
  qc.setQueryData(keys.me, signedIn ? { user: { id: 'u', email: 'ana@example.com', isCoach: false }, athlete: { id: 'a' } } : null);
  const router = createMemoryRouter(
    [
      { path: '/oauth/authorize', element },
      { path: '/profile/connections', element },
      { path: '/login', element: <p>login</p> },
    ],
    { initialEntries: [path] },
  );
  render(
    <QueryClientProvider client={qc}>
      <I18nProvider locale="es">
        <ToastProvider>
          <RouterProvider router={router} />
        </ToastProvider>
      </I18nProvider>
    </QueryClientProvider>,
  );
  return router;
}

const AUTH = '/oauth/authorize?client_id=fc_1&redirect_uri=https%3A%2F%2Fclaude.ai%2Fcb&response_type=code&code_challenge=abc&code_challenge_method=S256&state=s1&scope=forge.read';

describe('OAuth consent', () => {
  it('asks a signed-out user to sign in and comes back afterwards', async () => {
    const router = open(AUTH, <OAuthConsentScreen />, false);
    fireEvent.click(screen.getByRole('link', { name: es.authLoginTitle }));
    await waitFor(() => expect(router.state.location.pathname).toBe('/login'));
    expect(safeNext(new URLSearchParams(router.state.location.search).get('next'))).toBe(AUTH);
  });

  it('shows who asks, what it can do, and sends the answer back', async () => {
    responses['GET /api/oauth/authorize'] = { status: 200, body: { clientName: 'Claude', redirectHost: 'https://claude.ai', scopes: ['forge.read'] } };
    responses['POST /api/oauth/authorize'] = { status: 200, body: { redirectTo: 'https://claude.ai/cb?code=x&state=s1' } };
    open(AUTH, <OAuthConsentScreen />);
    expect(await screen.findByRole('heading', { name: mcpEs.mcpConsentTitle.replace('{name}', 'Claude') })).toBeTruthy();
    expect(screen.getByText(mcpEs.mcpScopeRead)).toBeTruthy();
    expect(screen.queryByText(mcpEs.mcpScopeDrafts)).toBeNull();
    expect(screen.getByText('Cuenta: ana@example.com')).toBeTruthy();
    fireEvent.click(screen.getByRole('button', { name: es.mcpConsentAllow }));
    await waitFor(() => expect(assign).toHaveBeenCalledWith('https://claude.ai/cb?code=x&state=s1'));
    expect(calls.find((c) => c.method === 'POST')!.body).toMatchObject({ clientId: 'fc_1', redirectUri: 'https://claude.ai/cb', codeChallenge: 'abc', state: 's1', approve: true });
  });

  it('never redirects for an unknown app', async () => {
    responses['GET /api/oauth/authorize'] = { status: 400, body: { error: 'unknown_client', message: 'x' } };
    open(AUTH, <OAuthConsentScreen />);
    expect(await screen.findByText(mcpEs.mcpErrUnknownClient)).toBeTruthy();
    expect(assign).not.toHaveBeenCalled();
    expect(replace).not.toHaveBeenCalled();
  });

  it('safeNext only accepts the consent screen', () => {
    expect(safeNext('/oauth/authorize?client_id=x')).toBe('/oauth/authorize?client_id=x');
    expect(safeNext('https://evil.example')).toBeNull();
    expect(safeNext('//evil.example/oauth/authorize?')).toBeNull();
    expect(safeNext('/home')).toBeNull();
    expect(safeNext(null)).toBeNull();
  });
});

describe('connections screen', () => {
  it('shows the address, lists connections and disconnects after confirming', async () => {
    responses['GET /api/mcp/connections'] = {
      status: 200,
      body: [{ id: 'c1', name: 'Claude', kind: 'oauth', scopes: ['forge.read', 'forge.drafts'], createdAt: '2026-12-20T10:00:00Z', lastUsedAt: null }],
    };
    open('/profile/connections', <ConnectionsScreen />);
    expect((screen.getByLabelText(es.mcpServerUrl) as HTMLInputElement).value).toBe('https://forgetr.site/mcp');
    expect(await screen.findByText('Claude')).toBeTruthy();
    expect(screen.getByText(es.mcpKindOauth)).toBeTruthy();
    fireEvent.click(screen.getByRole('button', { name: es.mcpDisconnect }));
    fireEvent.click(within(screen.getByRole('dialog')).getByRole('button', { name: es.mcpDisconnect }));
    await waitFor(() => expect(calls.some((c) => c.method === 'DELETE' && c.path === '/api/mcp/connections/c1')).toBe(true));
  });

  it('creates a key and shows it once', async () => {
    responses['GET /api/mcp/connections'] = { status: 200, body: [] };
    responses['POST /api/mcp/keys'] = {
      status: 201,
      body: { token: 'forge_pat_secret', connection: { id: 'k1', name: 'Muse', kind: 'key', scopes: ['forge.read', 'forge.drafts'], createdAt: '2026-12-20T10:00:00Z', lastUsedAt: null } },
    };
    open('/profile/connections', <ConnectionsScreen />);
    fireEvent.change(screen.getByLabelText(es.mcpKeyName), { target: { value: 'Muse' } });
    fireEvent.click(screen.getByRole('button', { name: es.mcpKeyCreate }));
    const dialog = await screen.findByRole('dialog');
    expect((within(dialog).getByLabelText('Muse') as HTMLInputElement).value).toBe('forge_pat_secret');
    expect(calls.find((c) => c.method === 'POST')!.body).toEqual({ name: 'Muse' });
  });

  it('has the same keys in both languages', () => {
    expect(Object.keys(en).sort()).toEqual(Object.keys(mcpEs).sort());
  });
});
