import { useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { ApiError, NetworkError } from '../../api/http.ts';
import { sendVerification } from '../../api/accountQueries.ts';
import { keys } from '../../api/queries.ts';
import { useI18n } from '../../i18n/index.tsx';
import { useToast } from '../../ui/toast.tsx';

/** "Resend verification email" with the toasts shared by the banner and the profile. */
export function useResendVerification() {
  const { t, locale } = useI18n();
  const toast = useToast();
  const qc = useQueryClient();
  const [busy, setBusy] = useState(false);
  const resend = async () => {
    if (busy) return;
    setBusy(true);
    try {
      await sendVerification(locale);
      toast(t('accountVerifySent'));
    } catch (err) {
      if (err instanceof ApiError && err.code === 'already_verified') {
        void qc.invalidateQueries({ queryKey: keys.me });
      } else if (err instanceof NetworkError) toast(t('needsConnection'));
      else if (err instanceof ApiError && err.status === 429) toast(t('accountVerifyTooMany'));
      else toast(t('accountGenericError'));
    } finally {
      setBusy(false);
    }
  };
  return { resend, busy };
}
