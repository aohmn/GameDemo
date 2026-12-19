#!/usr/bin/env node
// sprite-check.mjs — kiểm tra JSON sprite-agent bằng CHÍNH bộ vẽ trong Sprite Studio 3.0 (không cần trình duyệt).
// Dùng:  node sprite-check.mjs file1.json [file2.json ...] [--compare other.json]
//        [--ascii N] [--png [out.png]] [--export-pack dir] [--export-frames dir] [--pad N]
//        [--cols N] [--scale N] [--post] [--raw] [--skin tên | --all-skins] [--html Sprite-Studio-3_0.html]
import fs from 'fs';
import path from 'path';
import zlib from 'zlib';
import { fileURLToPath } from 'url';

const args = process.argv.slice(2);
const valFlags = new Set(['--ascii', '--html', '--skin', '--cols', '--scale', '--compare', '--export-pack', '--export-frames', '--pad']);
const arg = k => {
  const i = args.indexOf(k);
  return i >= 0 && i + 1 < args.length && !args[i + 1].startsWith('--') ? args[i + 1] : null;
};
const pngArg = () => {
  const i = args.indexOf('--png');
  return i >= 0 && i + 1 < args.length && /\.png$/i.test(args[i + 1]) ? args[i + 1] : null;
};
const has = k => args.includes(k);

// Collect input JSON files (supports multiple positional files and --compare)
const files = [];
for (let i = 0; i < args.length; i++) {
  const cur = args[i];
  if (cur === '--compare') {
    if (i + 1 < args.length && !args[i + 1].startsWith('--')) files.push(args[++i]);
    continue;
  }
  if (cur === '--png') {
    if (i + 1 < args.length && !args[i + 1].startsWith('--') && /\.png$/i.test(args[i + 1])) i++;
    continue;
  }
  if (valFlags.has(cur)) { i++; continue; }
  if (cur.startsWith('--')) continue;
  files.push(cur);
}

if (!files.length) {
  console.log('Dùng: node sprite-check.mjs file1.json [file2.json] [--compare other.json] [--ascii N] [--png [out.png]] [--export-pack dir] [--export-frames dir] [--pad N] [--cols N] [--scale N] [--post|--raw] [--skin tên | --all-skins] [--html Sprite-Studio-3_0.html]');
  process.exit(2);
}

const here = path.dirname(fileURLToPath(import.meta.url));
let html = arg('--html');
if (!html) {
  const c = [...fs.readdirSync(here), ...fs.readdirSync('.')]
    .filter(f => /^Sprite-Studio.*\.html$/i.test(f) || f === 'index.html')
    .sort()
    .reverse();
  html = c.map(f => fs.existsSync(path.join(here, f)) ? path.join(here, f) : f)
    .find(f => fs.existsSync(f) && fs.readFileSync(f, 'utf8').includes('/*RS*/'));
}
if (!html) {
  console.log('Không tìm thấy file Sprite-Studio*.html (Sprite Studio 3.0). Dùng --html <đường dẫn>.');
  process.exit(2);
}

const src = fs.readFileSync(html, 'utf8');
const blk = src.slice(src.indexOf('/*RS*/'), src.indexOf('/*RE*/'));
const { ht, __comp, __compLayers, __tileCheck, __post, __renderRig, __xf, __xfMat } =
  new Function(blk + ';return{ht,__comp,__compLayers,__tileCheck,__post,__renderRig,__xf,__xfMat}')();

const forcePost = has('--post');
const rawOnly = has('--raw');
const skName = arg('--skin');
const allSkins = has('--all-skins');

let err = 0;
const bad = m => { err++; console.log('LỖI  ' + m); };
const warn = m => console.log('CẢNH BÁO ' + m);

// --- Color & CIELAB helpers for palette contrast checks ---
function resolveColorHex(val, pal, seen = new Set()) {
  if (typeof val !== 'string') return null;
  let q = val.trim();
  if (q.startsWith('$')) {
    const k = q.slice(1);
    if (!pal || !(k in pal) || seen.has(k)) return null;
    seen.add(k);
    return resolveColorHex(pal[k], pal, seen);
  }
  const m = /^#([0-9a-f]{3,4}|[0-9a-f]{6}|[0-9a-f]{8})$/i.exec(q);
  if (!m) return null;
  let h = m[1];
  if (h.length === 3 || h.length === 4) h = [...h].map(c => c + c).join('');
  if (h.length === 8 && parseInt(h.slice(6, 8), 16) < 128) return null;
  return [parseInt(h.slice(0, 2), 16), parseInt(h.slice(2, 4), 16), parseInt(h.slice(4, 6), 16)];
}

function rgbToLab(rgb) {
  const lin = v => {
    const c = v / 255;
    return c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
  };
  const r = lin(rgb[0]), g = lin(rgb[1]), b = lin(rgb[2]);
  const x = (0.4124564 * r + 0.3575761 * g + 0.1804375 * b) / 0.95047;
  const y = (0.2126729 * r + 0.7151522 * g + 0.0721750 * b);
  const z = (0.0193339 * r + 0.1191920 * g + 0.9503041 * b) / 1.08883;
  const f = t => t > 0.008856 ? Math.cbrt(t) : (7.787 * t + 16 / 116);
  const fx = f(x), fy = f(y), fz = f(z);
  return [116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz)];
}

