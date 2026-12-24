import { appendFileSync } from 'node:fs';
import { createServer, type Server } from 'node:http';

/**
 * Fake of NCBI E-utilities (esearch + esummary) for the PubMed sync. It serves a
 * fixed weekly result that exercises the sync rules; every request URL is
 * appended to `file` as one JSON line: { url }.
 *
 *   41843416  already in the library (approved seed) → duplicate, left untouched
 *   90000001  new, full metadata                     → inserted as pending
 *   90000002  new, same DOI as 90000001              → duplicate by DOI
 *   90000003  esummary item with an error            → invalid, skipped
 *   90000004  new, no DOI                            → inserted as pending
 */
export const pubmedIds = ['41843416', '90000001', '90000002', '90000003', '90000004'];

const item = (uid: string, title: string, doi: string | null) => ({
  uid,
  title,
  fulljournalname: 'Sports Medicine',
  source: 'Sports Med',
  pubdate: '2026 Dec',
  pubtype: ['Journal Article', 'Meta-Analysis'],
  authors: [{ name: 'Private Person', authtype: 'Author' }],
  articleids: [{ idtype: 'pubmed', value: uid }, ...(doi ? [{ idtype: 'doi', value: doi }] : [])],
});

export function startFakePubmed(file: string): Promise<{ port: number; server: Server }> {
  const server = createServer((req, res) => {
    appendFileSync(file, `${JSON.stringify({ url: req.url })}\n`);
    const url = new URL(req.url ?? '/', 'http://fake');
    const reply = (body: unknown) => {
      res.writeHead(200, { 'content-type': 'application/json' });
      res.end(JSON.stringify(body));
    };
    if (url.pathname.endsWith('/esearch.fcgi')) return reply({ esearchresult: { idlist: pubmedIds } });
    if (url.pathname.endsWith('/esummary.fcgi'))
      return reply({
        result: {
          uids: pubmedIds,
          '41843416': item('41843416', 'A changed title that must not overwrite the reviewed one', null),
          '90000001': item('90000001', 'Plyometric training and sprint performance: a meta-analysis', '10.1000/Fake.1'),
          '90000002': item('90000002', 'Same article indexed twice', '10.1000/fake.1'),
          '90000003': { uid: '90000003', error: 'cannot get document summary' },
          '90000004': item('90000004', 'Concurrent training and strength: a systematic review', null),
        },
      });
    res.writeHead(404).end();
  });
  return new Promise((resolve) =>
    server.listen(0, '127.0.0.1', () => resolve({ port: (server.address() as { port: number }).port, server })),
  );
}
