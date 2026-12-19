import fs from 'fs';
import zlib from 'zlib';

const CRC_TABLE = (() => {
  const t = new Uint32Array(256);
  for (let n = 0; n < 256; n++) {
    let c = n;
    for (let k = 0; k < 8; k++) c = (c & 1) ? (0xedb88320 ^ (c >>> 1)) : (c >>> 1);
    t[n] = c >>> 0;
  }
  return t;
})();
function crc32(buf) {
  let c = 0xffffffff;
  for (let i = 0; i < buf.length; i++) c = CRC_TABLE[(c ^ buf[i]) & 0xff] ^ (c >>> 8);
  return (c ^ 0xffffffff) >>> 0;
}
function pngChunk(type, data) {
  const len = data.length;
  const out = Buffer.alloc(12 + len);
  out.writeUInt32BE(len, 0);
  out.write(type, 4, 4, 'ascii');
  if (len) data.copy(out, 8);
  out.writeUInt32BE(crc32(out.subarray(4, 8 + len)), 8 + len);
  return out;
}
function encodePNG(rgba, width, height) {
  const sig = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(width, 0);
  ihdr.writeUInt32BE(height, 4);
  ihdr[8] = 8; ihdr[9] = 6; ihdr[10] = 0; ihdr[11] = 0; ihdr[12] = 0;
  const stride = width * 4;
  const raw = Buffer.alloc((stride + 1) * height);
  for (let y = 0; y < height; y++) {
    const rowStart = y * (stride + 1);
    raw[rowStart] = 0;
    raw.set(rgba.subarray(y * stride, (y + 1) * stride), rowStart + 1);
  }
  const idat = zlib.deflateSync(raw, { level: 6 });
  return Buffer.concat([sig, pngChunk('IHDR', ihdr), pngChunk('IDAT', idat), pngChunk('IEND', Buffer.alloc(0))]);
}

// ---------- Cut frames ----------
const file = 'bamboo_cluster_sheet.png';
const buf = fs.readFileSync(file);

let off = 8;
const idatParts = [];
let width, height;
while (off < buf.length) {
  const len = buf.readUInt32BE(off);
  const type = buf.subarray(off + 4, off + 8).toString('ascii');
  const data = buf.subarray(off + 8, off + 8 + len);
  if (type === 'IHDR') {
    width = data.readUInt32BE(0);
    height = data.readUInt32BE(4);
  }
  if (type === 'IDAT') idatParts.push(data);
  off += 12 + len;
  if (type === 'IEND') break;
}
const idat = Buffer.concat(idatParts);
const raw = zlib.inflateSync(idat);

const stride = width * 4;
const out = Buffer.alloc(stride * height);
for (let y = 0; y < height; y++) {
  const rowStart = y * (stride + 1);
  raw.copy(out, y * stride, rowStart + 1, rowStart + 1 + stride);
}

const scale = 2;
const maxW = 128, maxH = 128;
const pad = 10, gap = 10, topLabel = 8;
const cellW = maxW * scale, cellH = maxH * scale;
// Per-frame sprite bbox (from sprite-check output): x25-99 y24-101 -> W=75 H=78
const fdW = 75, fdH = 78;
const offX = Math.floor((maxW - fdW) / 2); // 26
const offY = Math.floor(maxH - fdH);       // 50

const outDir = '../module/maps/map_tan_thu/environment';
fs.mkdirSync(outDir, { recursive: true });

for (let i = 0; i < 4; i++) {
  const col = i; // 1 row, 4 cols
  const ox = pad + col * (cellW + gap);
  const oy = pad + topLabel;
  const sx = ox + offX * scale;   // source x in sheet (scaled)
  const sy = oy + offY * scale;   // source y in sheet (scaled)
  const frame = Buffer.alloc(128 * 128 * 4);
  for (let py = 0; py < 128; py++) {
    for (let px = 0; px < 128; px++) {
      const srcX = sx + px * scale;
      const srcY = sy + py * scale;
      const si = (srcY * width + srcX) * 4;
      const di = (py * 128 + px) * 4;
      frame[di] = out[si];
      frame[di + 1] = out[si + 1];
      frame[di + 2] = out[si + 2];
      frame[di + 3] = out[si + 3];
    }
  }
  const png = encodePNG(frame, 128, 128);
  const outPath = `${outDir}/bamboo_frame_${i + 1}.png`;
  fs.writeFileSync(outPath, png);
  console.log('Wrote', outPath);
}
