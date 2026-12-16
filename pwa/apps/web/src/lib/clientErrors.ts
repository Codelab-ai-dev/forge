import type { ClientErrorReport } from '@forge/domain';

export const MAX_REPORTS = 5;

/** Browser-extension noise and errors with no useful signal. */
export function shouldIgnore(message: string, stack: string | null, origin: string): boolean {
  if (/ResizeObserver loop/i.test(message)) return true;
  if (/^script error\.?$/i.test(message.trim())) return true;
  // A stack that never mentions our own origin comes from an extension or a foreign script.
  if (stack && !stack.includes(origin)) return true;
  return false;
}

/** Keeps identical messages from repeating and caps reports per page load. */
export class ReportLimiter {
  private seen = new Set<string>();
  private readonly max: number;
  constructor(max = MAX_REPORTS) {
    this.max = max;
  }
  allow(message: string): boolean {
    if (this.seen.size >= this.max || this.seen.has(message)) return false;
    this.seen.add(message);
    return true;
  }
}

export function describeReason(reason: unknown): { message: string; stack: string | null } {
  if (reason instanceof Error) return { message: reason.message || reason.name, stack: reason.stack ?? null };
  if (typeof reason === 'string') return { message: reason, stack: null };
  try {
    return { message: JSON.stringify(reason) ?? String(reason), stack: null };
  } catch {
    return { message: String(reason), stack: null };
  }
}

export function buildReport(message: string, stack: string | null, env: { url: string; userAgent: string; appVersion: string | null }): ClientErrorReport {
  return { message: message.slice(0, 500), stack: stack ? stack.slice(0, 4000) : null, ...env };
}

const limiter = new ReportLimiter();

function report(message: string, stack: string | null) {
  try {
    if (!message || !navigator.onLine) return;
    if (shouldIgnore(message, stack, location.origin)) return;
    const msg = message.slice(0, 500);
    if (!limiter.allow(msg)) return;
    const body = buildReport(msg, stack, {
      url: location.href,
      userAgent: navigator.userAgent,
      appVersion: (import.meta.env?.VITE_APP_VERSION as string | undefined) || null,
    });
    void fetch('/api/client-errors', {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify(body),
      keepalive: true,
    }).catch(() => {});
  } catch {
    /* reporting must never break the app */
  }
}

if (typeof window !== 'undefined') {
  window.addEventListener('error', (e) => report(e.message || e.error?.message || '', e.error instanceof Error ? (e.error.stack ?? null) : null));
  window.addEventListener('unhandledrejection', (e) => {
    const { message, stack } = describeReason(e.reason);
    report(message, stack);
  });
}
