import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react';
import { createMemoryRouter, RouterProvider } from 'react-router';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { aiKeys } from '../src/api/aiQueries.ts';
import { bundledBlueprints, programKeys } from '../src/api/programQueries.ts';
import { keys } from '../src/api/queries.ts';
import { I18nProvider } from '../src/i18n/index.tsx';
import { EditProfileScreen } from '../src/screens/Profile.tsx';
import { planInputsChanged, profileDefaults } from '../src/screens/ProfileForm.tsx';
import { RedoPlanScreen } from '../src/screens/RedoPlan.tsx';
import { ToastProvider } from '../src/ui/toast.tsx';

const athlete = {
  id: 'a', displayName: 'Ana', birthYear: 1990, heightCm: 170, experienceLevel: 'returning', experienceNotes: null, gymDaysPerWeek: 4,
  cardioBaseline: 'low', currentSport: null, injuryNotes: null, goals: ['strength'], preferredUnit: 'kg',
};
const calls: { method: string; path: string; body: any }[] = [];

beforeEach(() => {
  calls.length = 0;
  window.scrollTo = () => {};
  HTMLDialogElement.prototype.showModal ??= function (this: HTMLDialogElement) {
    this.open = true;
  };
  vi.stubGlobal('fetch', async (input: string, init: RequestInit = {}) => {
    const body = init.body ? JSON.parse(String(init.body)) : undefined;
    const method = init.method ?? 'GET';
    const path = new URL(String(input), 'http://x').pathname;
    if (method !== 'GET') calls.push({ method, path, body });
    const out = path === '/api/athlete' ? { ...athlete, ...body } : path === '/api/programs/import' ? { program: { startDate: body.start }, restarted: false } : null;
    return new Response(JSON.stringify(out), { status: 200, headers: { 'content-type': 'application/json' } });
  });
});
afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

function open(path: string, { goals = ['strength'], active = true } = {}) {
  const qc = new QueryClient({ defaultOptions: { queries: { staleTime: Infinity, retry: false } } });
  qc.setQueryData(keys.me, { user: { id: 'u' }, athlete: { ...athlete, goals } });
  qc.setQueryData(keys.active, active ? { program: { id: 'p', name: 'Plan viejo' }, phases: [], schedule: [] } : null);
  qc.setQueryData(programKeys.blueprints, bundledBlueprints());
  qc.setQueryData(aiKeys.config, { enabled: true, model: 'm', consented: true, dailyLimit: 20, remaining: 20 });
  const router = createMemoryRouter(
    [
      { path: '/profile', element: <p>perfil</p> },
      { path: '/home', element: <p>inicio</p> },
      { path: '/onboarding/ai', element: <p>pantalla ia</p> },
      { path: '/profile/edit', element: <EditProfileScreen /> },
      { path: '/profile/redo', element: <RedoPlanScreen /> },
    ],
    { initialEntries: ['/profile', path], initialIndex: 1 },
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
const click = (name: string | RegExp) => fireEvent.click(screen.getByRole('button', { name }));
const saveButton = () => screen.getByRole('button', { name: 'Guardar' }) as HTMLButtonElement;

describe('goals', () => {
  it('start empty in a new profile', () => expect(profileDefaults('').goals).toEqual([]));

  it('at least one is required', async () => {
    open('/profile/redo', { goals: [] });
    click('Continuar');
    expect(await screen.findByText('Elige al menos un objetivo.')).toBeTruthy();
    click('Hipertrofia');
    click('Continuar');
    expect(await screen.findByText('Tu programa')).toBeTruthy();
  });

  it('planInputsChanged ignores order and unrelated data', () => {
    const p = { goals: ['a', 'b'], gymDaysPerWeek: 4 };
    expect(planInputsChanged(p, { goals: ['b', 'a'], gymDaysPerWeek: 4 })).toBe(false);
    expect(planInputsChanged(p, { goals: ['a'], gymDaysPerWeek: 4 })).toBe(true);
    expect(planInputsChanged(p, { goals: ['a', 'b'], gymDaysPerWeek: 3 })).toBe(true);
  });
});

describe('redo my plan', () => {
  it('saves the profile and starts the chosen program; nothing is preselected', async () => {
    const router = open('/profile/redo');
    click('Hipertrofia');
    click('Continuar');
    expect(saveButton().disabled).toBe(true);
    const first = bundledBlueprints()[0]!;
    fireEvent.click(screen.getAllByRole('radio')[0]!);
    fireEvent.click(saveButton());
    await waitFor(() => expect(router.state.location.pathname).toBe('/home'));
    expect(calls.map((c) => `${c.method} ${c.path}`)).toEqual(['PUT /api/athlete', 'POST /api/programs/import']);
    expect(calls[0]!.body.goals.sort()).toEqual(['hypertrophy', 'strength']);
    expect(calls[1]!.body.blueprintKey).toBe(first.key);
  });

  it('keeping the program only saves the profile', async () => {
    const router = open('/profile/redo');
    click('Continuar');
    fireEvent.click(screen.getByRole('radio', { name: /Mantener mi programa actual/ }));
    fireEvent.click(saveButton());
    await waitFor(() => expect(router.state.location.pathname).toBe('/profile'));
    expect(calls).toHaveLength(1);
  });

  it('AI continues in the AI screen with the profile saved', async () => {
    const router = open('/profile/redo');
    click('Continuar');
    fireEvent.click(screen.getByRole('radio', { name: /IA/ }));
    click('Continuar');
    await waitFor(() => expect(router.state.location.pathname).toBe('/onboarding/ai'));
    expect(calls.map((c) => c.path)).toEqual(['/api/athlete']);
  });
});

describe('editing the profile', () => {
  const save = () => fireEvent.click(screen.getAllByRole('button', { name: 'Guardar' })[0]!);

  it('offers to redo the plan when the goals change with an active program', async () => {
    const router = open('/profile/edit');
    click('Hipertrofia');
    save();
    expect(await screen.findByText('Tu programa sigue igual')).toBeTruthy();
    click('Rehacer mi plan');
    await waitFor(() => expect(router.state.location.pathname).toBe('/profile/redo'));
    // Straight to the program step.
    expect(screen.getByText('Tu programa')).toBeTruthy();
  });

  it('just goes back when nothing relevant changed or there is no program', async () => {
    let router = open('/profile/edit');
    save();
    await waitFor(() => expect(router.state.location.pathname).toBe('/profile'));
    cleanup();
    router = open('/profile/edit', { active: false });
    click('Hipertrofia');
    save();
    await waitFor(() => expect(router.state.location.pathname).toBe('/profile'));
  });
});