function checkPaletteContrast(pal, label, designSpec, skinKey) {
  if (Array.isArray(designSpec?.materials)) {
    for (let i = 0; i < designSpec.materials.length; i++) {
      const rawMat = designSpec.materials[i];
      const mat = (skinKey && rawMat?.skins?.[skinKey] && typeof rawMat.skins[skinKey] === 'object')
        ? Object.assign({}, rawMat, rawMat.skins[skinKey])
        : rawMat;
      const name = mat?.name || `material-${i + 1}`;
      const sh = resolveColorHex(mat?.shadow, pal);
      const bs = resolveColorHex(mat?.base, pal);
      const hi = resolveColorHex(mat?.highlight, pal);
      if (sh && bs && hi) {
        const Lsh = rgbToLab(sh)[0], Lbs = rgbToLab(bs)[0], Lhi = rgbToLab(hi)[0];
        if (Lsh >= Lbs || Lbs >= Lhi) {
          warn(`${label}: vật liệu "${name}" sai thứ tự sáng tối (L* shadow=${Lsh.toFixed(1)}, base=${Lbs.toFixed(1)}, hi=${Lhi.toFixed(1)})`);
        } else {
          if (Math.abs(Lbs - Lsh) < 8) warn(`${label}: vật liệu "${name}" shadow–base quá gần độ sáng (ΔL*=${Math.abs(Lbs - Lsh).toFixed(1)} < 8), dễ bệt màu`);
          if (Math.abs(Lhi - Lbs) < 8) warn(`${label}: vật liệu "${name}" base–highlight quá gần độ sáng (ΔL*=${Math.abs(Lhi - Lbs).toFixed(1)} < 8), thiếu độ nổi khối`);
        }
      } else if (sh && bs) {
        const Lsh = rgbToLab(sh)[0], Lbs = rgbToLab(bs)[0];
        if (Lsh >= Lbs) warn(`${label}: vật liệu "${name}" shadow (L*=${Lsh.toFixed(1)}) không tối hơn base (L*=${Lbs.toFixed(1)})`);
        else if (Lbs - Lsh < 8) warn(`${label}: vật liệu "${name}" shadow–base quá gần độ sáng (ΔL*=${(Lbs - Lsh).toFixed(1)} < 8), dễ bệt màu`);
      } else if (bs && hi) {
        const Lbs = rgbToLab(bs)[0], Lhi = rgbToLab(hi)[0];
        if (Lbs >= Lhi) warn(`${label}: vật liệu "${name}" base (L*=${Lbs.toFixed(1)}) không tối hơn highlight (L*=${Lhi.toFixed(1)})`);
        else if (Lhi - Lbs < 8) warn(`${label}: vật liệu "${name}" base–highlight quá gần độ sáng (ΔL*=${(Lhi - Lbs).toFixed(1)} < 8), thiếu độ nổi khối`);
      } else if (sh && hi) {
        const Lsh = rgbToLab(sh)[0], Lhi = rgbToLab(hi)[0];
        if (Lsh >= Lhi) warn(`${label}: vật liệu "${name}" shadow (L*=${Lsh.toFixed(1)}) không tối hơn highlight (L*=${Lhi.toFixed(1)})`);
        else if (Lhi - Lsh < 8) warn(`${label}: vật liệu "${name}" shadow–highlight quá gần độ sáng (ΔL*=${(Lhi - Lsh).toFixed(1)} < 8), dễ bệt màu`);
      }
    }
  }
  if (!pal || typeof pal !== 'object') return;
  const resolved = new Map();
  for (const k of Object.keys(pal)) {
    const rgb = resolveColorHex(pal[k], pal);
    if (rgb) resolved.set(k, rgbToLab(rgb));
  }
  // Group tokens by root stem (e.g. skin / skin_sh / skin_hi / skin2; dk / md / hi; coat_dk / coat_md / coat_hi)
  const groups = new Map();
  const parseKey = k => {
    if (/^(out|line|ink|eye)/i.test(k)) return null;
    if (/^(dk|dark)$/i.test(k)) return { stem: '_ramp', role: 'sh' };
    if (/^(md|mid|base)$/i.test(k)) return { stem: '_ramp', role: 'base' };
    if (/^(hi|high|lt|light)$/i.test(k)) return { stem: '_ramp', role: 'hi' };
    let m = /^(.+?)[_-]?(sh|shadow|dk|dark)$/i.exec(k);
    if (m && m[1].length >= 2) return { stem: m[1].toLowerCase(), role: 'sh' };
    m = /^(.+?)[_-]?(hi|high|highlight|lt|light)$/i.exec(k);
    if (m && m[1].length >= 2) return { stem: m[1].toLowerCase(), role: 'hi' };
    m = /^(.+?)[_-]?(md|mid|base)$/i.exec(k);
    if (m && m[1].length >= 2) return { stem: m[1].toLowerCase(), role: 'base' };
    m = /^(.+?)([123])$/.exec(k);
    if (m && m[1].length >= 2) return { stem: m[1].toLowerCase(), role: 'v' + m[2] };
    return { stem: k.toLowerCase(), role: 'base' };
  };
  for (const [k, lab] of resolved) {
    const p = parseKey(k);
    if (!p) continue;
    if (!groups.has(p.stem)) groups.set(p.stem, []);
    groups.get(p.stem).push({ key: k, role: p.role, lab });
  }
  const warnedPairs = new Set();
  for (const [, items] of groups) {
    if (items.length < 2) continue;
    for (let i = 0; i < items.length; i++) {
      for (let j = i + 1; j < items.length; j++) {
        const a = items[i], b = items[j];
        const pairId = [a.key, b.key].sort().join('|');
        if (warnedPairs.has(pairId)) continue;
        warnedPairs.add(pairId);
        const dL = Math.abs(a.lab[0] - b.lab[0]);
        if (dL < 8.0) {
          warn(`${label}: cặp màu "${a.key}" & "${b.key}" quá gần độ sáng (ΔL*=${dL.toFixed(1)} < 8.0), dễ bị xỉn/bệt khi thu nhỏ`);
        }
        const pair = [a, b];
        const shItem = pair.find(q => q.role === 'sh');
        const hiItem = pair.find(q => q.role === 'hi');
        const baseItem = pair.find(q => q.role === 'base');
        if (shItem && baseItem && shItem.lab[0] > baseItem.lab[0] + 1) {
          warn(`${label}: màu tối "${shItem.key}" (L*=${shItem.lab[0].toFixed(1)}) đang sáng hơn "${baseItem.key}" (L*=${baseItem.lab[0].toFixed(1)})`);
        }
        if (hiItem && baseItem && hiItem.lab[0] < baseItem.lab[0] - 1) {
          warn(`${label}: màu sáng "${hiItem.key}" (L*=${hiItem.lab[0].toFixed(1)}) đang tối hơn "${baseItem.key}" (L*=${baseItem.lab[0].toFixed(1)})`);
        }
        if (shItem && hiItem && shItem.lab[0] > hiItem.lab[0] + 1) {
          warn(`${label}: màu tối "${shItem.key}" (L*=${shItem.lab[0].toFixed(1)}) đang sáng hơn highlight "${hiItem.key}" (L*=${hiItem.lab[0].toFixed(1)})`);
        }
      }
    }
  }
}

// --- Stray isolated 1-2px pixel detector ---
function findStrayPixels(buf, W, H) {
  const N = W * H;
  const mask = new Uint8Array(N);
  for (let i = 0; i < N; i++) if (buf[i * 4 + 3] > 20) mask[i] = 1;
  const seen = new Uint8Array(N);
  const queue = new Int32Array(N);
  const comps = [];
  for (let i = 0; i < N; i++) {
    if (!mask[i] || seen[i]) continue;
    let hd = 0, tl = 0;
    queue[tl++] = i;
    seen[i] = 1;
    const pts = [];
    while (hd < tl) {
      const p = queue[hd++];
      const x = p % W, y = (p - x) / W;
      pts.push([x, y]);
      for (let dy = -1; dy <= 1; dy++) {
        for (let dx = -1; dx <= 1; dx++) {
          if (!dx && !dy) continue;
          const nx = x + dx, ny = y + dy;
          if (nx < 0 || ny < 0 || nx >= W || ny >= H) continue;
          const np = ny * W + nx;
          if (mask[np] && !seen[np]) { seen[np] = 1; queue[tl++] = np; }
        }
      }
    }
    comps.push(pts);
  }
  const main = comps.filter(c => c.length >= 8);
  if (!main.length) return [];
  const mainMask = new Uint8Array(N);
  for (const c of main) for (const [x, y] of c) mainMask[y * W + x] = 1;
  const stray = [];
  for (const c of comps) {
    if (c.length > 2) continue;
    let nearMain = false;
    for (const [x, y] of c) {
      for (let dy = -1; dy <= 1 && !nearMain; dy++) {
        for (let dx = -1; dx <= 1; dx++) {
          const nx = x + dx, ny = y + dy;
          if (nx >= 0 && ny >= 0 && nx < W && ny < H && mainMask[ny * W + nx]) {
            nearMain = true; break;
          }
        }
      }
      if (nearMain) break;
    }
    if (!nearMain) stray.push({ x: c[0][0], y: c[0][1], size: c.length });
  }
  return stray;
}

// --- Pure-JS + zlib RGBA PNG Encoder ---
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

