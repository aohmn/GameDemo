// lib/png.mjs — Pure-JS + zlib RGBA PNG encoder/decoder, 3×5 bitmap font, and contact sheet writer.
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

export function crc32(buf) {
  let c = 0xffffffff;
  for (let i = 0; i < buf.length; i++) c = CRC_TABLE[(c ^ buf[i]) & 0xff] ^ (c >>> 8);
  return (c ^ 0xffffffff) >>> 0;
}

export function pngChunk(type, data) {
  const len = data.length;
  const out = Buffer.alloc(12 + len);
  out.writeUInt32BE(len, 0);
  out.write(type, 4, 4, 'ascii');
  if (len) data.copy(out, 8);
  out.writeUInt32BE(crc32(out.subarray(4, 8 + len)), 8 + len);
  return out;
}

export function encodePNG(rgba, width, height) {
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

export function decodePNG(buf) {
  if (buf.length < 33 || buf[0] !== 137 || buf[1] !== 80 || buf[2] !== 78 || buf[3] !== 71) {
    throw new Error('File không phải PNG hợp lệ');
  }
  let pos = 8, width = 0, height = 0, bitDepth = 0, colorType = 0, interlace = 0;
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
  if (bitDepth !== 8 || interlace !== 0) throw new Error(`PNG không hỗ trợ (bit=${bitDepth}, interlace=${interlace})`);
  const bpp = colorType === 6 ? 4 : colorType === 2 ? 3 : colorType === 4 ? 2 : colorType === 3 ? 1 : colorType === 0 ? 1 : 0;
  if (!bpp) throw new Error(`PNG colorType không hỗ trợ: ${colorType}`);
  const stride = width * bpp;
  const raw = zlib.inflateSync(Buffer.concat(idats));
  const out = new Uint8Array(width * height * 4);
  const prev = new Uint8Array(stride);
  const cur = new Uint8Array(stride);
  const paeth = (a, b, c) => {
    const p = a + b - c, pa = Math.abs(p - a), pb = Math.abs(p - b), pc = Math.abs(p - c);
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

export const FONT_3X5 = {
  '0': [7,5,5,5,7], '1': [2,6,2,2,7], '2': [7,1,7,4,7], '3': [7,1,7,1,7], '4': [5,5,7,1,1],
  '5': [7,4,7,1,7], '6': [7,4,7,5,7], '7': [7,1,1,2,2], '8': [7,5,7,5,7], '9': [7,5,7,1,7],
  'A': [2,5,7,5,5], 'B': [6,5,6,5,6], 'C': [7,4,4,4,7], 'D': [6,5,5,5,6], 'E': [7,4,6,4,7],
  'F': [7,4,6,4,4], 'G': [7,4,5,5,7], 'H': [5,5,7,5,5], 'I': [7,2,2,2,7], 'J': [1,1,1,5,7],
  'K': [5,5,6,5,5], 'L': [4,4,4,4,7], 'M': [5,7,7,5,5], 'N': [5,7,7,7,5], 'O': [7,5,5,5,7],
  'P': [7,5,7,4,4], 'Q': [7,5,5,7,1], 'R': [6,5,6,5,5], 'S': [7,4,7,1,7], 'T': [7,2,2,2,2],
  'U': [5,5,5,5,7], 'V': [5,5,5,5,2], 'W': [5,5,7,7,5], 'X': [5,5,2,5,5], 'Y': [5,5,2,2,2],
  'Z': [7,1,2,4,7], '-': [0,0,7,0,0], '_': [0,0,0,0,7], ':': [0,2,0,2,0], ' ': [0,0,0,0,0]
};

export function drawDigits(rgba, cw, ch, text, ox, oy, col) {
  let x = ox;
  for (const ch0 of String(text).toUpperCase()) {
    const g = FONT_3X5[ch0];
    if (!g) { x += 3; continue; }
    for (let r = 0; r < 5; r++) {
      for (let b = 0; b < 3; b++) {
        if ((g[r] >> (2 - b)) & 1) {
          const px = x + b, py = oy + r;
          if (px >= 0 && py >= 0 && px < cw && py < ch) {
            const k = (py * cw + px) * 4;
            rgba[k] = col[0]; rgba[k + 1] = col[1]; rgba[k + 2] = col[2]; rgba[k + 3] = 255;
          }
        }
      }
    }
    x += 4;
  }
}

export function writeContactSheetPNG(framesData, outPath, { optCols = null, optScale = null, quiet = false } = {}) {
  if (!framesData.length) return;
  const maxW = Math.max(...framesData.map(f => f.W));
  const maxH = Math.max(...framesData.map(f => f.H));
  const skinNames = [...new Set(framesData.map(f => f.skin || 'default'))];
  const multiSkin = skinNames.length > 1;
  const firstSkinCount = multiSkin ? framesData.filter(f => (f.skin || 'default') === skinNames[0]).length : framesData.length;
  const cols = optCols ? Math.max(1, Math.min(16, parseInt(optCols, 10) || 1))
    : (multiSkin ? Math.min(12, firstSkinCount)
      : (framesData.length <= 4 ? framesData.length : (maxW >= 128 ? 4 : Math.min(6, Math.ceil(Math.sqrt(framesData.length))))));
  const rows = Math.ceil(framesData.length / cols);
  const pad = 10, gap = 10, topLabel = 8;
  const calcSize = sc => ({
    w: pad * 2 + cols * (maxW * sc) + (cols - 1) * gap,
    h: pad * 2 + rows * (maxH * sc + topLabel) + (rows - 1) * gap
  });
  const baseScale = maxW <= 32 ? 4 : maxW <= 64 ? 3 : maxW <= 128 ? 2 : 1;
  let scale = optScale ? Math.max(1, Math.min(8, parseInt(optScale, 10) || 1)) : baseScale;
  if (!optScale) {
    while (scale > 1 && (calcSize(scale).w > 1800 || calcSize(scale).h > 1800)) scale--;
  }
  const { w: sheetW, h: sheetH } = calcSize(scale);
  if (!quiet) {
    if (optScale) {
      const ideal = Math.max(1, Math.min(8, (() => { let s = baseScale; while (s > 1 && (calcSize(s).w > 1800 || calcSize(s).h > 1800)) s--; return s; })()));
      if ((sheetW > 2400 || sheetH > 2400) && scale > 1) {
        console.log(`GỢI Ý Ảnh contact sheet hơi lớn (${sheetW}×${sheetH}); có thể thử --scale ${ideal}`);
      } else if (maxW * scale < 96 && scale < 4) {
        console.log(`GỢI Ý Ô sprite khá nhỏ (${maxW * scale}×${maxH * scale}px); có thể thử --scale ${Math.min(4, Math.ceil(96 / maxW))}`);
      }
    } else if (scale < baseScale) {
      console.log(`GỢI Ý Đã tự giảm --scale về ${scale}× để vừa khung (${sheetW}×${sheetH}); dùng --scale ${baseScale} nếu muốn soi chi tiết gốc.`);
    }
  }
  const cellW = maxW * scale, cellH = maxH * scale;
  const img = new Uint8ClampedArray(sheetW * sheetH * 4);
  for (let i = 0; i < img.length; i += 4) { img[i] = 15; img[i + 1] = 22; img[i + 2] = 34; img[i + 3] = 255; }
  const chk = Math.max(4, scale * 2);
  const setPx = (x, y, c) => {
    if (x < 0 || y < 0 || x >= sheetW || y >= sheetH) return;
    const i = (y * sheetW + x) * 4;
    img[i] = c[0]; img[i + 1] = c[1]; img[i + 2] = c[2]; img[i + 3] = 255;
  };
  const rowLegend = new Map();
  framesData.forEach((fd, idx) => {
    const col = idx % cols, row = Math.floor(idx / cols);
    const ox = pad + col * (cellW + gap);
    const oy = pad + row * (cellH + topLabel + gap) + topLabel;
    const skLbl = fd.skin || 'default';
    if (multiSkin && !rowLegend.has(row)) rowLegend.set(row, skLbl);
    if (multiSkin && col === 0) {
      const shortSk = skLbl.slice(0, Math.max(4, Math.floor((cellW - 14) / 4)));
      drawDigits(img, sheetW, sheetH, `${shortSk} ${fd.fi || (idx + 1)}`, ox, oy - 7, [75, 209, 188]);
    } else if (multiSkin) {
      drawDigits(img, sheetW, sheetH, fd.fi || (idx + 1), ox, oy - 7, [155, 174, 198]);
    } else {
      drawDigits(img, sheetW, sheetH, idx + 1, ox, oy - 7, [155, 174, 198]);
    }
    for (let y = 0; y < cellH; y++) {
      for (let x = 0; x < cellW; x++) {
        const dark = ((Math.floor(x / chk) + Math.floor(y / chk)) & 1) === 0;
        const c = dark ? [30, 41, 59] : [45, 58, 79];
        const di = ((oy + y) * sheetW + (ox + x)) * 4;
        img[di] = c[0]; img[di + 1] = c[1]; img[di + 2] = c[2]; img[di + 3] = 255;
      }
    }
    const offX = Math.floor((maxW - fd.W) / 2);
    const offY = Math.floor(maxH - fd.H);
    for (let sy = 0; sy < fd.H; sy++) {
      for (let sx = 0; sx < fd.W; sx++) {
        const si = (sy * fd.W + sx) * 4;
        const a = fd.buf[si + 3];
        if (!a) continue;
        const sa = a / 255;
        const r0 = fd.buf[si], g0 = fd.buf[si + 1], b0 = fd.buf[si + 2];
        for (let dy = 0; dy < scale; dy++) {
          for (let dx = 0; dx < scale; dx++) {
            const px = ox + (offX + sx) * scale + dx;
            const py = oy + (offY + sy) * scale + dy;
            const di = (py * sheetW + px) * 4;
            img[di] = Math.round(r0 * sa + img[di] * (1 - sa));
            img[di + 1] = Math.round(g0 * sa + img[di + 1] * (1 - sa));
            img[di + 2] = Math.round(b0 * sa + img[di + 2] * (1 - sa));
            img[di + 3] = 255;
          }
        }
      }
    }
    for (let x = -1; x <= cellW; x++) { setPx(ox + x, oy - 1, [54, 72, 99]); setPx(ox + x, oy + cellH, [54, 72, 99]); }
    for (let y = 0; y < cellH; y++) { setPx(ox - 1, oy + y, [54, 72, 99]); setPx(ox + cellW, oy + y, [54, 72, 99]); }
    if (fd.anchor && Number.isFinite(fd.anchor.x) && Number.isFinite(fd.anchor.y)) {
      const ax = ox + Math.round((offX + fd.anchor.x + 0.5) * scale);
      const ay = oy + Math.round((offY + fd.anchor.y + 0.5) * scale);
      for (let t = -3; t <= -1; t++) { setPx(ax, oy + cellH - t, [75, 209, 188]); setPx(ox - 1 + t, ay, [75, 209, 188]); setPx(ox + cellW - t, ay, [75, 209, 188]); }
    }
  });
  fs.writeFileSync(outPath, encodePNG(img, sheetW, sheetH));
  const skinNote = multiSkin ? `, ${skinNames.length} skin` : '';
  console.log(`PNG  Đã xuất contact sheet: ${outPath} (${sheetW}×${sheetH}, ${framesData.length} ô${skinNote}, scale ${scale}×)`);
  if (multiSkin && !quiet) {
    console.log('     Các hàng skin: ' + [...rowLegend.entries()].map(([r, s]) => `Hàng ${r + 1}: ${s}`).join(' | '));
  }
}
