/**
 * Splits a weekly cardio target across sessions. The fixed session keeps its
 * own planned minutes; the remainder is shared as evenly as possible among
 * the flexible sessions, the extra minute going to the earliest one.
 */
export function splitCardioRemainder(args: {
  weeklyTargetMinutes: number;
  fixedSessionMinutes: number;
  flexibleSessions: number;
}): number[] {
  const { weeklyTargetMinutes, fixedSessionMinutes, flexibleSessions } = args;
  if (flexibleSessions <= 0) return [];
  const remainder = weeklyTargetMinutes - fixedSessionMinutes;
  if (remainder <= 0) return Array(flexibleSessions).fill(0);
  const base = Math.floor(remainder / flexibleSessions);
  const extra = remainder % flexibleSessions;
  return Array.from({ length: flexibleSessions }, (_, i) => base + (i < extra ? 1 : 0));
}

/** Total minutes of an interval block including warm-up and cool-down. */
export function intervalBlockMinutes(args: {
  repeats: number;
  workSeconds: number;
  recoverySeconds: number;
  warmupMinutes?: number;
  cooldownMinutes?: number;
}): number {
  const blockSeconds = args.repeats * (args.workSeconds + args.recoverySeconds);
  return (args.warmupMinutes ?? 0) + (args.cooldownMinutes ?? 0) + Math.ceil(blockSeconds / 60);
}
