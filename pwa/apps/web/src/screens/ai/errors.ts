import { ApiError, CoachReadOnlyError, NetworkError } from '../../api/http.ts';
import type { MessageKey } from '../../i18n/index.tsx';

/** Message for a failed AI request, by server error code. */
export function aiErrorKey(error: unknown): MessageKey {
  if (error instanceof CoachReadOnlyError) return 'aiErrCoach';
  if (error instanceof NetworkError) return 'aiErrNetwork';
  if (error instanceof ApiError) {
    switch (error.code) {
      case 'ai_disabled':
        return 'aiErrDisabled';
      case 'coach_read_only':
        return 'aiErrCoach';
      case 'ai_consent_required':
        return 'aiErrConsent';
      case 'ai_quota':
        return 'aiErrQuota';
      case 'ai_unavailable':
        return 'aiErrUnavailable';
      case 'session_not_finished':
        return 'aiErrNotFinished';
    }
    if (error.status === 429) return 'aiErrQuota';
    if (error.status === 503) return 'aiErrDisabled';
  }
  return 'aiErrGeneric';
}

/** Generate buttons exist only when AI is on and the viewer is the athlete (not a coach). */
export const canGenerate = (config: { enabled: boolean } | undefined, readOnly: boolean) => config?.enabled === true && !readOnly;
