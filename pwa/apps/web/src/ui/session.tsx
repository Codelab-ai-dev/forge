import type { ScheduledStatus, SessionType } from '@forge/domain';
import { Bike, Dumbbell, Moon, PersonStanding, Goal } from 'lucide-react';
import { useI18n } from '../i18n/index.tsx';
import { label } from '../i18n/labels.ts';
import { StatusPill, type Tone } from './components.tsx';

export const statusTone: Record<ScheduledStatus, Tone> = {
  completed: 'accent',
  inProgress: 'warning',
  partial: 'warning',
  skipped: 'error',
  scheduled: 'muted',
};

const icons = {
  strength: Dumbbell,
  mobility: PersonStanding,
  conditioning: Bike,
  soccer: Goal,
  rest: Moon,
} satisfies Record<SessionType, unknown>;

export function SessionTypeIcon({ type, size = 22 }: { type: SessionType; size?: number }) {
  const Icon = icons[type];
  return <Icon size={size} aria-hidden />;
}

export function ScheduledPill({ status }: { status: ScheduledStatus }) {
  const i18n = useI18n();
  return <StatusPill tone={statusTone[status]}>{label(i18n, 'scheduledStatus', status)}</StatusPill>;
}