const FONT_3X5 = {
  '0': [7,5,5,5,7], '1': [2,6,2,2,7], '2': [7,1,7,4,7], '3': [7,1,7,1,7], '4': [5,5,7,1,1],
  '5': [7,4,7,1,7], '6': [7,4,7,5,7], '7': [7,1,1,2,2], '8': [7,5,7,5,7], '9': [7,5,7,1,7],
  'A': [2,5,7,5,5], 'B': [6,5,6,5,6], 'C': [7,4,4,4,7], 'D': [6,5,5,5,6], 'E': [7,4,6,4,7],
  'F': [7,4,6,4,4], 'G': [7,4,5,5,7], 'H': [5,5,7,5,5], 'I': [7,2,2,2,7], 'J': [1,1,1,5,7],
  'K': [5,5,6,5,5], 'L': [4,4,4,4,7], 'M': [5,7,7,5,5], 'N': [5,7,7,7,5], 'O': [7,5,5,5,7],
  'P': [7,5,7,4,4], 'Q': [7,5,5,7,1], 'R': [6,5,6,5,5], 'S': [7,4,7,1,7], 'T': [7,2,2,2,2],
  'U': [5,5,5,5,7], 'V': [5,5,5,5,2], 'W': [5,5,7,7,5], 'X': [5,5,2,5,5], 'Y': [5,5,2,2,2],
  'Z': [7,1,2,4,7], '-': [0,0,7,0,0], '_': [0,0,0,0,7], ':': [0,2,0,2,0], ' ': [0,0,0,0,0]
};
function drawDigits(rgba, cw, ch, text, ox, oy, col) {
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

function writeContactSheetPNG(framesData, outPath) {
  if (!framesData.length) return;
  const maxW = Math.max(...framesData.map(f => f.W));
  const maxH = Math.max(...framesData.map(f => f.H));
  const skinNames = [...new Set(framesData.map(f => f.skin || 'default'))];
  const multiSkin = skinNames.length > 1;
  const optCols = arg('--cols');
  const optScale = arg('--scale');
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
    // Frame index digit (plus skin label on first frame of each skin row when --all-skins is active)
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
    // Checkerboard background inside cell
    for (let y = 0; y < cellH; y++) {
      for (let x = 0; x < cellW; x++) {
        const dark = ((Math.floor(x / chk) + Math.floor(y / chk)) & 1) === 0;
        const c = dark ? [30, 41, 59] : [45, 58, 79];
        const di = ((oy + y) * sheetW + (ox + x)) * 4;
        img[di] = c[0]; img[di + 1] = c[1]; img[di + 2] = c[2]; img[di + 3] = 255;
      }
    }
    // Blit sprite pixels (top-aligned / centered if mixed sizes)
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
    // 1px border outside cell
    for (let x = -1; x <= cellW; x++) { setPx(ox + x, oy - 1, [54, 72, 99]); setPx(ox + x, oy + cellH, [54, 72, 99]); }
    for (let y = 0; y < cellH; y++) { setPx(ox - 1, oy + y, [54, 72, 99]); setPx(ox + cellW, oy + y, [54, 72, 99]); }
    // External anchor ticks on cell border (teal) so feet/center alignment is obvious without covering artwork
    if (fd.anchor && Number.isFinite(fd.anchor.x) && Number.isFinite(fd.anchor.y)) {
      const ax = ox + Math.round((offX + fd.anchor.x + 0.5) * scale);
      const ay = oy + Math.round((offY + fd.anchor.y + 0.5) * scale);
      for (let t = -3; t <= -1; t++) { setPx(ax, oy + cellH - t, [75, 209, 188]); setPx(ox - 1 + t, ay, [75, 209, 188]); setPx(ox + cellW - t, ay, [75, 209, 188]); }
    }
  });
  fs.writeFileSync(outPath, encodePNG(img, sheetW, sheetH));
  const skinNote = multiSkin ? `, ${skinNames.length} skin` : '';
  console.log(`PNG  Đã xuất contact sheet: ${outPath} (${sheetW}×${sheetH}, ${framesData.length} ô${skinNote}, scale ${scale}×)`);
  if (multiSkin) {
    console.log('     Các hàng skin: ' + [...rowLegend.entries()].map(([r, s]) => `Hàng ${r + 1}: ${s}`).join(' | '));
  }
}

// --- Process each JSON file ---
const fileSummaries = [];
const exportJobs = [];
const sheetFrames = [];

