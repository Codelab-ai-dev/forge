import type { AiAnalysisDto, AiConfigDto } from '@forge/domain';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { cleanup, render, screen } from '@testing-library/react';
import type { ReactNode } from 'react';
import { afterEach, describe, expect, it } from 'vitest';
import { aiKeys } from '../src/api/aiQueries.ts';
import { ApiError, CoachReadOnlyError, NetworkError } from '../src/api/http.ts';
import aiEn from '../src/i18n/web.ai.en.json';
import aiEs from '../src/i18n/web.ai.es.json';
import es from '../src/i18n/es.json';
import { I18nProvider } from '../src/i18n/index.tsx';
import { CoachViewContext } from '../src/screens/coach/CoachContext.tsx';
import { AiReportCard } from '../src/screens/ai/AiReportCard.tsx';
import { AiSessionPanel } from '../src/screens/ai/AiPanels.tsx';
import { aiErrorKey, canGenerate } from '../src/screens/ai/errors.ts';

afterEach(cleanup);

const err = (status: number, code: string) => new ApiError(status, { error: code, message: code } as never);

const analysis = (over: Partial<AiAnalysisDto['report']> = {}): AiAnalysisDto => ({
  id: 'a1',
  kind: 'session',
  refKey: 's1',
  locale: 'es',
  model: 'm',
  createdAt: '2026-12-15T10:00:00Z',
  report: { headline: 'Buena sesión', summary: 'Subiste cargas.', highlights: ['Press banca mejoró'], concerns: [], recommendations: ['Descansa'], ...over },
});

const config = (over: Partial<AiConfigDto> = {}): AiConfigDto => ({ enabled: true, model: 'm', consented: true, dailyLimit: 20, remaining: 5, ...over });

function wrap(cfg: AiConfigDto, stored: AiAnalysisDto | null, readOnly: boolean, ui: ReactNode) {
  const qc = new QueryClient({ defaultOptions: { queries: { staleTime: Infinity, retry: false } } });
  qc.setQueryData(aiKeys.config, cfg);
  qc.setQueryData(aiKeys.session('s1'), stored);
  return render(
    <QueryClientProvider client={qc}>
      <I18nProvider locale="es">
        <CoachViewContext.Provider value={readOnly ? { athleteId: 'a', basePath: '/coach/athletes/a' } : null}>{ui}</CoachViewContext.Provider>
      </I18nProvider>
    </QueryClientProvider>,
  );
}

describe('error code messages', () => {
  it('maps each server code to its own message', () => {
    expect(aiErrorKey(err(503, 'ai_disabled'))).toBe('aiErrDisabled');
    expect(aiErrorKey(err(403, 'coach_read_only'))).toBe('aiErrCoach');
    expect(aiErrorKey(err(403, 'ai_consent_required'))).toBe('aiErrConsent');
    expect(aiErrorKey(err(429, 'ai_quota'))).toBe('aiErrQuota');
    expect(aiErrorKey(err(502, 'ai_unavailable'))).toBe('aiErrUnavailable');
    expect(aiErrorKey(err(409, 'session_not_finished'))).toBe('aiErrNotFinished');
  });
  it('handles network, coach guard and unknown errors', () => {
    expect(aiErrorKey(new NetworkError(null))).toBe('aiErrNetwork');
    expect(aiErrorKey(new CoachReadOnlyError())).toBe('aiErrCoach');
    expect(aiErrorKey(err(500, 'boom'))).toBe('aiErrGeneric');
    expect(aiErrorKey('x')).toBe('aiErrGeneric');
  });
  it('has the same keys in both languages and in the catalog', () => {
    expect(Object.keys(aiEn).sort()).toEqual(Object.keys(aiEs).sort());
    for (const k of Object.keys(aiEs)) {
      expect(k.startsWith('ai')).toBe(true);
      expect(k in es).toBe(true);
    }
  });
});

describe('AiReportCard', () => {
  it('omits empty sections and shows the disclaimer', () => {
    render(
      <I18nProvider locale="es">
        <AiReportCard analysis={analysis()} />
      </I18nProvider>,
    );
    expect(screen.getByText('Buena sesión')).toBeTruthy();
    expect(screen.getByText('Lo positivo')).toBeTruthy();
    expect(screen.getByText('Recomendaciones')).toBeTruthy();
    expect(screen.queryByText('A vigilar')).toBeNull();
    expect(screen.getByText(es.aiDisclaimer)).toBeTruthy();
  });
  it('renders text, never HTML', () => {
    const { container } = render(
      <I18nProvider locale="es">
        <AiReportCard analysis={analysis({ headline: '<b>hola</b>', highlights: ['<img src=x onerror=alert(1)>'] })} />
      </I18nProvider>,
    );
    expect(container.querySelector('b')).toBeNull();
    expect(container.querySelector('img')).toBeNull();
    expect(screen.getByText('<b>hola</b>')).toBeTruthy();
  });
});

describe('AI entry points', () => {
  it('canGenerate needs AI enabled and a non-coach viewer', () => {
    expect(canGenerate(config(), false)).toBe(true);
    expect(canGenerate(config(), true)).toBe(false);
    expect(canGenerate(config({ enabled: false }), false)).toBe(false);
    expect(canGenerate(undefined, false)).toBe(false);
  });
  it('shows the generate button for the athlete when there is no analysis', () => {
    wrap(config(), null, false, <AiSessionPanel sessionId="s1" />);
    expect(screen.getByRole('button', { name: es.aiGenerate })).toBeTruthy();
  });
  it('offers regenerate when an analysis is stored', () => {
    wrap(config(), analysis(), false, <AiSessionPanel sessionId="s1" />);
    expect(screen.getByRole('button', { name: es.aiRegenerate })).toBeTruthy();
    expect(screen.queryByRole('button', { name: es.aiGenerate })).toBeNull();
  });
  it('hides buttons for a coach and says there is no analysis', () => {
    wrap(config(), null, true, <AiSessionPanel sessionId="s1" />);
    expect(screen.queryByRole('button')).toBeNull();
    expect(screen.getByText(es.aiNone)).toBeTruthy();
  });
  it('shows a stored analysis to a coach without buttons', () => {
    wrap(config(), analysis(), true, <AiSessionPanel sessionId="s1" />);
    expect(screen.getByText('Buena sesión')).toBeTruthy();
    expect(screen.queryByRole('button')).toBeNull();
  });
  it('renders nothing when AI is disabled', () => {
    const { container } = wrap(config({ enabled: false }), analysis(), false, <AiSessionPanel sessionId="s1" />);
    expect(container.textContent).toBe('');
  });
  it('disables generate when the daily quota is used up', () => {
    wrap(config({ remaining: 0 }), null, false, <AiSessionPanel sessionId="s1" />);
    expect((screen.getByRole('button', { name: es.aiGenerate }) as HTMLButtonElement).disabled).toBe(true);
  });
});
