// lib/checks.mjs — Color/CIELAB contrast, palette presets, stray pixel, boxy silhouette & quad metrics.
import fs from 'fs';
import path from 'path';

// Landmarks bắt buộc theo loại asset (khớp với kiểm tra trong Sprite Studio HTML)
export const REQ_LM = {
  character: ['head', 'torso', 'leftHand', 'rightHand', 'leftFoot', 'rightFoot'],
  fishing_rod: ['handle', 'grip', 'tip'], fishing_line: ['start', 'end'],
  shirt: ['neckline', 'leftShoulder', 'rightShoulder', 'hem'], clothing: ['neckline', 'leftShoulder', 'rightShoulder', 'hem'],
  pants: ['waistband', 'leftLeg', 'rightLeg', 'leftCuff', 'rightCuff'],
  vfx: ['origin', 'extent'], tree: ['trunkBase', 'trunkTop', 'crown'], foliage: ['trunkBase', 'crown'],
  rock: ['center', 'edge'], water: ['surface', 'depth'], terrain: ['topLeft', 'topRight', 'base'],
  prop: ['center', 'top', 'bottom'], animal: ['head', 'bodyCenter', 'tailBase'], tile: [], tilemap: [], ui: [], fish: []
};

export function resolveColorHex(val, pal, seen = new Set()) {
  if (typeof val !== 'string') return null;
  const q = val.trim();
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

export function rgbToLab(rgb) {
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

export function deltaE76(a, b) {
  return Math.hypot(a[0] - b[0], a[1] - b[1], a[2] - b[2]);
}

export function checkPaletteContrast(pal, label, designSpec, skinKey, warn) {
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

export function findStrayPixels(buf, W, H) {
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
    if (!nearMain) stray.push({ x: c[0][0], y: c[0][1], size: c.length, points: c });
  }
  return stray;
}

export function cleanStrayPixels(buf, W, H) {
  const stray = findStrayPixels(buf, W, H);
  if (!stray.length) return { cleanedPixels: 0, clusters: [] };
  let cleanedPixels = 0;
  for (const s of stray) {
    for (const [x, y] of s.points) {
      const o = (y * W + x) * 4;
      buf[o] = 0; buf[o + 1] = 0; buf[o + 2] = 0; buf[o + 3] = 0;
      cleanedPixels++;
    }
  }
  return { cleanedPixels, clusters: stray.map(({ x, y, size }) => ({ x, y, size })) };
}

export function __cliQuadInfo(W, H, ppu = 32, scale = 1) {
  const safePpu = Number(ppu) > 0 ? Number(ppu) : 32;
  const safeSc = Number(scale) > 0 ? Number(scale) : 1;
  return {
    quadSize: [+(W / safePpu).toFixed(4), +(H / safePpu).toFixed(4)],
    aspectRatio: +(W / Math.max(1, H)).toFixed(4),
    pixelSize: +(1 / (safePpu * safeSc)).toFixed(6)
  };
}

export function __cliCheckBoxyMetrics(buf, W, H) {
  let x0 = W, x1 = -1, y0 = H, y1 = -1, opaque = 0;
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      if (buf[(y * W + x) * 4 + 3] > 20) {
        opaque++;
        if (x < x0) x0 = x;
        if (x > x1) x1 = x;
        if (y < y0) y0 = y;
        if (y > y1) y1 = y;
      }
    }
  }
  if (!opaque || x1 < x0 || y1 < y0) return null;
  const bw = x1 - x0 + 1, bh = y1 - y0 + 1;
  const fillRatio = opaque / (bw * bh);
  const maxRun = (len, fn) => {
    let best = 0, cur = 0;
    for (let i = 0; i < len; i++) {
      if (fn(i)) { cur++; if (cur > best) best = cur; } else cur = 0;
    }
    return best;
  };
  const isOp = (x, y) => buf[(y * W + x) * 4 + 3] > 20;
  const topRun = maxRun(bw, i => isOp(x0 + i, y0)) / bw;
  const leftRun = maxRun(bh, i => isOp(x0, y0 + i)) / bh;
  const rightRun = maxRun(bh, i => isOp(x1, y0 + i)) / bh;
  const sideRun = Math.max(leftRun, rightRun);
  return { bw, bh, x0, x1, y0, y1, opaque, fillRatio, topRun, sideRun, leftRun, rightRun };
}

