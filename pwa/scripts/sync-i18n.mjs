// Builds the PWA message catalogs from the Flutter ARB files (the source of
// truth for shared strings) plus web-only overrides.
// Usage: pnpm i18n:sync
import { readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('..', import.meta.url));
const arbDir = `${root}../lib/app/localization/arb`;
const outDir = `${root}apps/web/src/i18n`;

for (const locale of ['es', 'en']) {
  const arb = JSON.parse(readFileSync(`${arbDir}/app_${locale}.arb`, 'utf8'));
  const messages = {};
  for (const [k, v] of Object.entries(arb)) if (!k.startsWith('@')) messages[k] = v;
  // web.<locale>.json plus one web.<feature>.<locale>.json per feature.
  const files = readdirSync(outDir).filter((f) => f === `web.${locale}.json` || (f.startsWith('web.') && f.endsWith(`.${locale}.json`)));
  const owner = {};
  for (const file of files.sort()) {
    for (const [k, v] of Object.entries(JSON.parse(readFileSync(`${outDir}/${file}`, 'utf8')))) {
      if (owner[k]) throw new Error(`${k} is defined in both ${owner[k]} and ${file}`);
      owner[k] = file;
      messages[k] = v;
    }
  }
  const sorted = Object.fromEntries(Object.entries(messages).sort(([a], [b]) => a.localeCompare(b)));
  writeFileSync(`${outDir}/${locale}.json`, JSON.stringify(sorted, null, 2) + '\n');
  console.log(`${locale}: ${Object.keys(sorted).length} messages`);
}
