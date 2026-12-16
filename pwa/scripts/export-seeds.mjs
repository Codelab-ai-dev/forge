// Writes the TypeScript seeds (packages/domain) as JSON for the Go server,
// so the exercise library and the built-in programs have one source of truth.
// Usage: node scripts/export-seeds.mjs [--check]
import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import * as d from '../packages/domain/src/index.ts';

const out = fileURLToPath(new URL('../apps/server/domain/data/', import.meta.url));
const files = {
  'blueprints.json': Object.fromEntries(Object.entries(d.programBlueprints).map(([k, build]) => [k, build()])),
  'exercises.json': d.exerciseSeeds,
  'mobility.json': d.mobilitySeeds,
  'enums.json': {
    experienceLevels: d.ExperienceLevels,
    cardioBaselines: d.CardioBaselines,
    weightUnits: d.WeightUnits,
    sessionTypes: d.SessionTypes,
    cardioModalities: d.CardioModalities,
    soccerSessionKinds: d.SoccerSessionKinds,
    recoveryDecisions: d.RecoveryDecisions,
    defaultRestSeconds: d.DEFAULT_REST_SECONDS,
  },
};
const check = process.argv.includes('--check');
let stale = 0;
for (const [name, value] of Object.entries(files)) {
  const text = JSON.stringify(value, null, 2) + '\n';
  if (check) {
    let current = '';
    try { current = readFileSync(out + name, 'utf8'); } catch {}
    if (current !== text) { console.error(`${name} is out of date: run pnpm seeds:export`); stale++; }
  } else writeFileSync(out + name, text);
}
if (stale) process.exit(1);