const presetCache = new Map();
export function loadPalettePreset(ref, baseDir, warn) {
  if (!ref) return null;
  const cacheKey = `${baseDir}|${ref}`;
  if (presetCache.has(cacheKey)) return presetCache.get(cacheKey);
  const candidates = [
    ref,
    path.join(baseDir, 'presets', ref),
    path.join(baseDir, 'presets', ref + '.palette.json'),
    path.join(baseDir, ref + '.palette.json')
  ];
  const found = candidates.find(c => fs.existsSync(c) && fs.statSync(c).isFile());
  if (!found) {
    warn(`Không tìm thấy bảng màu preset "${ref}" (đã tìm trong presets/).`);
    presetCache.set(cacheKey, null);
    return null;
  }
  const json = JSON.parse(fs.readFileSync(found, 'utf8'));
  const palObj = json.palette && typeof json.palette === 'object' ? json.palette : json;
  const entries = [];
  for (const [k, v] of Object.entries(palObj)) {
    const rgb = resolveColorHex(v, palObj);
    if (rgb) entries.push({ name: k, hex: String(v).toLowerCase(), rgb, lab: rgbToLab(rgb) });
  }
  const preset = { name: json.name || path.basename(found), outline: json.outline || null, tolerance: Number(json.defaultDeltaE) || 12, entries, path: found };
  presetCache.set(cacheKey, preset);
  return preset;
}

export function checkBufferAgainstPreset(buf, W, H, preset, label, warn) {
  if (!preset || !preset.entries.length) return;
  const counts = new Map();
  let total = 0;
  for (let i = 0; i < buf.length; i += 4) {
    if (buf[i + 3] <= 20) continue;
    total++;
    const key = (buf[i] << 16) | (buf[i + 1] << 8) | buf[i + 2];
    counts.set(key, (counts.get(key) || 0) + 1);
  }
  if (!total) return;
  const off = [];
  let offPx = 0;
  for (const [key, cnt] of counts) {
    const r = (key >> 16) & 255, g = (key >> 8) & 255, b = key & 255;
    const lab = rgbToLab([r, g, b]);
    let best = null, bestD = Infinity;
    for (const e of preset.entries) {
      const d = deltaE76(lab, e.lab);
      if (d < bestD) { bestD = d; best = e; }
    }
    if (bestD > preset.tolerance) {
      offPx += cnt;
      const hex = '#' + [r, g, b].map(v => v.toString(16).padStart(2, '0')).join('');
      off.push({ hex, cnt, best, dE: bestD });
    }
  }
  if (off.length) {
    off.sort((a, b) => b.cnt - a.cnt);
    const pct = (100 * offPx / total).toFixed(1);
    const sample = off.slice(0, 4).map(o => `${o.hex}→${o.best.name}(${o.best.hex}, ΔE=${o.dE.toFixed(1)})`).join(', ');
    warn(`${label}: lệch bảng màu "${preset.name}" (${off.length} màu, ${pct}% px, ngưỡng ΔE≤${preset.tolerance}): ${sample}${off.length > 4 ? ', ...' : ''}`);
  }
}

export function listPresets(baseDir) {
  const presetsDir = path.join(baseDir, 'presets');
  const palettes = [];
  const templates = [];
  if (fs.existsSync(presetsDir)) {
    for (const f of fs.readdirSync(presetsDir).sort()) {
      if (f.endsWith('.palette.json')) {
        let desc = '';
        try { desc = JSON.parse(fs.readFileSync(path.join(presetsDir, f), 'utf8')).description || ''; } catch { /* ignore */ }
        palettes.push({ name: f.replace(/\.palette\.json$/, ''), file: `presets/${f}`, description: desc });
      } else if (f.endsWith('.json')) {
        templates.push({ name: f.replace(/\.json$/, ''), file: `presets/${f}` });
      }
    }
    const tplDir = path.join(presetsDir, 'templates');
    if (fs.existsSync(tplDir)) {
      for (const f of fs.readdirSync(tplDir).sort()) {
        if (f.endsWith('.json')) templates.push({ name: f.replace(/\.json$/, ''), file: `presets/templates/${f}` });
      }
    }
  }
  return { palettes, templates };
}

