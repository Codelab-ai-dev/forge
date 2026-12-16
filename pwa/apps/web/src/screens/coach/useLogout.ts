import { useQueryClient } from '@tanstack/react-query';
import { useNavigate } from 'react-router';
import { post } from '../../api/http.ts';
import { keys } from '../../api/queries.ts';
import { queue } from '../../offline/queue.ts';

/** Same sign-out as Profile's account card: server cookie, queue, caches, then the login screen. */
export function useLogout() {
  const qc = useQueryClient();
  const navigate = useNavigate();
  return async () => {
    try {
      await post('/api/auth/logout');
    } catch {
      /* the cookie is cleared server-side when reachable; local data goes anyway */
    }
    queue.clear();
    qc.clear();
    qc.setQueryData(keys.me, null);
    navigate('/login', { replace: true });
  };
}
