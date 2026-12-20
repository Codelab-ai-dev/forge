import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { cleanup, fireEvent, render, screen } from '@testing-library/react';
import { afterEach, beforeAll, describe, expect, it } from 'vitest';
import { keys } from '../src/api/queries.ts';
import { I18nProvider } from '../src/i18n/index.tsx';
import { ExerciseGuide, videoSearchUrl } from '../src/screens/live/ExerciseGuide.tsx';

beforeAll(() => {
  // Some jsdom versions have no modal dialogs.
  HTMLDialogElement.prototype.showModal ??= function (this: HTMLDialogElement) {
    this.open = true;
  };
});
afterEach(cleanup);

function show(props: { exerciseId: string; name: string; isMobility?: boolean }) {
  const qc = new QueryClient({ defaultOptions: { queries: { staleTime: Infinity, retry: false } } });
  qc.setQueryData(keys.exercises, [{ id: 'e1', name: 'Press banca', instructions: 'Baja la barra al pecho.' }]);
  qc.setQueryData(keys.mobility, [{ id: 'm1', name: 'Cadera 90/90', instructions: 'Gira despacio.', commonErrors: 'Arquear la espalda.' }]);
  render(
    <QueryClientProvider client={qc}>
      <I18nProvider locale="es">
        <ExerciseGuide {...props} />
      </I18nProvider>
    </QueryClientProvider>,
  );
  fireEvent.click(screen.getByRole('button', { name: `Cómo se hace: ${props.name}` }));
}

describe('ExerciseGuide', () => {
  it('shows the instructions and a safe link to videos', () => {
    show({ exerciseId: 'e1', name: 'Press banca' });
    expect(screen.getByText('Baja la barra al pecho.')).toBeTruthy();
    const link = screen.getByRole('link', { name: 'Ver vídeos en YouTube' });
    expect(link.getAttribute('href')).toBe(videoSearchUrl('Press banca'));
    expect(link.getAttribute('rel')).toContain('noopener');
  });

  it('shows the common mistakes of mobility exercises', () => {
    show({ exerciseId: 'm1', name: 'Cadera 90/90', isMobility: true });
    expect(screen.getByText('Gira despacio.')).toBeTruthy();
    expect(screen.getByText('Arquear la espalda.')).toBeTruthy();
  });

  it('still offers videos when there are no instructions', () => {
    show({ exerciseId: 'custom', name: 'Mi ejercicio' });
    expect(screen.getByText(/No hay instrucciones/)).toBeTruthy();
    expect(screen.getByRole('link')).toBeTruthy();
  });

  it('escapes the name in the URL', () => {
    expect(new URL(videoSearchUrl('Curl & press #1')).searchParams.get('search_query')).toBe('Curl & press #1 técnica ejercicio');
  });
});
