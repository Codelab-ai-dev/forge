import type { AccountExport } from '@forge/domain';

/** File name from a Content-Disposition header (RFC 6266: filename*= wins over filename=). */
export function filenameFromDisposition(header: string | null | undefined, fallback: string): string {
  if (!header) return fallback;
  const star = /filename\*\s*=\s*([^;]+)/i.exec(header);
  if (star) {
    const raw = star[1]!.trim().replace(/^[^']*'[^']*'/, '');
    try {
      const name = sanitize(decodeURIComponent(raw.replace(/^"|"$/g, '')));
      if (name) return name;
    } catch {
      /* fall through to filename= */
    }
  }
  const plain = /filename\s*=\s*(?:"((?:[^"\\]|\\.)*)"|([^;]+))/i.exec(header);
  const value = plain ? (plain[1] !== undefined ? plain[1].replace(/\\(.)/g, '$1') : plain[2]!.trim()) : '';
  return sanitize(value) || fallback;
}

/** Drops path parts and characters a file system rejects. */
function sanitize(name: string): string {
  // eslint-disable-next-line no-control-regex
  return (name.split(/[\\/]/).pop() ?? '').replace(/[\u0000-\u001f<>:"|?*]/g, '').trim();
}

export const MAX_IMPORT_BYTES = 20 * 1024 * 1024;

export type ExportCheck =
  | { ok: true; data: AccountExport }
  | { ok: false; reason: 'not_json' | 'not_export' | 'version' };

/** Client-side sanity check of a file picked for restore; the server validates the rest. */
export function checkExportText(text: string): ExportCheck {
  let raw: unknown;
  try {
    raw = JSON.parse(text);
  } catch {
    return { ok: false, reason: 'not_json' };
  }
  if (!raw || typeof raw !== 'object' || Array.isArray(raw)) return { ok: false, reason: 'not_export' };
  const o = raw as Record<string, unknown>;
  if (o.format !== 'forge-export') return { ok: false, reason: 'not_export' };
  if (o.version !== 1) return { ok: false, reason: 'version' };
  if (!o.tables || typeof o.tables !== 'object' || Array.isArray(o.tables)) return { ok: false, reason: 'not_export' };
  return {
    ok: true,
    data: {
      format: 'forge-export',
      version: 1,
      exportedAt: typeof o.exportedAt === 'string' ? o.exportedAt : '',
      email: typeof o.email === 'string' ? o.email : '',
      tables: o.tables as AccountExport['tables'],
    },
  };
}

/** Total rows across tables, shown in the restore confirmation. */
export const countRows = (data: AccountExport): number =>
  Object.values(data.tables).reduce((n, rows) => n + (Array.isArray(rows) ? rows.length : 0), 0);
