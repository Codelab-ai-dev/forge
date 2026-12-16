import { createContext, useContext } from 'react';

/** Set while a coach views an athlete: data is read-only and links stay under [basePath]. */
export interface CoachViewValue {
  athleteId: string;
  basePath: string;
}

export const CoachViewContext = createContext<CoachViewValue | null>(null);

/** Joins the coach view's base path and an app path ("/train?week=2"). */
export const joinAppPath = (base: string | null, path: string) => (base ? `${base}${path === '/' ? '' : path}` : path);

/** True inside the coach's view of an athlete: hide or disable every write action. */
export const useReadOnly = () => useContext(CoachViewContext) != null;

/** Maps an absolute app path ("/progress/exercise/x") to the current mode's path. */
export function useAppPath(): (path: string) => string {
  const ctx = useContext(CoachViewContext);
  return (path) => joinAppPath(ctx?.basePath ?? null, path);
}