for (const file of files) {
  if (!fs.existsSync(file)) { bad(`Không tìm thấy file: ${file}`); continue; }
  if (files.length > 1) console.log(`\n=== Kiểm tra: ${file} ===`);
  let txt = fs.readFileSync(file, 'utf8').replace(/^\uFEFF/, '').trim().replace(/^```(?:json)?\s*/i, '').replace(/\s*```$/, '');
  let J;
  try { J = JSON.parse(txt); }
  catch (e) {
    try { J = JSON.parse(txt.replace(/,\s*([}\]])/g, '$1')); console.log('! JSON có dấu phẩy thừa (tool vẫn tự sửa được)'); }
    catch (e2) { bad(`${file}: LỖI JSON: ${e.message}`); continue; }
  }

  if (J.format !== 'sprite-agent') bad('format phải là "sprite-agent"');
  if (J.style !== undefined && !['pixel-art', 'semi-hd'].includes(J.style)) bad('style phải là "pixel-art" hoặc "semi-hd"');
  const W = J.width, H = J.height;
  if (!Number.isInteger(W) || !Number.isInteger(H) || W < 8 || H < 8 || W > 1024 || H > 1024) {
    bad('width/height phải là số nguyên 8..1024'); continue;
  }
  if (!J.anchor || !Number.isFinite(J.anchor.x) || !Number.isFinite(J.anchor.y)) bad('thiếu anchor {x,y}');
  if (!Array.isArray(J.frames) || !J.frames.length) { bad('thiếu frames[]'); continue; }

  const checkPal = (pl, lb) => {
    if (pl === undefined) return;
    if (!pl || typeof pl !== 'object' || Array.isArray(pl)) { bad(`${lb} phải là object {token:"#RRGGBB"}`); return; }
    for (const [k, v] of Object.entries(pl)) if (typeof v !== 'string') bad(`${lb}.${k} phải là chuỗi màu`);
  };
  checkPal(J.palette, 'palette');
  if (J.skins !== undefined) {
    if (!J.skins || typeof J.skins !== 'object' || Array.isArray(J.skins)) bad('skins phải là object {tênSkin:{token:"#RRGGBB"}}');
    else for (const [sn, sp] of Object.entries(J.skins)) checkPal(sp, `skins.${sn}`);
  }
  const basePal = Object.assign({}, J.palette);
  const skinEntries = (J.skins && typeof J.skins === 'object' && !Array.isArray(J.skins)) ? Object.entries(J.skins) : [];
  if (skName) {
    const skObj = J.skins?.[skName];
    if (!skObj) bad(`Không tìm thấy skin "${skName}" trong J.skins`);
  }

  // Always check contrast & designSpec.materials on default palette AND automatically on every skin
  const palPrefix = files.length > 1 ? `${path.basename(file)} ` : '';
  checkPaletteContrast(basePal, `${palPrefix}Palette`, J.designSpec, null);
  for (const [sn, sp] of skinEntries) {
    if (sp && typeof sp === 'object' && !Array.isArray(sp)) {
      checkPaletteContrast(Object.assign({}, basePal, sp), `${palPrefix}Skin "${sn}"`, J.designSpec, sn);
    }
  }

  const variants = (allSkins && skinEntries.length)
    ? [{ name: 'default', pal: basePal }, ...skinEntries.filter(([, sp]) => sp && typeof sp === 'object' && !Array.isArray(sp)).map(([sn, sp]) => ({ name: sn, pal: Object.assign({}, basePal, sp) }))]
    : (skName && J.skins?.[skName]
        ? [{ name: skName, pal: Object.assign({}, basePal, J.skins[skName]) }]
        : [{ name: 'default', pal: basePal }]);
  if (allSkins && !skinEntries.length) {
    warn('Đã truyền --all-skins nhưng JSON không có J.skins; chỉ render bảng màu mặc định');
  }

  const rig = J.skeleton || J.rig;
  if (rig !== undefined) {
    if (!rig || typeof rig !== 'object') bad('skeleton/rig phải là object hoặc mảng xương');
    else {
      const ents = Array.isArray(rig) ? rig.map((v, i) => [String(v?.id || i), v]) : Object.entries(rig);
      if (!ents.length) warn('skeleton/rig đang rỗng');
      for (const [bk, bv] of ents) {
        if (!bv || typeof bv !== 'object' || Array.isArray(bv)) { bad(`skeleton.${bk} phải là object`); continue; }
        checkPal(bv.palette, `skeleton.${bk}.palette`);
        if (bv.parent !== undefined && !Array.isArray(rig) && !(String(bv.parent) in rig)) bad(`skeleton.${bk}: parent "${bv.parent}" không tồn tại`);
      }
    }
  }

  const kind = J.designSpec?.kind || '', isUI = kind === 'ui', isSoft = J.style === 'semi-hd' || kind === 'vfx';
  // Landmarks bắt buộc theo loại asset (khớp với kiểm tra trong Sprite Studio HTML)
  const REQ_LM = {
    character: ['head', 'torso', 'leftHand', 'rightHand', 'leftFoot', 'rightFoot'],
    fishing_rod: ['handle', 'grip', 'tip'], fishing_line: ['start', 'end'],
    shirt: ['neckline', 'leftShoulder', 'rightShoulder', 'hem'], clothing: ['neckline', 'leftShoulder', 'rightShoulder', 'hem'],
    pants: ['waistband', 'leftLeg', 'rightLeg', 'leftCuff', 'rightCuff'],
    vfx: ['origin', 'extent'], tree: ['trunkBase', 'trunkTop', 'crown'], foliage: ['trunkBase', 'crown'],
    rock: ['center', 'edge'], water: ['surface', 'depth'], terrain: ['topLeft', 'topRight', 'base'],
    prop: ['center', 'top', 'bottom'], animal: ['head', 'bodyCenter', 'tailBase'], tile: [], tilemap: [], ui: [], fish: []
  };
  if (J.designSpec && typeof J.designSpec === 'object' && kind !== 'fish') {
    if (!(kind in REQ_LM)) warn(`designSpec.kind "${kind || 'thiếu'}" chưa được HTML hỗ trợ kiểm tra cấu trúc (có: ${Object.keys(REQ_LM).join(', ')})`);
    else {
      const lms = (J.designSpec.landmarks && typeof J.designSpec.landmarks === 'object') ? J.designSpec.landmarks : {};
      const miss = [];
      for (const nm of REQ_LM[kind]) {
        const v = lms[nm];
        if (!Array.isArray(v) || v.length !== 2 || !v.every(Number.isFinite)) { miss.push(nm); continue; }
        if (v[0] < 0 || v[1] < 0 || v[0] >= W || v[1] >= H) warn(`designSpec.landmarks.${nm} nằm ngoài canvas`);
      }
      if (miss.length) warn(`designSpec.landmarks thiếu: ${miss.join(', ')} (Sprite Studio HTML cũng sẽ cảnh báo; mỗi điểm là [x,y])`);
    }
  }
  const checkStray = ['character', 'prop', 'animal', 'fish', 'shirt', 'pants', 'clothing'].includes(kind) || (!kind && !isSoft && J.style !== 'semi-hd');
  if (isUI && J.designSpec?.slice !== undefined && (!Array.isArray(J.designSpec.slice) || J.designSpec.slice.length !== 4 || !J.designSpec.slice.every(v => Number.isFinite(v) && v >= 0))) {
    bad('designSpec.slice phải là mảng 4 số [top,right,bottom,left]');
  }
  for (const bk of ['hitbox', 'hurtbox']) {
    const b = J.designSpec?.[bk];
    if (b !== undefined) {
      const arr = Array.isArray(b) ? b : [b?.x, b?.y, b?.w, b?.h];
      if (arr.length !== 4 || !arr.every(v => Number.isFinite(v))) bad(`designSpec.${bk} cần [x,y,w,h] hợp lệ`);
    }
  }

  const out = [], charStats = [];
  const multiVar = variants.length > 1;
  variants.forEach((variant, vi) => {
    const isPrimary = vi === 0;
    const skTag = multiVar ? ` [skin:${variant.name}]` : '';
    J.frames.forEach((fr, fi) => {
      if (isPrimary) checkPal(fr.palette, `Frame ${fi + 1}.palette`);
      const pal = Object.assign({}, variant.pal, fr.palette);
      const pp = J.pixelPerfect !== undefined ? !!J.pixelPerfect : true;
      const wrp = !!(fr.tileable !== undefined ? fr.tileable : J.tileable);
      const isTile = wrp || kind === 'tile' || kind === 'tilemap';
      const dfs = Object.assign({}, J.defs, fr.defs);
      let rigL = [];
      if (rig && typeof __renderRig === 'function') {
        const wr0 = [];
        try { rigL = __renderRig(J, fr, W, H, pal, pp, wrp, wr0, fi, J.frames.length); } catch (e) { if (isPrimary) bad(`Frame ${fi + 1} skeleton: ${e.message}`); }
        if (isPrimary) wr0.forEach(m => bad(`Frame ${fi + 1} skeleton: ${m}`));
      }
      const rPts = rigL.points || null;
      const rMats = rigL.matrices || null;
      const parsePtRef = ref => {
        if (typeof ref !== 'string' || ref[0] !== '@' || !rPts) return null;
        const m = /^@([^+\-,]+)(?:([+\-]\d*\.?\d+)\s*,\s*([+\-]?\d*\.?\d+))?$/.exec(ref.trim());
        if (!m) return null;
        const base = rPts.get(m[1].trim());
        return base ? [base[0] + (m[2] ? +m[2] : 0), base[1] + (m[3] ? +m[3] : 0)] : null;
      };
      const hasExplicitLayers = Array.isArray(fr.layers) && fr.layers.length;
      const rawLayers = hasExplicitLayers
        ? fr.layers
        : (!rig || fr.commands || fr.draw ? [{
            name: '(frame)',
            id: fr.id,
            parent: fr.parent,
            attach: fr.attach,
            pivot: fr.pivot,
            rotate: fr.rotate,
            outlineGroup: fr.outlineGroup,
            mergeParent: fr.mergeParent,
            skipParentOutline: fr.skipParentOutline,
            noParentOutline: fr.noParentOutline,
            innerOutline: fr.innerOutline,
            autoOutline: fr.autoOutline !== undefined ? fr.autoOutline : (fr.auto_outline !== undefined ? fr.auto_outline : fr.outline),
            hueShift: fr.hueShift !== undefined ? fr.hueShift : fr.hue_shift,
            wavePhase: fr.wavePhase !== undefined ? fr.wavePhase : fr.wave_phase,
            commands: fr.commands || fr.draw || []
          }] : []);
      const renderedLayers = [];
      rawLayers.forEach((L, li) => {
        if (isPrimary && L.blend !== undefined && !['normal', 'multiply', 'screen', 'add', 'overlay'].includes(L.blend)) {
          bad(`Frame ${fi + 1}, lớp ${li + 1} (${L.name}): blend không hợp lệ (${L.blend})`);
        }
        const wr = []; const cmds = L.commands || L.draw || [];
        if (isPrimary && (!Array.isArray(cmds) || !cmds.length)) bad(`Frame ${fi + 1}, lớp ${li + 1} (${L.name}): commands rỗng`);
        const lWavePh = L.wavePhase !== undefined ? L.wavePhase : L.wave_phase;
        const envWave = { frameIndex: fi, frameCount: J.frames.length, phase: lWavePh };
        let px = ht(cmds, W, H, dfs, 0, wr, pal, pp, wrp, void 0, rPts, envWave);
        if (isPrimary) wr.forEach(m => bad(`Frame ${fi + 1}, lớp ${li + 1} (${L.name}): ${m}`));
        if (L.parent && rMats && rMats.has(String(L.parent)) && typeof __xfMat === 'function') {
          px = __xfMat(px, W, H, rMats.get(String(L.parent)), wrp);
        } else if (typeof L.attach === 'string' && L.attach[0] === '@' && typeof __xf === 'function') {
          const p0 = parsePtRef(L.attach);
          if (p0) {
            const pv0 = Array.isArray(L.pivot) ? L.pivot : [0, 0];
            px = __xf(px, W, H, p0[0] - (+pv0[0] || 0), p0[1] - (+pv0[1] || 0), +L.rotate || 0, 1, +pv0[0] || 0, +pv0[1] || 0, false, wrp);
          }
        }
        const ao0 = L.autoOutline !== undefined ? L.autoOutline : (L.auto_outline !== undefined ? L.auto_outline : L.outline);
        const hs0 = L.hueShift !== undefined ? L.hueShift : L.hue_shift;
        renderedLayers.push({
          id: L.id !== undefined ? String(L.id) : undefined,
          name: L.name || `Layer ${li + 1}`,
          parent: L.parent !== undefined ? String(L.parent) : undefined,
          outlineGroup: L.outlineGroup !== undefined ? String(L.outlineGroup) : undefined,
          mergeParent: !!(L.mergeParent || L.skipParentOutline || L.noParentOutline),
          innerOutline: L.innerOutline,
          autoOutline: ao0,
          hueShift: hs0,
          visible: L.visible !== false,
          opacity: L.opacity ?? 1,
          blend: L.blend || 'normal',
          pixels: px
        });
      });

      let frObj = { clip: fr.clip || '', layers: [...rigL, ...renderedLayers] };
      if (!rawOnly && typeof __post === 'function') {
        const optOv = forcePost
          ? { outline: { mode: 'selective', darken: 0.45, hueShift: true }, innerOutline: true, shade: true, rimLight: true, shadow: true, pixelPerfect: pp }
          : { outline: false, innerOutline: false, shade: false, rimLight: false, shadow: false, pixelPerfect: pp };
        frObj = __post(frObj, W, H, J.anchor, J, optOv);
      }

      const compFn = ls => {
        if (typeof __compLayers === 'function') return __compLayers(ls, W, H);
        const b = new Uint8ClampedArray(W * H * 4);
        ls.forEach(L => {
          if (L.visible === false) return;
          const o = L.opacity ?? 1, px = o < 1 ? new Uint8ClampedArray(L.pixels) : L.pixels;
          if (o < 1) for (let i = 3; i < px.length; i += 4) px[i] = Math.round(px[i] * o);
          __comp(b, px, W, H);
        });
        return b;
      };

      const buf = compFn(frObj.layers);
      const bodyLayers = frObj.layers.filter(l => !/GroundShadow|AutoOutline/i.test(l.name || ''));
      const bodyBuf = bodyLayers.length ? compFn(bodyLayers) : buf;

      let n = 0, x0 = W, x1 = -1, y0 = H, y1 = -1;
      const cs = new Set();
      for (let i = 0; i < buf.length; i += 4) if (buf[i + 3]) {
        n++; const p = i / 4, x = p % W, y = (p - x) / W;
        x0 = Math.min(x0, x); x1 = Math.max(x1, x); y0 = Math.min(y0, y); y1 = Math.max(y1, y);
        cs.add(buf[i] << 16 | buf[i + 1] << 8 | buf[i + 2]);
      }
      let by0 = H, by1 = -1;
      for (let i = 0; i < bodyBuf.length; i += 4) if (bodyBuf[i + 3] > 20) {
        const y = Math.floor((i / 4) / W);
        by0 = Math.min(by0, y); by1 = Math.max(by1, y);
      }

      if (isPrimary) out.push(buf);
      sheetFrames.push({ buf, W, H, anchor: J.anchor, clip: fr.clip || '', file, skin: variant.name, fi: fi + 1 });
      if (!n) { if (isPrimary) bad(`Frame ${fi + 1}${skTag}: trống, không có pixel nào`); return; }

      const charY1 = by1 >= 0 ? by1 : y1;
      const charY0 = by1 >= 0 ? by0 : y0;
      if (isPrimary) charStats.push({ fi: fi + 1, charY1, charY0, h: charY1 - charY0 + 1, clip: fr.clip || '' });
      console.log(`Frame ${fi + 1} [${fr.clip || ''}]${skTag}: ${n}px (${(100 * n / (W * H)).toFixed(1)}% canvas), bbox x${x0}-${x1} y${y0}-${y1} (footY=${charY1}), ${cs.size} màu`);

      if (isPrimary && !isTile && !isUI && (x0 < 2 || y0 < 2 || x1 > W - 3 || y1 > H - 3)) {
        warn(`Frame ${fi + 1}: hình sát mép canvas, nên chừa lề ~4px`);
      }
      const hasPostShade = !!(J.celShade || J.rimLight || J.shade || J.innerOutline || forcePost);
      // Ngưỡng màu theo loại asset — cùng bảng với Sprite Studio HTML (24 nhân vật, 12 cần/dây câu, 40 UI, còn lại 32)
      const palLim = kind === 'character' ? 24 : (kind === 'fishing_rod' || kind === 'fishing_line') ? 12 : isUI ? 40 : 32;
      const skipPal = J.style === 'semi-hd' || ['vfx', 'water', 'lighting'].includes(kind);
      if (!skipPal && cs.size > palLim) warn(`Frame ${fi + 1}${skTag}: ${cs.size} màu — vượt ngưỡng ${palLim} màu cho loại "${kind || 'chưa phân loại'}" (HTML cũng báo mức này)`);
      if (isPrimary && n / (W * H) < (kind === 'vfx' ? 0.01 : 0.03)) warn(`Frame ${fi + 1}: hình quá nhỏ so với canvas`);
      if (isPrimary && isTile && typeof __tileCheck === 'function') {
        const seams = __tileCheck(buf, W, H);
        if (seams.length) warn(`Frame ${fi + 1}: mép tile chưa khớp (${seams.map(s => `${s.side} ${s.mismatch}/${s.total}`).join(', ')})`);
      }
      if (isPrimary && !isTile && checkStray) {
        const stray = findStrayPixels(buf, W, H);
        if (stray.length) {
          const preview = stray.slice(0, 5).map(s => `(${s.x},${s.y})${s.size > 1 ? `×${s.size}` : ''}`).join(', ');
          warn(`Frame ${fi + 1}: phát hiện ${stray.length} cụm pixel rác cô lập 1–2px ngoài rìa: ${preview}${stray.length > 5 ? ', ...' : ''}`);
        }
      }
    });
  });

  // Tighter anchor drift check within grounded character frames
  const grounded = charStats.filter(f => !/jump|leap|hop|fly|air|fall|climb|swim|float/i.test(f.clip));
  if (kind === 'character' && grounded.length && Number.isFinite(J.anchor?.y)) {
    const tol = Math.max(3, Math.round(H * 0.05));
    for (const f of grounded) {
      const diff = f.charY1 - J.anchor.y;
      if (Math.abs(diff) > tol) {
        warn(`Frame ${f.fi} [${f.clip}]: đáy chân (y=${f.charY1}) lệch ${diff > 0 ? '+' : ''}${diff}px so với anchor.y (${J.anchor.y}, ngưỡng ±${tol}px)`);
      }
    }
    if (grounded.length > 1) {
      const ys = grounded.map(f => f.charY1);
      const spread = Math.max(...ys) - Math.min(...ys);
      const spreadLim = Math.max(3, Math.round(H * 0.04));
      if (spread > spreadLim) {
        warn(`Đáy chân dao động ${spread}px giữa các frame đứng đất (${Math.min(...ys)}..${Math.max(...ys)}), nhân vật dễ bị trượt/nảy`);
      }
    }
  }

  const avgFoot = grounded.length ? grounded.reduce((s, f) => s + f.charY1, 0) / grounded.length : (charStats[0]?.charY1 ?? null);
  const avgH = charStats.length ? charStats.reduce((s, f) => s + f.h, 0) / charStats.length : null;
  fileSummaries.push({ file: path.basename(file), W, H, anchor: J.anchor, kind, avgFoot, avgH });
  if (out.length) exportJobs.push({ file, J, W, H, frames: out.slice() });

  // ASCII preview (first file or if requested)
  const an = arg('--ascii');
  if (an && file === files[0]) {
    const idx = parseInt(an, 10) - 1;
    const f = out[idx];
    if (!f) bad('Không có frame ' + an);
    else {
      const cols = Math.min(64, W), st = W / cols, rows = Math.round(H / st / 2), pal = new Map(), ch = '#@%&*+=ox-:~^';
      console.log(`\nXem trước frame ${an} (ký tự khác nhau = màu khác nhau, '.' = trong suốt):`);
      for (let r = 0; r < rows; r++) {
        let l = '';
        for (let c = 0; c < cols; c++) {
          const x = Math.min(W - 1, Math.floor((c + 0.5) * st)), y = Math.min(H - 1, Math.floor((r + 0.5) * st * 2)), i = (y * W + x) * 4;
          if (f[i + 3] < 40) { l += '.'; continue; }
          const k = f[i] << 16 | f[i + 1] << 8 | f[i + 2];
          if (!pal.has(k)) pal.set(k, ch[pal.size % ch.length]);
          l += pal.get(k);
        }
        console.log(l);
      }
    }
  }
}

