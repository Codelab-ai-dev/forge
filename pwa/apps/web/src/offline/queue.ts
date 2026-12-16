import type { MutationResponse, SessionMutation } from '@forge/domain';
import type { ResolvedExercise, ScheduledEffect } from './liveReducer.ts';
import { ApiError, NetworkError, post } from '../api/http.ts';

/**
 * Durable, ordered queue of live-session changes. Every change goes through
 * it, online or not: it is applied to the cache first (see sessionActions),
 * stored in localStorage, then sent one by one. Network failures keep the
 * item and retry later; changes the server refuses are dropped and reported.
 */

export interface QueuedItem {
  mutation: SessionMutation;
  /** Change to the scheduled workout once this lands (status, date). */
  effect: ScheduledEffect | null;
  /** Client-only data needed to re-apply the change locally (never sent): library exercise of a substitution. */
  resolved?: ResolvedExercise | null;
}

export interface QueueState {
  items: QueuedItem[];
  syncing: boolean;
  /** Last change the server refused, for a one-time notice. */
  /** `plain`: the message is already written for the athlete. */
  rejected: { id: string; message: string; plain?: boolean } | null;
  /** Set while the session expired; flushing waits for a new sign-in. */
  needsAuth: boolean;
}

const STORAGE_KEY = 'forge.queue.v1';
const RETRY_MS = 15_000;

function load(): QueuedItem[] {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    return raw ? (JSON.parse(raw) as QueuedItem[]) : [];
  } catch {
    return [];
  }
}

let state: QueueState = { items: load(), syncing: false, rejected: null, needsAuth: false };
const listeners = new Set<() => void>();
let retryTimer: ReturnType<typeof setTimeout> | undefined;
let onDrained: (() => void) | undefined;
let onResult: ((m: SessionMutation, r: MutationResponse) => void) | undefined;

function set(patch: Partial<QueueState>) {
  state = { ...state, ...patch };
  if ('items' in patch) localStorage.setItem(STORAGE_KEY, JSON.stringify(state.items));
  for (const l of listeners) l();
}

export const queue = {
  getState: () => state,
  subscribe(listener: () => void) {
    listeners.add(listener);
    return () => listeners.delete(listener);
  },

  /** Hooks called when the queue empties (refresh server state) and after each applied change. */
  configure(opts: { onDrained: () => void; onResult: (m: SessionMutation, r: MutationResponse) => void }) {
    onDrained = opts.onDrained;
    onResult = opts.onResult;
  },

  enqueue(item: QueuedItem) {
    set({ items: [...state.items, item] });
    void queue.flush();
  },

  pendingFor: (sessionId: string) => state.items.filter((i) => i.mutation.sessionId === sessionId).map((i) => i.mutation),
  pendingItemsFor: (sessionId: string) => state.items.filter((i) => i.mutation.sessionId === sessionId),
  pending: () => state.items.map((i) => i.mutation),
  effects: () => state.items.flatMap((i) => (i.effect ? [i.effect] : [])),

  dismissRejected: () => set({ rejected: null }),

  /**
   * Points queued changes of [from] to [to]. Used when the server already had
   * an open cardio clock for the day (e.g. started on another device).
   */
  remapSession(from: string, to: string) {
    set({
      items: state.items.map((i) =>
        i.mutation.sessionId === from ? { ...i, mutation: { ...i.mutation, sessionId: to } } : i,
      ),
    });
  },

  /**
   * Drops queued changes of a session the server replaced (e.g. a strength
   * session already open on another device) and reports it once.
   */
  dropSession(sessionId: string, message: string) {
    set({ items: state.items.filter((i) => i.mutation.sessionId !== sessionId), rejected: { id: sessionId, message, plain: true } });
  },

  /** Drops everything (sign-out). */
  clear() {
    set({ items: [], rejected: null, needsAuth: false });
  },

  async flush(): Promise<void> {
    if (state.syncing || state.items.length === 0) return;
    clearTimeout(retryTimer);
    set({ syncing: true, needsAuth: false });
    let sent = 0;
    try {
      while (state.items.length > 0) {
        const [item] = state.items;
        try {
          const result = await post<MutationResponse>('/api/mutations', item.mutation);
          onResult?.(item.mutation, result);
        } catch (e) {
          if (e instanceof ApiError && e.status === 401) {
            set({ needsAuth: true });
            return;
          }
          if (e instanceof ApiError && e.permanent) {
            set({ rejected: { id: item.mutation.id, message: e.message } });
          } else {
            if (!(e instanceof NetworkError)) console.warn('Sync failed, will retry', e);
            retryTimer = setTimeout(() => void queue.flush(), RETRY_MS);
            return;
          }
        }
        // Drop the item we just handled (sent or permanently refused).
        set({ items: state.items.filter((i) => i.mutation.id !== item.mutation.id) });
        sent++;
      }
    } finally {
      set({ syncing: false });
      if (sent > 0 && state.items.length === 0) onDrained?.();
    }
  },
};

if (typeof window !== 'undefined') {
  window.addEventListener('online', () => void queue.flush());
  document.addEventListener('visibilitychange', () => {
    if (document.visibilityState === 'visible') void queue.flush();
  });
}
