import type { WeightUnit } from './enums.ts';

/** Exact international definition of the avoirdupois pound. */
export const KG_PER_LB = 0.45359237;

export function convertWeight(value: number, from: WeightUnit, to: WeightUnit): number {
  if (from === to) return value;
  return from === 'kg' ? value / KG_PER_LB : value * KG_PER_LB;
}

/**
 * Smallest load change usually available in a gym: 2.5 lb plates, 0.5 kg for
 * converted loads (fine enough for dumbbells and micro plates).
 */
export const loadableIncrement = (unit: WeightUnit): number => (unit === 'lb' ? 2.5 : 0.5);

/** Converts and rounds to a load that can actually be set up. */
export function convertToLoadable(value: number, from: WeightUnit, to: WeightUnit): number {
  const step = loadableIncrement(to);
  return Math.round(convertWeight(value, from, to) / step) * step;
}
