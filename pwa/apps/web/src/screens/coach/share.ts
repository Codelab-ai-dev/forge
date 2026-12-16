import { inviteLink } from './helpers.ts';

export type ShareOutcome = 'shared' | 'copied' | 'cancelled' | 'failed';

/** Native share sheet when available, else the clipboard. */
export async function shareInvite(code: string, message: string, title: string): Promise<ShareOutcome> {
  const url = inviteLink(window.location.origin, code);
  if (typeof navigator.share === 'function') {
    try {
      await navigator.share({ title, text: message, url });
      return 'shared';
    } catch (e) {
      if (e instanceof DOMException && e.name === 'AbortError') return 'cancelled';
      /* fall through to the clipboard */
    }
  }
  return copyText(url);
}

export async function copyText(text: string): Promise<ShareOutcome> {
  try {
    await navigator.clipboard.writeText(text);
    return 'copied';
  } catch {
    return 'failed';
  }
}
