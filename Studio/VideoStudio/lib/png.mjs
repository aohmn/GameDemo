// lib/png.mjs — Pure-JS RGBA PNG encoder/decoder (node:zlib only, zero deps).
// Portable for both mobile (Termux/Node.js) and PC.
import zlib from 'node:zlib';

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

export function encodePNG(rgba, width, height, level = 5) {
  const sig = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(width, 0);
  ihdr.writeUInt32BE(height, 4);
  ihdr[8] = 8;
  ihdr[9] = 6; // RGBA
  const stride = width * 4;
  const raw = Buffer.alloc((stride + 1) * height);
  for (let y = 0; y < height; y++) {
    const rowStart = y * (stride + 1);
    raw[rowStart] = 0;
    raw.set(rgba.subarray(y * stride, (y + 1) * stride), rowStart + 1);
  }
  const idat = zlib.deflateSync(raw, { level });
  return Buffer.concat([sig, pngChunk('IHDR', ihdr), pngChunk('IDAT', idat), pngChunk('IEND', Buffer.alloc(0))]);
}

export function decodePNG(buf) {
  if (buf.length < 33 || buf[0] !== 137 || buf[1] !== 80 || buf[2] !== 78 || buf[3] !== 71) {
    throw new Error('File không phải PNG hợp lệ');
  }
  let pos = 8;
  let width = 0, height = 0, bitDepth = 0, colorType = 0, interlace = 0;
  const idats = [];
  let plte = null, trns = null;
  while (pos < buf.length) {
    const len = buf.readUInt32BE(pos);
    const type = buf.toString('ascii', pos + 4, pos + 8);
    const data = buf.subarray(pos + 8, pos + 8 + len);
    pos += 12 + len;
    if (type === 'IHDR') {
      width = data.readUInt32BE(0);
      height = data.readUInt32BE(4);
      bitDepth = data[8];
      colorType = data[9];
      interlace = data[12];
    } else if (type === 'PLTE') plte = data;
    else if (type === 'tRNS') trns = data;
    else if (type === 'IDAT') idats.push(data);
    else if (type === 'IEND') break;
  }
  if (bitDepth !== 8 || interlace !== 0) {
    throw new Error(`PNG không hỗ trợ (bit=${bitDepth}, interlace=${interlace})`);
  }
  const bpp = colorType === 6 ? 4 : colorType === 2 ? 3 : colorType === 4 ? 2 : colorType === 3 ? 1 : colorType === 0 ? 1 : 0;
  if (!bpp) throw new Error(`PNG colorType không hỗ trợ: ${colorType}`);
  const stride = width * bpp;
  const raw = zlib.inflateSync(Buffer.concat(idats));
  const out = new Uint8Array(width * height * 4);
  const prev = new Uint8Array(stride);
  const cur = new Uint8Array(stride);
  const paeth = (a, b, c) => {
    const p = a + b - c;
    const pa = Math.abs(p - a), pb = Math.abs(p - b), pc = Math.abs(p - c);
    return pa <= pb && pa <= pc ? a : pb <= pc ? b : c;
  };
  for (let y = 0; y < height; y++) {
    const rowOff = y * (stride + 1);
    const filter = raw[rowOff];
    for (let x = 0; x < stride; x++) {
      const v = raw[rowOff + 1 + x];
      const a = x >= bpp ? cur[x - bpp] : 0;
      const b = prev[x];
      const c = x >= bpp ? prev[x - bpp] : 0;
      if (filter === 0) cur[x] = v;
      else if (filter === 1) cur[x] = (v + a) & 255;
      else if (filter === 2) cur[x] = (v + b) & 255;
      else if (filter === 3) cur[x] = (v + ((a + b) >> 1)) & 255;
      else if (filter === 4) cur[x] = (v + paeth(a, b, c)) & 255;
      else throw new Error(`PNG filter không hợp lệ: ${filter}`);
    }
    prev.set(cur);
    for (let x = 0; x < width; x++) {
      const di = (y * width + x) * 4;
      const si = x * bpp;
      if (colorType === 6) {
        out[di] = cur[si]; out[di + 1] = cur[si + 1]; out[di + 2] = cur[si + 2]; out[di + 3] = cur[si + 3];
      } else if (colorType === 2) {
        out[di] = cur[si]; out[di + 1] = cur[si + 1]; out[di + 2] = cur[si + 2]; out[di + 3] = 255;
      } else if (colorType === 4) {
        out[di] = out[di + 1] = out[di + 2] = cur[si]; out[di + 3] = cur[si + 1];
      } else if (colorType === 0) {
        out[di] = out[di + 1] = out[di + 2] = cur[si]; out[di + 3] = 255;
      } else if (colorType === 3 && plte) {
        const pi = cur[si];
        out[di] = plte[pi * 3]; out[di + 1] = plte[pi * 3 + 1]; out[di + 2] = plte[pi * 3 + 2];
        out[di + 3] = trns && pi < trns.length ? trns[pi] : 255;
      }
    }
  }
  return { width, height, data: out };
}