// Cross-file anchor & foot alignment comparison
if (fileSummaries.length > 1) {
  console.log('\n=== So sánh đồng bộ giữa các file ===');
  const base = fileSummaries[0];
  for (let i = 1; i < fileSummaries.length; i++) {
    const cur = fileSummaries[i];
    if (cur.W !== base.W || cur.H !== base.H) {
      warn(`Kích thước canvas lệch giữa ${base.file} (${base.W}×${base.H}) và ${cur.file} (${cur.W}×${cur.H})`);
    }
    if (base.anchor && cur.anchor) {
      if (Math.abs(base.anchor.y - cur.anchor.y) > 1 || Math.abs(base.anchor.x - cur.anchor.x) > 2) {
        warn(`anchor lệch giữa ${base.file} (${base.anchor.x},${base.anchor.y}) và ${cur.file} (${cur.anchor.x},${cur.anchor.y})`);
      }
    }
    if (base.avgFoot !== null && cur.avgFoot !== null) {
      const tol = Math.max(3, Math.round(Math.max(base.H, cur.H) * 0.04));
      const df = Math.abs(base.avgFoot - cur.avgFoot);
      if (df > tol) {
        warn(`Đáy chân (footY) lệch ${df.toFixed(1)}px giữa ${base.file} (tb y=${base.avgFoot.toFixed(1)}) và ${cur.file} (tb y=${cur.avgFoot.toFixed(1)})`);
      }
    }
    if (base.avgH && cur.avgH) {
      const ratio = Math.abs(cur.avgH - base.avgH) / base.avgH;
      if (ratio > 0.14) {
        warn(`Chiều cao nhân vật lệch ${(ratio * 100).toFixed(0)}% giữa ${base.file} (${base.avgH.toFixed(1)}px) và ${cur.file} (${cur.avgH.toFixed(1)}px)`);
      }
    }
  }
}

