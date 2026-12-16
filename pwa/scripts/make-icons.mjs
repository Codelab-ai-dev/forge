// Renders the FORGE icon (a dumbbell, same geometry as public/icon.svg) to
// PNG without image tooling. Usage: node scripts/make-icons.mjs
import { writeFileSync } from 'node:fs';
import { deflateSync } from 'node:zlib';
import { fileURLToPath } from 'node:url';

const out = fileURLToPath(new URL('../apps/web/public/', import.meta.url));
const BG = [0x10, 0x18, 0x17];
const FG = [0xa3, 0xe6, 0x35];
// [x, y, w, h, r] in a 512 grid.
const SHAPES = [
  [96, 226, 320, 60, 12],
  [64, 176, 56, 160, 14],
  [392, 176, 56, 160, 14],
  [128, 146, 44, 220, 12],
  [340, 146, 44, 220, 12],
];

function inRoundRect(px, py, [x, y, w, h, r]) {
  if (px < x || py < y || px > x + w || py > y + h) return false;
  const cx = Math.min(Math.max(px, x + r), x + w - r);
  const cy = Math.min(Math.max(py, y + r), y + h - r);
  return (px - cx) ** 2 + (py - cy) ** 2 <= r * r;
}

const crcTable = Array.from({ length: 256 }, (_, n) => {
  let c = n;
  for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
  return c >>> 0;
});
const crc32 = (buf) => {
  let c = 0xffffffff;
  for (const b of buf) c = crcTable[(c ^ b) & 0xff] ^ (c >>> 8);
  return (c ^ 0xffffffff) >>> 0;
};
const chunk = (type, data) => {
  const len = Buffer.alloc(4);
  len.writeUInt32BE(data.length);
  const td = Buffer.concat([Buffer.from(type), data]);
  const crc = Buffer.alloc(4);
  crc.writeUInt32BE(crc32(td));
  return Buffer.concat([len, td, crc]);
};

/** [scale] shrinks the artwork toward the center (maskable safe zone); [rounded] clips the corners. */
function render(size, { scale = 1, rounded = true } = {}) {
  const SS = 4; // supersampling per axis
  const raw = Buffer.alloc(size * (size * 4 + 1));
  for (let y = 0; y < size; y++) {
    raw[y * (size * 4 + 1)] = 0;
    for (let x = 0; x < size; x++) {
      let fg = 0, inside = 0;
      for (let sy = 0; sy < SS; sy++)
        for (let sx = 0; sx < SS; sx++) {
          const u = ((x + (sx + 0.5) / SS) / size) * 512;
          const v = ((y + (sy + 0.5) / SS) / size) * 512;
          if (rounded && !inRoundRect(u, v, [0, 0, 512, 512, 96])) continue;
          inside++;
          const au = 256 + (u - 256) / scale, av = 256 + (v - 256) / scale;
          if (SHAPES.some((s) => inRoundRect(au, av, s))) fg++;
        }
      const n = SS * SS, a = inside / n, t = inside ? fg / inside : 0;
      const o = y * (size * 4 + 1) + 1 + x * 4;
      for (let i = 0; i < 3; i++) raw[o + i] = Math.round(BG[i] * (1 - t) + FG[i] * t);
      raw[o + 3] = Math.round(a * 255);
    }
  }
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(size, 0);
  ihdr.writeUInt32BE(size, 4);
  ihdr[8] = 8; ihdr[9] = 6; ihdr[10] = 0; ihdr[11] = 0; ihdr[12] = 0;
  return Buffer.concat([
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    chunk('IHDR', ihdr),
    chunk('IDAT', deflateSync(raw)),
    chunk('IEND', Buffer.alloc(0)),
  ]);
}

writeFileSync(`${out}icon-192.png`, render(192));
writeFileSync(`${out}icon-512.png`, render(512));
writeFileSync(`${out}icon-maskable-512.png`, render(512, { scale: 0.72, rounded: false }));
writeFileSync(`${out}apple-touch-icon.png`, render(180, { rounded: false }));
console.log('icons written');
