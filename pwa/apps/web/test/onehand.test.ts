import type { LiveExerciseDto, LiveSessionDto, WorkoutSetDto } from '@forge/domain';
import { describe, expect, it } from 'vitest';
import { currentExercise, dockExercise, dockMode, handOrder, isDone, neighbour, nextAfter, nextPlanned, restAnnounceKey } from '../src/screens/live/logic.ts';

const set = (n: number, status: WorkoutSetDto['status']) => ({ id: `s${n}`, setNumber: n, status }) as WorkoutSetDto;
const ex = (id: string, statuses: WorkoutSetDto['status'][]) =>
  ({ row: { id, nameSnapshot: id, targetRestSeconds: null }, sets: statuses.map((s, i) => set(i + 1, s)) }) as unknown as LiveExerciseDto;
const live = (...exercises: LiveExerciseDto[]) => ({ session: {}, exercises }) as unknown as LiveSessionDto;

describe('current set selection', () => {
  const l = live(ex('a', ['completed', 'completed']), ex('b', ['completed', 'planned', 'planned']), ex('c', ['planned']));

  it('follows the first unfinished exercise', () => {
    expect(isDone(l.exercises[0]!)).toBe(true);
    expect(currentExercise(l)?.row.id).toBe('b');
    expect(nextPlanned(l.exercises[1]!)?.setNumber).toBe(2);
  });

  it('dock honours a tapped exercise, falls back otherwise', () => {
    expect(dockExercise(l, null)?.row.id).toBe('b');
    expect(dockExercise(l, '')?.row.id).toBe('b');
    expect(dockExercise(l, 'c')?.row.id).toBe('c');
    expect(dockExercise(l, 'gone')?.row.id).toBe('b');
  });

  it('keeps the last exercise when everything is done', () => {
    const all = live(ex('a', ['completed']), ex('b', ['completed']));
    expect(dockExercise(all, null)?.row.id).toBe('b');
  });

  it('advances to the next unfinished exercise after the last planned set', () => {
    expect(nextAfter(l, l.exercises[1]!).row.id).toBe('b');
    const lastOne = live(ex('a', ['completed', 'planned']), ex('b', ['planned']));
    expect(nextAfter(lastOne, lastOne.exercises[0]!).row.id).toBe('b');
  });

  it('finds neighbours without wrapping', () => {
    expect(neighbour(l, 'a', -1)).toBeNull();
    expect(neighbour(l, 'b', 1)?.row.id).toBe('c');
    expect(neighbour(l, 'zzz', 1)).toBeNull();
  });
});

describe('dock state machine', () => {
  it('prioritises resting, then ready, done and extra', () => {
    expect(dockMode({ resting: true, hasNext: true, allDone: false })).toBe('resting');
    expect(dockMode({ resting: false, hasNext: true, allDone: false })).toBe('ready');
    expect(dockMode({ resting: false, hasNext: false, allDone: true })).toBe('done');
    expect(dockMode({ resting: false, hasNext: false, allDone: false })).toBe('extra');
  });
});

describe('handedness and announcements', () => {
  it('mirrors order for left-handed users without mutating', () => {
    const items = [1, 2, 3] as const;
    expect(handOrder('right', items)).toEqual([1, 2, 3]);
    expect(handOrder('left', items)).toEqual([3, 2, 1]);
    expect(items).toEqual([1, 2, 3]);
  });

  it('announces the rest at coarse steps only', () => {
    expect(restAnnounceKey(95, false, false)).toBe(restAnnounceKey(91, false, false));
    expect(restAnnounceKey(89, false, false)).not.toBe(restAnnounceKey(91, false, false));
    expect(restAnnounceKey(9, false, false)).toBe(restAnnounceKey(2, false, false));
    expect(restAnnounceKey(0, true, false)).toBe('over');
  });
});