if (has('--png') && sheetFrames.length) {
  const pngOut = pngArg() || files[0].replace(/\.json$/i, '') + '_sheet.png';
  writeContactSheetPNG(sheetFrames, pngOut);
}


// ---------- Headless Sprite Studio 3.0 Exporter (Asset Pack + Godot 4 .tres + Clean Frames) ----------
function __cliSlug(q) {
  return String(q || '').trim().toLowerCase().replace(/[^a-z0-9_-]+/g, '_').replace(/^_+|_+$/g, '');
}
function __cliNormDir(d, clip) {
  const s = String(d || '').trim().toUpperCase();
  if (['S', 'E', 'N', 'W'].includes(s)) return s;
  const m = { SOUTH: 'S', EAST: 'E', NORTH: 'N', WEST: 'W' };
  if (m[s]) return m[s];
  const r = /_(south|east|north|west|s|e|n|w)$/i.exec(String(clip || '').trim());
  if (!r) return '';
  return ({ south: 'S', east: 'E', north: 'N', west: 'W', s: 'S', e: 'E', n: 'N', w: 'W' })[r[1].toLowerCase()] || '';
}
function __cliBaseAnim(clip) {
  return String(clip || '').trim().replace(/_(south|east|north|west|s|e|n|w)$/i, '');
}
function __cliClipFps(J, clipName, defFps, fr) {
  if (fr && Number.isFinite(+fr.fps) && +fr.fps > 0) return +fr.fps;
  const cf = J && (J.clipFps || J.clip_fps);
  if (cf && typeof cf === 'object') {
    if (clipName && Number.isFinite(+cf[clipName]) && +cf[clipName] > 0) return +cf[clipName];
    const b = __cliBaseAnim(clipName);
    if (b && Number.isFinite(+cf[b]) && +cf[b] > 0) return +cf[b];
  }
  return Number.isFinite(+defFps) && +defFps > 0 ? +defFps : 8;
}
function __cliScaleNearest(srcBuf, W, H, sc) {
  if (sc <= 1) return srcBuf;
  const oW = W * sc, oH = H * sc, out = new Uint8Array(oW * oH * 4);
  for (let y = 0; y < oH; y++) {
    const sy = Math.floor(y / sc);
    for (let x = 0; x < oW; x++) {
      const sx = Math.floor(x / sc);
      const si = (sy * W + sx) * 4, di = (y * oW + x) * 4;
      out[di] = srcBuf[si]; out[di + 1] = srcBuf[si + 1]; out[di + 2] = srcBuf[si + 2]; out[di + 3] = srcBuf[si + 3];
    }
  }
  return out;
}
function __cliExtrudeCell(data, W, H, ox, oy, fw, fh, pad) {
  if (pad <= 0) return;
  const cp = (sx, sy, dx, dy) => {
    if (dx < 0 || dy < 0 || dx >= W || dy >= H || sx < 0 || sy < 0 || sx >= W || sy >= H) return;
    const si = (sy * W + sx) * 4, di = (dy * W + dx) * 4;
    data[di] = data[si]; data[di + 1] = data[si + 1]; data[di + 2] = data[si + 2]; data[di + 3] = data[si + 3];
  };
  for (let p = 1; p <= Math.min(pad, 1); p++) {
    for (let x = 0; x < fw; x++) { cp(ox + x, oy, ox + x, oy - p); cp(ox + x, oy + fh - 1, ox + x, oy + fh - 1 + p); }
    for (let y = 0; y < fh; y++) { cp(ox, oy + y, ox - p, oy + y); cp(ox + fw - 1, oy + y, ox + fw - 1 + p, oy + y); }
    cp(ox, oy, ox - p, oy - p); cp(ox + fw - 1, oy, ox + fw - 1 + p, oy - p);
    cp(ox, oy + fh - 1, ox - p, oy + fh - 1 + p); cp(ox + fw - 1, oy + fh - 1, ox + fw - 1 + p, oy + fh - 1 + p);
  }
}
function __cliMkZip(files) {
  const loc = [], dir = [];
  let off = 0;
  for (const f of files) {
    const nb = Buffer.from(f.name, 'utf8');
    const db = Buffer.from(f.data);
    const cr = crc32(db);
    const lh = Buffer.alloc(30 + nb.length);
    lh.writeUInt32LE(0x04034b50, 0); lh.writeUInt16LE(20, 4); lh.writeUInt16LE(2048, 6);
    lh.writeUInt32LE(cr, 14); lh.writeUInt32LE(db.length, 18); lh.writeUInt32LE(db.length, 22);
    lh.writeUInt16LE(nb.length, 26); nb.copy(lh, 30);
    loc.push(lh, db);
    const ch = Buffer.alloc(46 + nb.length);
    ch.writeUInt32LE(0x02014b50, 0); ch.writeUInt16LE(20, 4); ch.writeUInt16LE(20, 6); ch.writeUInt16LE(2048, 8);
    ch.writeUInt32LE(cr, 16); ch.writeUInt32LE(db.length, 20); ch.writeUInt32LE(db.length, 24);
    ch.writeUInt16LE(nb.length, 28); ch.writeUInt32LE(off, 42); nb.copy(ch, 46);
    dir.push(ch);
    off += lh.length + db.length;
  }
  const ds = dir.reduce((sum, b) => sum + b.length, 0);
  const eo = Buffer.alloc(22);
  eo.writeUInt32LE(0x06054b50, 0); eo.writeUInt16LE(files.length, 8); eo.writeUInt16LE(files.length, 10);
  eo.writeUInt32LE(ds, 12); eo.writeUInt32LE(off, 16);
  return Buffer.concat([...loc, ...dir, eo]);
}
function __cliMkGodotTres(pack, sheetFile) {
  const sh = pack.sheet || {}, fw = sh.frameWidth || 64, fh = sh.frameHeight || 64;
  const ppu = (pack.world && pack.world.pixelsPerUnit) || 32;
  const pxSz = +(1 / (ppu * ((sh && sh.scale) || 1))).toFixed(6);
  const anc = pack.anchor || { x: Math.round(fw / 2), y: fh };
  const offX = +(fw / 2 - anc.x).toFixed(2), offY = +(anc.y - fh / 2).toFixed(2);
  const frs = pack.frames || [], clips = pack.clips || {}, animObj = pack.animations || {};
  const names = Object.keys(clips).length ? Object.keys(clips) : Object.keys(animObj);
  const lines = [
    '[gd_resource type="SpriteFrames" load_steps=' + (frs.length + 2) + ' format=3]',
    '; Generated by Sprite Studio 3.0 CLI — ' + pack.name,
    '; AnimatedSprite3D: pixel_size = ' + pxSz + ', offset = Vector2(' + offX + ', ' + offY + '), texture_filter = NEAREST',
    '',
    '[ext_resource type="Texture2D" path="./' + sheetFile + '" id="1_sheet"]',
    ''
  ];
  for (const f of frs) {
    lines.push('[sub_resource type="AtlasTexture" id="AtlasTexture_' + f.index + '"]');
    lines.push('atlas = ExtResource("1_sheet")');
    lines.push('region = Rect2(' + f.x + ', ' + f.y + ', ' + f.w + ', ' + f.h + ')');
    lines.push('');
  }
  lines.push('[resource]');
  const aLines = [];
  if (!names.length) {
    const fsStr = frs.map(f => '{"duration": 1.0, "texture": SubResource("AtlasTexture_' + f.index + '")}').join(', ');
    aLines.push('{"frames": [' + fsStr + '], "loop": true, "name": &"default", "speed": ' + Number(pack.fps || 8).toFixed(2) + '}');
  } else {
    for (const nm of names) {
      let idxs = [], fps = pack.fps || 8, loop = true;
      if (clips[nm]) {
        const c = clips[nm];
        if (Array.isArray(c)) idxs = c;
        else { for (let k = c.from; k <= c.to; k++) idxs.push(k); fps = c.fps || fps; }
      } else if (animObj[nm]) {
        idxs = animObj[nm].frames || []; fps = animObj[nm].fps || fps; loop = animObj[nm].loop !== false;
      }
      const fsStr = idxs.map(i => '{"duration": 1.0, "texture": SubResource("AtlasTexture_' + i + '")}').join(', ');
      aLines.push('{"frames": [' + fsStr + '], "loop": ' + (loop ? 'true' : 'false') + ', "name": &"' + nm + '", "speed": ' + Number(fps).toFixed(2) + '}');
    }
  }
  lines.push('animations = [' + aLines.join(', ') + ']');
  return lines.join('\n') + '\n';
}

