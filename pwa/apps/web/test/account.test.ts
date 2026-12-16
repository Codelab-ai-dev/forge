import { describe, expect, it } from 'vitest';
import { checkExportText, countRows, filenameFromDisposition } from '../src/lib/accountFiles.ts';
import { buildReport, describeReason, ReportLimiter, shouldIgnore } from '../src/lib/clientErrors.ts';

describe('filenameFromDisposition', () => {
  it('reads quoted and bare names', () => {
    expect(filenameFromDisposition('attachment; filename="forge-export-2026-12-15.json"', 'x')).toBe('forge-export-2026-12-15.json');
    expect(filenameFromDisposition('attachment; filename=data.csv', 'x')).toBe('data.csv');
  });
  it('prefers filename* and decodes it', () => {
    expect(filenameFromDisposition("attachment; filename=\"a.json\"; filename*=UTF-8''mi%20copia.json", 'x')).toBe('mi copia.json');
  });
  it('falls back and strips paths', () => {
    expect(filenameFromDisposition(null, 'fb.json')).toBe('fb.json');
    expect(filenameFromDisposition('attachment', 'fb.json')).toBe('fb.json');
    expect(filenameFromDisposition('attachment; filename="../../etc/passwd"', 'fb')).toBe('passwd');
  });
});

describe('checkExportText', () => {
  const valid = { format: 'forge-export', version: 1, exportedAt: '2026-12-15T10:00:00Z', email: 'a@b.c', tables: { users: [{ id: 1 }, { id: 2 }], sets: [] } };
  it('accepts a valid export', () => {
    const r = checkExportText(JSON.stringify(valid));
    expect(r.ok).toBe(true);
    if (r.ok) {
      expect(r.data.email).toBe('a@b.c');
      expect(countRows(r.data)).toBe(2);
    }
  });
  it('rejects bad files', () => {
    expect(checkExportText('nope')).toEqual({ ok: false, reason: 'not_json' });
    expect(checkExportText('[]')).toEqual({ ok: false, reason: 'not_export' });
    expect(checkExportText(JSON.stringify({ ...valid, format: 'other' }))).toEqual({ ok: false, reason: 'not_export' });
    expect(checkExportText(JSON.stringify({ ...valid, version: 2 }))).toEqual({ ok: false, reason: 'version' });
    expect(checkExportText(JSON.stringify({ ...valid, tables: null }))).toEqual({ ok: false, reason: 'not_export' });
  });
});

describe('client errors', () => {
  const origin = 'https://forge.example';
  it('ignores noise and extension stacks', () => {
    expect(shouldIgnore('ResizeObserver loop completed with undelivered notifications.', null, origin)).toBe(true);
    expect(shouldIgnore('Script error.', null, origin)).toBe(true);
    expect(shouldIgnore('boom', 'Error: boom\n at chrome-extension://abc/x.js:1:1', origin)).toBe(true);
    expect(shouldIgnore('boom', `Error: boom\n at ${origin}/assets/a.js:1:1`, origin)).toBe(false);
    expect(shouldIgnore('boom', null, origin)).toBe(false);
  });
  it('dedupes and caps', () => {
    const l = new ReportLimiter(3);
    expect(l.allow('a')).toBe(true);
    expect(l.allow('a')).toBe(false);
    expect(l.allow('b')).toBe(true);
    expect(l.allow('c')).toBe(true);
    expect(l.allow('d')).toBe(false);
  });
  it('describes reasons and truncates', () => {
    expect(describeReason('x').message).toBe('x');
    expect(describeReason({ a: 1 }).message).toBe('{"a":1}');
    expect(describeReason(new Error('e')).stack).toContain('e');
    const r = buildReport('m'.repeat(900), 's'.repeat(9000), { url: 'u', userAgent: 'ua', appVersion: null });
    expect(r.message.length).toBe(500);
    expect(r.stack!.length).toBe(4000);
  });
});
