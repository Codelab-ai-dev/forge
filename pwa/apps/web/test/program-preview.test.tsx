import type { ProgramDocument, WeekRule } from '@forge/domain';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react';
import { createMemoryRouter, RouterProvider } from 'react-router';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { programKeys } from '../src/api/programQueries.ts';
import { keys } from '../src/api/queries.ts';
import es from '../src/i18n/es.json';
import { I18nProvider } from '../src/i18n/index.tsx';
import { prescriptionLine, ProgramPreviewScreen } from '../src/screens/programs/ProgramPreview.tsx';
import { ToastProvider } from '../src/ui/toast.tsx';

const week = (n: number, over: Partial<WeekRule> = {}): WeekRule => ({
  weekNumber: n, phaseNumber: n < 3 ? 1 : 2, mainSetsMin: 3, mainSetsMax: 4, mainRepsMin: 8, mainRepsMax: 10, rirMin: 2, rirMax: 3, accessorySetsCap: 3, isDeload: false, ...over,
});
const ex = (id: string, over: object = {}) => ({
  exerciseId: id, mobilityExerciseId: null, role: 'accessory' as const, baseSets: 3, baseRepsMin: 10, baseRepsMax: 12, durationSeconds: null, distanceMeters: null,
  restSeconds: 60, perSide: false, fromWeek: null, toWeek: null, notes: null, ...over,
});
const doc: ProgramDocument = {
  name: 'Fuerza y saltos', description: 'Dos fases', goals: ['strength'], durationWeeks: 4,
  phases: [
    { phaseNumber: 1, name: 'Base', goals: ['Técnica'], startWeek: 1, endWeek: 2 },
    { phaseNumber: 2, name: 'Potencia', goals: [], startWeek: 3, endWeek: 4 },
  ],
  weeks: [week(1), week(2), week(3, { mainRepsMin: 5, mainRepsMax: 6 }), week(4, { isDeload: true, accessorySetsCap: 2, rirMin: 4, rirMax: 5 })],
  templates: [
    {
      id: 't1', name: 'Pierna', focus: null, sessionType: 'strength', weekday: 1, estimatedMinutes: 55, isLegDemanding: true, notes: null, cardio: [],
      exercises: [ex('pogo', { toWeek: 2, baseRepsMin: 10, baseRepsMax: 10 }), ex('cmj', { fromWeek: 3, baseRepsMin: 5, baseRepsMax: 5 }), ex('squat', { role: 'primary', restSeconds: 150 })],
    },
  ],
};
let deleted: string[] = [];

beforeEach(() => {
  deleted = [];
  window.scrollTo = () => {};
  HTMLDialogElement.prototype.showModal ??= function (this: HTMLDialogElement) {
    this.open = true;
  };
  HTMLDialogElement.prototype.close ??= function (this: HTMLDialogElement) {
    this.open = false;
  };
  vi.stubGlobal('fetch', async (input: string, init: RequestInit = {}) => {
    const path = new URL(String(input), 'http://x').pathname;
    if (init.method === 'DELETE') deleted.push(path);
    return new Response(JSON.stringify(init.method === 'DELETE' ? { ok: true } : null), { status: 200, headers: { 'content-type': 'application/json' } });
  });
});
afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

function open(status = 'draft') {
  const qc = new QueryClient({ defaultOptions: { queries: { staleTime: Infinity, gcTime: Infinity, retry: false } } });
  qc.setQueryData(programKeys.document('p1'), doc);
  qc.setQueryData(keys.program('p1'), { program: { id: 'p1', name: doc.name, status, cycle: 1, startDate: null }, phases: [], weeks: [] });
  qc.setQueryData(keys.exercises, [
    { id: 'pogo', name: 'Pogos' },
    { id: 'cmj', name: 'Salto vertical' },
    { id: 'squat', name: 'Sentadilla' },
  ]);
  qc.setQueryData(keys.mobility, []);
  const router = createMemoryRouter(
    [
      { path: '/programs/:id/preview', element: <ProgramPreviewScreen /> },
      { path: '/profile/programs', element: <p>lista</p> },
      { path: '/onboarding/ai', element: <p>pantalla ia</p> },
    ],
    { initialEntries: ['/programs/p1/preview'] },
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

describe('program preview', () => {
  it('shows each week as the engine resolves it', () => {
    open();
    expect(screen.getByRole('heading', { name: 'Fuerza y saltos' })).toBeTruthy();
    expect(screen.getByText('Pogos')).toBeTruthy();
    expect(screen.queryByText('Salto vertical')).toBeNull();
    expect(screen.getByText('3 × 8–10 · +1 opcional · RIR 2–3 · descanso 150 s')).toBeTruthy();
    fireEvent.click(screen.getByRole('tab', { name: 'Semana 3' }));
    expect(screen.queryByText('Pogos')).toBeNull();
    expect(screen.getByText('Salto vertical')).toBeTruthy();
    expect(screen.getByText('Fase 2 · Potencia')).toBeTruthy();
    fireEvent.click(screen.getByRole('tab', { name: 'Semana 4' }));
    expect(screen.getByText(es.deloadWeek)).toBeTruthy();
    expect(screen.getByText('2 × 5 · RIR 4–5 · descanso 60 s')).toBeTruthy();
  });

  it('offers start, adjust, generate another and discard for a draft', () => {
    open();
    expect(screen.getByRole('button', { name: es.previewStart })).toBeTruthy();
    expect(screen.getByRole('link', { name: es.previewEdit }).getAttribute('href')).toBe('/programs/p1/edit');
    expect(screen.getByRole('button', { name: es.previewRegenerate })).toBeTruthy();
    expect(screen.getByRole('button', { name: es.previewDiscard })).toBeTruthy();
  });

  it('discarding deletes the draft after confirming', async () => {
    const router = open();
    fireEvent.click(screen.getByRole('button', { name: es.previewDiscard }));
    expect(deleted).toEqual([]);
    const dialog = screen.getByRole('dialog');
    fireEvent.click(within(dialog).getByRole('button', { name: es.previewDiscard }));
    await waitFor(() => expect(router.state.location.pathname).toBe('/profile/programs'));
    expect(deleted).toEqual(['/api/programs/p1']);
  });

  it('generate another deletes the draft and goes back to the AI screen', async () => {
    const router = open();
    fireEvent.click(screen.getByRole('button', { name: es.previewRegenerate }));
    fireEvent.click(within(screen.getByRole('dialog')).getByRole('button', { name: es.previewRegenerate }));
    await waitFor(() => expect(router.state.location.pathname).toBe('/onboarding/ai'));
    expect(deleted).toEqual(['/api/programs/p1']);
  });

  it('a program in use cannot be discarded from here', () => {
    open('active');
    expect(screen.queryByRole('button', { name: es.previewDiscard })).toBeNull();
    expect(screen.getByText(es.previewNotDraft)).toBeTruthy();
  });
});

describe('prescriptionLine', () => {
  const t = ((k: string, v?: Record<string, number>) => (k === 'perSide' ? 'por lado' : k === 'rir' ? 'RIR' : `${k}:${JSON.stringify(v)}`)) as never;
  it('shows mobility as written and per side', () => {
    const m = { ...ex('x', { baseRepsMin: null, baseRepsMax: null, durationSeconds: 30, perSide: true, restSeconds: null }), exerciseId: null, mobilityExerciseId: 'm' };
    expect(prescriptionLine(m, week(1), t)).toBe('3 × 30 s por lado');
  });
  it('is null when the exercise is not in that week', () => {
    expect(prescriptionLine(ex('x', { fromWeek: 3 }), week(1), t)).toBeNull();
  });
});