const exportPackDir = arg('--export-pack');
const exportFramesDir = arg('--export-frames');
if (exportFramesDir && exportJobs.length) {
  const sc = Math.max(1, Math.min(8, parseInt(arg('--scale') || '1', 10) || 1));
  fs.mkdirSync(exportFramesDir, { recursive: true });
  for (const job of exportJobs) {
    const name = __cliSlug(job.J.name || path.basename(job.file, '.json')) || 'asset';
    job.frames.forEach((fb, i) => {
      const scaled = __cliScaleNearest(fb, job.W, job.H, sc);
      const outP = path.join(exportFramesDir, name + '_frame_' + (i + 1) + '.png');
      fs.writeFileSync(outP, encodePNG(scaled, job.W * sc, job.H * sc));
    });
    console.log('FRAMES  Đã xuất ' + job.frames.length + ' frame PNG trong suốt sạch: ' + exportFramesDir + '/' + name + '_frame_1..' + job.frames.length + '.png (scale ' + sc + '×)');
  }
}
if (exportPackDir && exportJobs.length) {
  const sc = Math.max(1, Math.min(8, parseInt(arg('--scale') || '1', 10) || 1));
  const colsOpt = parseInt(arg('--cols') || '0', 10) || 0;
  const padFlag = arg('--pad');
  fs.mkdirSync(exportPackDir, { recursive: true });
  for (const job of exportJobs) {
    const { J, W, H, frames: rawFrames } = job;
    const D = J.designSpec || {};
    const name = __cliSlug(J.name || path.basename(job.file, '.json')) || 'asset';
    const kind = D.kind || 'unknown';
    const ppu = Number(D.ppu || J.ppu) || 32;
    const pad = padFlag !== null ? Math.max(0, Math.min(8, parseInt(padFlag, 10) || 0)) : Math.max(0, Math.min(8, Math.floor(Number(D.sheetPadding ?? J.sheetPadding) || 0)));
    const cols = colsOpt > 0 ? Math.min(colsOpt, rawFrames.length) : rawFrames.length;
    const rows = Math.ceil(rawFrames.length / cols);
    const fw = W * sc, fh = H * sc;
    const cw = fw + pad * 2, ch = fh + pad * 2;
    const sW = cols * cw, sH = rows * ch;
    const sheetBuf = new Uint8Array(sW * sH * 4);
    rawFrames.forEach((fb, fi) => {
      const scaled = __cliScaleNearest(fb, W, H, sc);
      const ox = (fi % cols) * cw + pad;
      const oy = Math.floor(fi / cols) * ch + pad;
      for (let y = 0; y < fh; y++) {
        const si = y * fw * 4;
        const di = ((oy + y) * sW + ox) * 4;
        sheetBuf.set(scaled.subarray(si, si + fw * 4), di);
      }
      if (pad > 0) __cliExtrudeCell(sheetBuf, sW, sH, ox, oy, fw, fh, pad);
    });
    const sheetFile = name + '_sheet.png';
    const sheetPng = encodePNG(sheetBuf, sW, sH);
    const defFps = Number(J.fps) || 8;
    const clips = {}, clipFps = {}, animations = {}, groups = new Map();
    const longDir = { S: 'south', E: 'east', N: 'north', W: 'west' };
    for (let i = 0; i < J.frames.length; i++) {
      const fr = J.frames[i], c = fr.clip || '';
      if (c) {
        if (!clips[c]) {
          const fp = __cliClipFps(J, c, defFps, fr);
          clips[c] = { from: i, to: i, fps: fp };
          clipFps[c] = fp;
        } else {
          clips[c].to = i;
        }
      }
      const anim = (fr.anim || '').trim() || __cliBaseAnim(c);
      const dir = __cliNormDir(fr.direction, c);
      if (anim && dir) {
        const useLong = /_(south|east|north|west)$/i.test(c);
        const key = anim + '_' + (useLong ? longDir[dir] : dir.toLowerCase());
        if (!groups.has(key)) groups.set(key, []);
        groups.get(key).push(i);
      }
    }
    for (const [k, idxs] of groups) {
      const firstF = J.frames[idxs[0]];
      animations[k] = { frames: idxs, fps: __cliClipFps(J, firstF.clip || k, defFps, firstF), loop: true };
    }
    for (const [k, idxs] of groups) {
      const isLongW = k.endsWith('_west'), isShortW = k.endsWith('_w');
      if (!isLongW && !isShortW) continue;
      const base = k.slice(0, isLongW ? -5 : -2);
      const east = groups.get(base + (isLongW ? '_east' : '_e'));
      if (east?.length && idxs.length === east.length) {
        const firstF = J.frames[idxs[0]];
        animations[k] = { frames: [...east], fps: __cliClipFps(J, firstF.clip || k, defFps, firstF), loop: true, mirror: true };
      }
    }
    const anc = J.anchor || { x: Math.round(W / 2), y: H };
    const ancS = { x: anc.x * sc, y: anc.y * sc };
    const hb = D.hitbox;
    const fp = Array.isArray(D.footprint) ? D.footprint : Array.isArray(hb) ? [hb[2], hb[2]] : /^tile/.test(kind) ? [W, H] : null;
    const pack = {
      format: 'sprite-asset-pack',
      version: 1,
      name,
      kind,
      style: J.style || null,
      sheet: { image: sheetFile, scale: sc, frameWidth: fw, frameHeight: fh, padding: pad, extrude: pad > 0 ? 1 : 0, columns: cols, rows, filter: 'nearest' },
      world: { pixelsPerUnit: ppu, frameSizeUnits: [W / ppu, H / ppu], pivot: { x: ancS.x / fw, y: ancS.y / fh } },
      godot: { pixelSize: +(1 / (ppu * sc)).toFixed(6), offset: [+(fw / 2 - ancS.x).toFixed(2), +(ancS.y - fh / 2).toFixed(2)], tres: name + '.tres' },
      anchor: ancS,
      fps: defFps,
      ...(Object.keys(clipFps).length ? { clipFps } : {}),
      tileable: !!(J.tileable || /^tile/.test(kind)),
      bakedShadow: !!J.groundShadow,
      footprintUnits: fp ? { width: fp[0] / ppu, depth: fp[1] / ppu } : null,
      facing: D.facing || (Object.keys(animations).length ? '4-dir' : 'single'),
      frames: rawFrames.map((_, p) => ({
        index: p, x: (p % cols) * cw + pad, y: Math.floor(p / cols) * ch + pad, w: fw, h: fh, clip: J.frames[p]?.clip || ''
      })),
      clips,
      ...(Object.keys(animations).length ? { animations } : {}),
      designSpec: { hitbox: D.hitbox || null, hurtbox: D.hurtbox || null, sockets: D.sockets || null, landmarks: D.landmarks || null, slice: D.slice || null },
      source: { width: W, height: H, trimOffset: { x: 0, y: 0 }, note: 'Tọa độ designSpec tính theo pixel gốc (chưa nhân scale), gốc trên-trái canvas gốc' }
    };
    const assetJson = JSON.stringify(pack, null, 2);
    const tresText = __cliMkGodotTres(pack, sheetFile);
    const sourceJson = JSON.stringify(J, null, 2);
    const filesZip = [
      { name: sheetFile, data: sheetPng },
      { name: name + '.asset.json', data: Buffer.from(assetJson, 'utf8') },
      { name: name + '.tres', data: Buffer.from(tresText, 'utf8') },
      { name: name + '.source.json', data: Buffer.from(sourceJson, 'utf8') }
    ];
    for (const f of filesZip) fs.writeFileSync(path.join(exportPackDir, f.name), f.data);
    const zipPath = path.join(exportPackDir, name + '_assetpack.zip');
    fs.writeFileSync(zipPath, __cliMkZip(filesZip));
    console.log('PACK  Đã xuất Asset Pack + Godot 4 .tres: ' + zipPath + ' (' + sW + '×' + sH + ', ' + rawFrames.length + ' frame, pad=' + pad + 'px, scale=' + sc + '×)');
  }
}

console.log(err ? `\n=> ${err} lỗi. Sửa các lệnh nêu trên rồi chạy lại.` : '\n=> OK, không có lỗi.');
process.exit(err ? 1 : 0);
