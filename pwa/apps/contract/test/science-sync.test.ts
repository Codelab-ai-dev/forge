import { readFileSync } from 'node:fs';
import { expect, inject, test } from 'vitest';
import { sql } from './helpers.ts';

/** The server runs one PubMed sync at start against the fake (fakePubmed.ts). */
async function syncEvent() {
  for (let i = 0; i < 100; i++) {
    const [ev] = await sql`select data from science_events where action = 'sync' and athlete_id is null`;
    if (ev) return ev.data as Record<string, number>;
    await new Promise((r) => setTimeout(r, 100));
  }
  throw new Error('no sync event');
}

test('weekly PubMed sync imports new papers as pending, skips duplicates and bad items', async () => {
  expect(await syncEvent()).toEqual({ found: 4, inserted: 2, duplicates: 2, invalid: 1, failed: 0 });

  const rows = await sql`select pmid, title, state, topic, finding, journal, published, doi, publication_types, source, imported_at
    from research where pmid in ('41843416', '90000001', '90000002', '90000003', '90000004') order by pmid`;
  expect(rows.map((r) => r.pmid)).toEqual(['41843416', '90000001', '90000004']);

  const [seed, fresh, noDoi] = rows;
  // A paper already in the library keeps its review.
  expect(seed).toMatchObject({ state: 'approved', source: 'seed', title: 'ACSM 2026 · Resistance Training Prescription' });
  // New papers wait for review, with bibliographic metadata only.
  expect(fresh).toMatchObject({
    state: 'pending',
    topic: 'general',
    finding: '',
    title: 'Plyometric training and sprint performance: a meta-analysis',
    journal: 'Sports Medicine',
    published: '2026 Dec',
    doi: '10.1000/fake.1',
    publication_types: ['Journal Article', 'Meta-Analysis'],
    source: 'pubmed',
  });
  expect(fresh.imported_at).toBeInstanceOf(Date);
  expect(noDoi).toMatchObject({ state: 'pending', doi: null });
  expect(JSON.stringify(rows)).not.toContain('Private Person');
});

test('the sync sends no personal data and runs once a week', async () => {
  await syncEvent();
  const calls = readFileSync(inject('pubmedFile'), 'utf8').trim().split('\n').map((l) => JSON.parse(l).url as string);
  expect(calls).toHaveLength(2); // one esearch + one esummary at start
  for (const c of calls) {
    expect(c).toContain('tool=forge');
    expect(c).not.toMatch(/email|%40|@/);
  }
  const [{ n }] = await sql`select count(*)::int as n from science_events where action = 'sync'`;
  expect(n).toBe(1);
});
