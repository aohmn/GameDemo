// lib/export.mjs — Headless Sprite Studio 3.0 exporter (Asset Pack ZIP, Godot 4 .tres/.tscn, clean frames).
import fs from 'fs';
import path from 'path';
import zlib from 'zlib';
import { crc32, encodePNG } from './png.mjs';
import { __cliQuadInfo } from './checks.mjs';

export function __cliSlug(q) {
  return String(q || '').trim().toLowerCase().replace(/[^a-z0-9_-]+/g, '_').replace(/^_+|_+$/g, '');
}

export function __cliNormDir(d, clip) {
  const s = String(d || '').trim().toUpperCase();
  if (['S', 'SE', 'E', 'NE', 'N', 'NW', 'W', 'SW'].includes(s)) return s;
  const m = { SOUTH: 'S', EAST: 'E', NORTH: 'N', WEST: 'W' };
  if (m[s]) return m[s];
  const r = /_(south|east|north|west|se|ne|nw|sw|s|e|n|w)$/i.exec(String(clip || '').trim());
  if (!r) return '';
  return ({ south: 'S', east: 'E', north: 'N', west: 'W', s: 'S', e: 'E', n: 'N', w: 'W', se: 'SE', ne: 'NE', nw: 'NW', sw: 'SW' })[r[1].toLowerCase()] || '';
}

export function __cliBaseAnim(clip) {
  return String(clip || '').trim().replace(/_(south|east|north|west|se|ne|nw|sw|s|e|n|w)$/i, '');
}

export function __cliClipFps(J, clipName, defFps, fr) {
  if (fr && Number.isFinite(+fr.fps) && +fr.fps > 0) return +fr.fps;
  const cf = J && (J.clipFps || J.clip_fps);
  if (cf && typeof cf === 'object') {
    if (clipName && Number.isFinite(+cf[clipName]) && +cf[clipName] > 0) return +cf[clipName];
    const b = __cliBaseAnim(clipName);
    if (b && Number.isFinite(+cf[b]) && +cf[b] > 0) return +cf[b];
  }
  return Number.isFinite(+defFps) && +defFps > 0 ? +defFps : 8;
}

export function __cliAutoCols(n, fw, fh, maxDim = 2048) {
  if (n <= 1) return 1;
  const cap = Math.max(1, Math.floor(maxDim / Math.max(1, fw)));
  if (n <= 4 && n <= cap && n * fw <= 1024) return n;
  const c = Math.max(1, Math.min(cap, Math.ceil(Math.sqrt(n * (fh / Math.max(1, fw))))));
  let best = c, bestWaste = Math.ceil(n / c) * c - n;
  for (let k = Math.max(1, c - 2); k <= Math.min(cap, n, c + 2); k++) {
    const r = Math.ceil(n / k), w = r * k - n;
    if (w < bestWaste || (w === bestWaste && Math.abs(k * fw - r * fh) < Math.abs(best * fw - Math.ceil(n / best) * fh))) {
      best = k; bestWaste = w;
    }
  }
  return Math.min(n, Math.max(1, best));
}

export function __cliClipLoop(J, clipName, fr) {
  if (fr && typeof fr.loop === 'boolean') return fr.loop;
  if (J && J.clipsMeta && J.clipsMeta[clipName] && typeof J.clipsMeta[clipName].loop === 'boolean') return J.clipsMeta[clipName].loop;
  if (J && J.clips && J.clips[clipName] && !Array.isArray(J.clips[clipName]) && typeof J.clips[clipName].loop === 'boolean') return J.clips[clipName].loop;
  const cl = J && (J.clipLoop || J.clip_loop);
  if (cl && typeof cl === 'object') {
    if (clipName && typeof cl[clipName] === 'boolean') return cl[clipName];
    const b = __cliBaseAnim(clipName);
    if (b && typeof cl[b] === 'boolean') return cl[b];
  }
  return true;
}

export function __cliFrameDur(fr) {
  const d = fr && (fr.duration ?? fr.dur);
  return Number.isFinite(+d) && +d > 0 ? +d : 1;
}

export function __cliDedupeFrames(rawFrames) {
  const buckets = new Map();
  const unique = [];
  const map = new Array(rawFrames.length);
  for (let i = 0; i < rawFrames.length; i++) {
    const buf = rawFrames[i];
    let h = 2166136261 >>> 0;
    const step = buf.length > 4096 ? Math.floor(buf.length / 4096) : 1;
    for (let j = 0; j < buf.length; j += step) h = Math.imul(h ^ buf[j], 16777619) >>> 0;
    h = Math.imul(h ^ buf.length, 16777619) >>> 0;
    const list = buckets.get(h) || [];
    let found = -1;
    for (const ui of list) {
      const ub = unique[ui];
      if (ub.length !== buf.length) continue;
      let same = true;
      for (let j = 0; j < buf.length; j++) { if (ub[j] !== buf[j]) { same = false; break; } }
      if (same) { found = ui; break; }
    }
    if (found < 0) {
      found = unique.length;
      unique.push(buf);
      list.push(found);
      buckets.set(h, list);
    }
    map[i] = found;
  }
  return { unique, map };
}

export function __cliScaleNearest(srcBuf, W, H, sc) {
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

export function __cliApplyAlphaScissor(srcBuf, threshold = 128) {
  const out = new Uint8Array(srcBuf.length);
  out.set(srcBuf);
  const thr = Number.isFinite(+threshold) ? +threshold : 128;
  for (let i = 3; i < out.length; i += 4) out[i] = out[i] >= thr ? 255 : 0;
  return out;
}

export function __cliQuantizeBuffer(srcBuf, maxColors = 32) {
  const lim = Math.max(2, Math.min(256, Math.floor(+maxColors) || 32));
  const counts = new Map();
  for (let i = 0; i < srcBuf.length; i += 4) {
    if (srcBuf[i + 3] === 0) continue;
    const key = (srcBuf[i] << 16) | (srcBuf[i + 1] << 8) | srcBuf[i + 2];
    counts.set(key, (counts.get(key) || 0) + 1);
  }
  const before = counts.size;
  if (before <= lim) return { buffer: new Uint8Array(srcBuf), before, after: before };
  const entries = [];
  for (const [k, c] of counts) entries.push({ r: (k >> 16) & 255, g: (k >> 8) & 255, b: k & 255, c });
  const boxes = [entries];
  while (boxes.length < lim) {
    let bestIdx = -1, bestScore = -1, bestCh = 'r';
    for (let bi = 0; bi < boxes.length; bi++) {
      const box = boxes[bi];
      if (box.length < 2) continue;
      let r0 = 255, r1 = 0, g0 = 255, g1 = 0, b0 = 255, b1 = 0;
      for (const p of box) {
        if (p.r < r0) r0 = p.r; if (p.r > r1) r1 = p.r;
        if (p.g < g0) g0 = p.g; if (p.g > g1) g1 = p.g;
        if (p.b < b0) b0 = p.b; if (p.b > b1) b1 = p.b;
      }
      const dr = r1 - r0, dg = g1 - g0, db = b1 - b0;
      const span = Math.max(dr, dg, db);
      if (span <= 0) continue;
      if (span > bestScore) {
        bestScore = span;
        bestIdx = bi;
        bestCh = dr >= dg && dr >= db ? 'r' : (dg >= db ? 'g' : 'b');
      }
    }
    if (bestIdx < 0) break;
    const box = boxes.splice(bestIdx, 1)[0];
    box.sort((a, b) => a[bestCh] - b[bestCh]);
    const total = box.reduce((s, p) => s + p.c, 0);
    let acc = 0, cut = 1;
    for (let i = 0; i < box.length - 1; i++) {
      acc += box[i].c;
      if (acc >= total * 0.5) { cut = i + 1; break; }
    }
    boxes.push(box.slice(0, cut), box.slice(cut));
  }
  const palette = boxes.map(box => {
    let rs = 0, gs = 0, bs = 0, tot = 0;
    for (const p of box) { rs += p.r * p.c; gs += p.g * p.c; bs += p.b * p.c; tot += p.c; }
    return [Math.round(rs / tot), Math.round(gs / tot), Math.round(bs / tot)];
  });
  const colorMap = new Map();
  for (const e of entries) {
    let best = palette[0], bd = Infinity;
    for (const pal of palette) {
      const dr = e.r - pal[0], dg = e.g - pal[1], db = e.b - pal[2];
      const d = dr * dr * 3 + dg * dg * 4 + db * db * 2;
      if (d < bd) { bd = d; best = pal; }
    }
    colorMap.set((e.r << 16) | (e.g << 8) | e.b, best);
  }
  const out = new Uint8Array(srcBuf.length);
  const used = new Set();
  for (let i = 0; i < srcBuf.length; i += 4) {
    const a = srcBuf[i + 3];
    if (a === 0) continue;
    const mapped = colorMap.get((srcBuf[i] << 16) | (srcBuf[i + 1] << 8) | srcBuf[i + 2]);
    out[i] = mapped[0]; out[i + 1] = mapped[1]; out[i + 2] = mapped[2]; out[i + 3] = a;
    used.add((mapped[0] << 16) | (mapped[1] << 8) | mapped[2]);
  }
  return { buffer: out, before, after: used.size };
}

export function __cliMkGodotSocketsGd(pack) {
  const sh = pack.sheet || {}, src = pack.source || {};
  const sc = sh.scale || 1;
  const ppu = (pack.world && pack.world.pixelsPerUnit) || 32;
  const pxSz = +(1 / (ppu * sc)).toFixed(6);
  const fw = src.width || Math.round((sh.frameWidth || 64) / sc);
  const fh = src.height || Math.round((sh.frameHeight || 64) / sc);
  const anc = pack.anchor || { x: Math.round(fw * sc / 2), y: fh * sc };
  const ancBase = [+(anc.x / sc).toFixed(2), +(anc.y / sc).toFixed(2)];
  const ds = pack.designSpec || {};
  const fmtVec2 = arr => 'Vector2(' + Number(arr[0]).toFixed(1) + ', ' + Number(arr[1]).toFixed(1) + ')';
  const fmtDict = (name, obj) => {
    const ents = obj && typeof obj === 'object' ? Object.entries(obj).filter(([, v]) => Array.isArray(v) && v.length === 2) : [];
    if (!ents.length) return ['const ' + name + ' := {}'];
    return [
      'const ' + name + ' := {',
      ...ents.map(([k, v]) => '\t"' + k.split(String.fromCharCode(34)).join('\\"') + '": ' + fmtVec2(v) + ','),
      '}'
    ];
  };
  const handMap = {};
  if (ds.sockets && typeof ds.sockets === 'object') {
    for (const [k, v] of Object.entries(ds.sockets)) {
      if (!Array.isArray(v) || v.length !== 2) continue;
      if (/^(hand|grip)(?:_|$)/i.test(k)) handMap[k] = v;
    }
  }
  const lines = [
    'extends RefCounted',
    '## Generated by Sprite Studio 3.0 — ' + (pack.name || 'sprite'),
    'const FRAME_SIZE := Vector2(' + fw + '.0, ' + fh + '.0)',
    'const SCALE := ' + sc,
    'const PIXEL_SIZE := ' + pxSz,
    'const QUAD_SIZE := Vector2(' + +(fw / ppu).toFixed(4) + ', ' + +(fh / ppu).toFixed(4) + ')',
    'const ANCHOR := ' + fmtVec2(ancBase),
    ...(ds.sockets && Array.isArray(ds.sockets.grip) ? ['const HAND_GRIP := ' + fmtVec2(ds.sockets.grip)] : []),
    ...fmtDict('SOCKETS', ds.sockets),
    ...fmtDict('LANDMARKS', ds.landmarks),
    ...(Object.keys(handMap).length ? fmtDict('HAND_POSITIONS', handMap) : []),
    ''
  ];
  return lines.join('\n');
}

export function __cliExtrudeCell(data, W, H, ox, oy, fw, fh, pad) {
  if (pad <= 0) return;
  const cp = (sx, sy, dx, dy) => {
    if (dx < 0 || dy < 0 || dx >= W || dy >= H || sx < 0 || sy < 0 || sx >= W || sy >= H) return;
    const si = (sy * W + sx) * 4, di = (dy * W + dx) * 4;
    data[di] = data[si]; data[di + 1] = data[si + 1]; data[di + 2] = data[si + 2]; data[di + 3] = data[si + 3];
  };
  for (let p = 1; p <= pad; p++) {
    for (let x = 0; x < fw; x++) { cp(ox + x, oy, ox + x, oy - p); cp(ox + x, oy + fh - 1, ox + x, oy + fh - 1 + p); }
    for (let y = 0; y < fh; y++) { cp(ox, oy + y, ox - p, oy + y); cp(ox + fw - 1, oy + y, ox + fw - 1 + p, oy + y); }
    cp(ox, oy, ox - p, oy - p); cp(ox + fw - 1, oy, ox + fw - 1 + p, oy - p);
    cp(ox, oy + fh - 1, ox - p, oy + fh - 1 + p); cp(ox + fw - 1, oy + fh - 1, ox + fw - 1 + p, oy + fh - 1 + p);
  }
}

export function __cliMkZip(files) {
  const loc = [], dir = [];
  let off = 0;
  for (const f of files) {
    const nb = Buffer.from(f.name, 'utf8');
    const raw = Buffer.from(f.data);
    const cr = crc32(raw);
    const isAlreadyCompressed = /\.(png|jpg|jpeg|webp|gif|zip)$/i.test(f.name);
    const deflated = isAlreadyCompressed ? null : zlib.deflateRawSync(raw, { level: 6 });
    const useDeflate = !!(deflated && deflated.length < raw.length);
    const db = useDeflate ? deflated : raw;
    const method = useDeflate ? 8 : 0;
    const lh = Buffer.alloc(30 + nb.length);
    lh.writeUInt32LE(0x04034b50, 0); lh.writeUInt16LE(20, 4); lh.writeUInt16LE(2048, 6);
    lh.writeUInt16LE(method, 8);
    lh.writeUInt32LE(cr, 14); lh.writeUInt32LE(db.length, 18); lh.writeUInt32LE(raw.length, 22);
    lh.writeUInt16LE(nb.length, 26); nb.copy(lh, 30);
    loc.push(lh, db);
    const ch = Buffer.alloc(46 + nb.length);
    ch.writeUInt32LE(0x02014b50, 0); ch.writeUInt16LE(20, 4); ch.writeUInt16LE(20, 6); ch.writeUInt16LE(2048, 8);
    ch.writeUInt16LE(method, 10);
    ch.writeUInt32LE(cr, 16); ch.writeUInt32LE(db.length, 20); ch.writeUInt32LE(raw.length, 24);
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

export function __cliFindGodotResPath(outDir, fileName, overrideRes) {
  if (overrideRes) {
    const clean = overrideRes.trim().replace(/\/+$/, '');
    if (clean.startsWith('res://')) return clean.endsWith('.png') || clean.endsWith('.tres') ? clean : clean + '/' + fileName;
  }
  let dir = path.resolve(outDir);
  while (true) {
    if (fs.existsSync(path.join(dir, 'project.godot'))) {
      const rel = path.relative(dir, path.resolve(outDir, fileName)).split(path.sep).join('/');
      return 'res://' + rel;
    }
    const parent = path.dirname(dir);
    if (parent === dir) break;
    dir = parent;
  }
  return './' + fileName;
}

export function __cliPascal(s) {
  return String(s || 'Sprite').split(/[^a-zA-Z0-9]+/).filter(Boolean).map(w => w[0].toUpperCase() + w.slice(1)).join('') || 'Sprite';
}

export function __cliFmtDur(d) {
  const v = Number.isFinite(+d) && +d > 0 ? +d : 1;
  return Number.isInteger(v) ? v.toFixed(1) : String(+v.toFixed(3));
}

export function __cliMkGodotTres(pack, sheetFile, opts = {}) {
  const sh = pack.sheet || {}, fw = sh.frameWidth || 64, fh = sh.frameHeight || 64;
  const ppu = (pack.world && pack.world.pixelsPerUnit) || 32;
  const pxSz = +(1 / (ppu * ((sh && sh.scale) || 1))).toFixed(6);
  const anc = pack.anchor || { x: Math.round(fw / 2), y: fh };
  const offX = +(fw / 2 - anc.x).toFixed(2), offY = +(anc.y - fh / 2).toFixed(2);
  const resPath = opts.resPath || (pack.godot && pack.godot.sheetPath) || ('./' + sheetFile);
  const frs = pack.frames || [], clips = pack.clips || {}, animObj = pack.animations || {};
  const animKeys = Object.keys(animObj);
  const clipKeys = Object.keys(clips);
  const names = animKeys.length
    ? [...animKeys, ...clipKeys.filter(c => !animObj[c] && !animKeys.some(a => a === c || a.startsWith(c + '_')))]
    : clipKeys;
  const regionToId = new Map(), uniqueTex = [], frameToTexId = new Map(), frameByIdx = new Map();
  for (const f of frs) {
    frameByIdx.set(f.index, f);
    const key = f.x + ',' + f.y + ',' + f.w + ',' + f.h;
    let id = regionToId.get(key);
    if (!id) {
      id = 'AtlasTexture_' + uniqueTex.length;
      regionToId.set(key, id);
      uniqueTex.push({ id, x: f.x, y: f.y, w: f.w, h: f.h });
    }
    frameToTexId.set(f.index, id);
  }
  const mirrors = Object.entries(animObj).filter(([, v]) => v && v.mirror).map(([k]) => {
    const srcK = k.endsWith('_west') ? k.slice(0, -5) + '_east' : k.endsWith('_w') ? k.slice(0, -2) + '_e' : '';
    return srcK ? k + ' -> ' + srcK : k;
  });
  const baseW = (pack.source && pack.source.width) || Math.round(fw / ((sh && sh.scale) || 1));
  const baseH = (pack.source && pack.source.height) || Math.round(fh / ((sh && sh.scale) || 1));
  const qW = +(baseW / ppu).toFixed(4), qH = +(baseH / ppu).toFixed(4);
  const asp = +(baseW / Math.max(1, baseH)).toFixed(4);
  const lines = [
    '[gd_resource type="SpriteFrames" load_steps=' + (uniqueTex.length + 2) + ' format=3]',
    '; Generated by Sprite Studio 3.0 — ' + pack.name,
    '; AnimatedSprite3D: pixel_size = ' + pxSz + ', offset = Vector2(' + offX + ', ' + offY + '), texture_filter = NEAREST',
    '; PropBillboard: quad_size = Vector2(' + qW + ', ' + qH + '), aspect = ' + asp,
    ...(mirrors.length ? ['; Mirror note (flip_h = true): ' + mirrors.join(', ')] : []),
    '',
    '[ext_resource type="Texture2D" path="' + resPath + '" id="1_sheet"]',
    ''
  ];
  for (const t of uniqueTex) {
    lines.push('[sub_resource type="AtlasTexture" id="' + t.id + '"]');
    lines.push('atlas = ExtResource("1_sheet")');
    lines.push('region = Rect2(' + t.x + ', ' + t.y + ', ' + t.w + ', ' + t.h + ')');
    lines.push('filter_clip = true');
    lines.push('');
  }
  lines.push('[resource]');
  const aLines = [];
  const mkEntry = i => {
    const fr = frameByIdx.get(i);
    const tid = frameToTexId.get(i) || ('AtlasTexture_' + i);
    const dur = __cliFmtDur(fr && fr.duration);
    return '{"duration": ' + dur + ', "texture": SubResource("' + tid + '")}';
  };
  if (!names.length) {
    const fsStr = frs.map(f => mkEntry(f.index)).join(', ');
    aLines.push('{"frames": [' + fsStr + '], "loop": true, "name": &"default", "speed": ' + Number(pack.fps || 8).toFixed(2) + '}');
  } else {
    for (const nm of names) {
      let idxs = [], fps = pack.fps || 8, loop = true;
      if (animObj[nm]) {
        idxs = animObj[nm].frames || []; fps = animObj[nm].fps || fps; loop = animObj[nm].loop !== false;
      } else if (clips[nm]) {
        const c = clips[nm];
        if (Array.isArray(c)) idxs = c;
        else if (c && typeof c === 'object') {
          if (Array.isArray(c.frames)) idxs = c.frames;
          else for (let k = c.from; k <= c.to; k++) idxs.push(k);
          fps = c.fps || fps;
          if (typeof c.loop === 'boolean') loop = c.loop;
        }
      }
      const fsStr = idxs.map(mkEntry).join(', ');
      aLines.push('{"frames": [' + fsStr + '], "loop": ' + (loop ? 'true' : 'false') + ', "name": &"' + nm + '", "speed": ' + Number(fps).toFixed(2) + '}');
    }
  }
  lines.push('animations = [' + aLines.join(', ') + ']');
  return lines.join('\n') + '\n';
}

export function __cliMkGodotTscn(pack, tresPath) {
  const sh = pack.sheet || {}, fw = sh.frameWidth || 64, fh = sh.frameHeight || 64;
  const ppu = (pack.world && pack.world.pixelsPerUnit) || 32;
  const pxSz = +(1 / (ppu * ((sh && sh.scale) || 1))).toFixed(6);
  const anc = pack.anchor || { x: Math.round(fw / 2), y: fh };
  const offX = +(fw / 2 - anc.x).toFixed(2), offY = +(anc.y - fh / 2).toFixed(2);
  const clips = pack.clips || {}, animObj = pack.animations || {};
  const firstAnim = Object.keys(animObj)[0] || Object.keys(clips)[0] || 'default';
  const nodeName = __cliPascal(pack.name);
  return [
    '[gd_scene load_steps=2 format=3]',
    '; Generated by Sprite Studio 3.0 — ' + pack.name,
    '',
    '[ext_resource type="SpriteFrames" path="' + tresPath + '" id="1_frames"]',
    '',
    '[node name="' + nodeName + '" type="Node3D"]',
    '',
    '[node name="AnimatedSprite3D" type="AnimatedSprite3D" parent="."]',
    'offset = Vector2(' + offX + ', ' + offY + ')',
    'pixel_size = ' + pxSz,
    'billboard = 1',
    'texture_filter = 0',
    'sprite_frames = ExtResource("1_frames")',
    'animation = &"' + firstAnim + '"',
    'autoplay = "' + firstAnim + '"',
    ''
  ].join('\n');
}

export function runExportFrames(exportFramesDir, exportJobs, scaleArg) {
  const sc = Math.max(1, Math.min(8, parseInt(scaleArg || '1', 10) || 1));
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

export function runExportPack(exportPackDir, exportJobs, opts, warn) {
  const sc = Math.max(1, Math.min(8, parseInt(opts.scale || '1', 10) || 1));
  const colsOpt = parseInt(opts.cols || '0', 10) || 0;
  const maxColorsOpt = opts.maxColors ? Math.max(2, Math.min(256, parseInt(opts.maxColors, 10) || 32)) : 0;
  const alphaScissorOpt = !!opts.alphaScissor;
  const iconOpt = opts.iconFrame !== undefined && opts.iconFrame !== null && opts.iconFrame !== false;
  const iconIdxRaw = typeof opts.iconFrame === 'number' ? opts.iconFrame : (parseInt(opts.iconFrame, 10) || 1);
  const socketsOpt = !!opts.socketsOpt;
  const { padFlag, sourceDirOpt, resPathOverride, dedupeOpt, tscnOpt, noZip, noSource, noGodot } = opts;
  const emitGodot = !noGodot;
  fs.mkdirSync(exportPackDir, { recursive: true });
  if (sourceDirOpt) fs.mkdirSync(sourceDirOpt, { recursive: true });
  for (const job of exportJobs) {
    const { J, W, H, frames: inputFrames, skinName } = job;
    let rawFrames = inputFrames;
    if (alphaScissorOpt) rawFrames = rawFrames.map(fb => __cliApplyAlphaScissor(fb, 128));
    let quantInfo = '';
    if (maxColorsOpt > 0) {
      let maxBefore = 0, maxAfter = 0;
      rawFrames = rawFrames.map(fb => {
        const q = __cliQuantizeBuffer(fb, maxColorsOpt);
        if (q.before > maxBefore) maxBefore = q.before;
        if (q.after > maxAfter) maxAfter = q.after;
        return q.buffer;
      });
      if (maxBefore > maxColorsOpt) quantInfo = `, quant=${maxBefore}->${maxAfter}c`;
    }
    const D = J.designSpec || {};
    const baseName = __cliSlug(J.name || path.basename(job.file, '.json')) || 'asset';
    const skinSlug = skinName && skinName !== 'default' ? __cliSlug(skinName) : '';
    const name = skinSlug ? `${baseName}_${skinSlug}` : baseName;
    const kind = D.kind || 'unknown';
    const ppu = Number(D.ppu || J.ppu) || 32;
    const pad = padFlag !== null ? Math.max(0, Math.min(8, parseInt(padFlag, 10) || 0)) : Math.max(0, Math.min(8, Math.floor(Number(D.sheetPadding ?? J.sheetPadding) || 0)));
    const { unique: uniqFrames, map: frameToCell } = __cliDedupeFrames(rawFrames);
    const dupCount = rawFrames.length - uniqFrames.length;
    const packCells = dedupeOpt ? uniqFrames : rawFrames;
    const cellIdxFor = i => dedupeOpt ? frameToCell[i] : i;
    const fw = W * sc, fh = H * sc;
    const cw = fw + pad * 2, ch = fh + pad * 2;
    const cols = colsOpt > 0 ? Math.min(colsOpt, packCells.length) : __cliAutoCols(packCells.length, cw, ch, 2048);
    const rows = Math.ceil(packCells.length / cols);
    const sW = cols * cw, sH = rows * ch;
    if (sW > 2048 || sH > 2048) {
      warn(`${name}: kích thước sheet ${sW}×${sH} vượt 2048px — có thể nặng/lỗi texture trên Android GLES3. Giảm --scale hoặc tách clip.`);
    }
    if (rawFrames.length > 1 && pad === 0) {
      warn(`${name}: sheet nhiều frame đang để pad=0 — thêm --pad 1 để chống lem viền khi camera 3D di chuyển trong Godot.`);
    }
    if (dupCount > 0 && !dedupeOpt && !opts.quiet) {
      const pct = Math.round((dupCount / rawFrames.length) * 100);
      console.log(`TIP   ${name}: phát hiện ${dupCount}/${rawFrames.length} frame trùng pixel — thêm --dedupe để tiết kiệm ~${pct}% VRAM atlas.`);
    }
    const sheetBuf = new Uint8Array(sW * sH * 4);
    packCells.forEach((fb, ci) => {
      const scaled = __cliScaleNearest(fb, W, H, sc);
      const ox = (ci % cols) * cw + pad;
      const oy = Math.floor(ci / cols) * ch + pad;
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
    const clips = {}, clipFps = {}, clipLoop = {}, animations = {}, groups = new Map(), clipIdxs = new Map();
    const longDir = { S: 'south', E: 'east', N: 'north', W: 'west' };
    for (let i = 0; i < J.frames.length; i++) {
      const fr = J.frames[i], c = fr.clip || '';
      if (c) {
        if (!clipIdxs.has(c)) clipIdxs.set(c, []);
        clipIdxs.get(c).push(i);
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
    for (const [c, idxs] of clipIdxs) {
      const firstF = J.frames[idxs[0]];
      const fp = __cliClipFps(J, c, defFps, firstF);
      const lp = __cliClipLoop(J, c, firstF);
      const contiguous = idxs.every((v, k) => k === 0 || v === idxs[k - 1] + 1);
      if (!contiguous) {
        warn(`${name}: clip "${c}" có frame không liền nhau ([${idxs.join(',')}]) — đã lưu dạng mảng frames[] an toàn.`);
      }
      clips[c] = contiguous
        ? { from: idxs[0], to: idxs[idxs.length - 1], frames: idxs, fps: fp, loop: lp }
        : { frames: idxs, fps: fp, loop: lp };
      clipFps[c] = fp;
      if (!lp) clipLoop[c] = false;
    }
    for (const [k, idxs] of groups) {
      const firstF = J.frames[idxs[0]];
      animations[k] = { frames: idxs, fps: __cliClipFps(J, firstF.clip || k, defFps, firstF), loop: __cliClipLoop(J, firstF.clip || k, firstF) };
    }
    for (const [k, idxs] of groups) {
      const isLongW = k.endsWith('_west'), isShortW = k.endsWith('_w');
      if (!isLongW && !isShortW) continue;
      const base = k.slice(0, isLongW ? -5 : -2);
      const east = groups.get(base + (isLongW ? '_east' : '_e'));
      if (east?.length && idxs.length === east.length) {
        const firstF = J.frames[idxs[0]];
        animations[k] = { frames: [...east], fps: __cliClipFps(J, firstF.clip || k, defFps, firstF), loop: __cliClipLoop(J, firstF.clip || k, firstF), mirror: true };
      }
    }
    const anc = J.anchor || { x: Math.round(W / 2), y: H };
    const ancS = { x: anc.x * sc, y: anc.y * sc };
    const hb = D.hitbox;
    const fp = Array.isArray(D.footprint) ? D.footprint : Array.isArray(hb) ? [hb[2], hb[2]] : /^tile/.test(kind) ? [W, H] : null;
    const sheetResPath = __cliFindGodotResPath(exportPackDir, sheetFile, resPathOverride);
    const tresResPath = __cliFindGodotResPath(exportPackDir, name + '.tres', resPathOverride && resPathOverride.endsWith('.tres') ? resPathOverride : null);
    const iconFile = iconOpt ? name + '_icon.png' : null;
    const socketsFile = socketsOpt ? name + '_sockets.gd' : null;
    const pack = {
      format: 'sprite-asset-pack',
      version: 1,
      name,
      ...(skinName ? { skin: skinName } : {}),
      kind,
      style: J.style || null,
      sheet: {
        image: sheetFile,
        scale: sc,
        frameWidth: fw,
        frameHeight: fh,
        padding: pad,
        extrude: pad,
        columns: cols,
        rows,
        cells: packCells.length,
        deduped: dedupeOpt ? dupCount : 0,
        ...(maxColorsOpt > 0 ? { maxColors: maxColorsOpt } : {}),
        ...(alphaScissorOpt ? { alphaScissor: 0.5 } : {}),
        filter: 'nearest'
      },
      world: { pixelsPerUnit: ppu, frameSizeUnits: [W / ppu, H / ppu], pivot: { x: ancS.x / fw, y: ancS.y / fh } },
      ...(emitGodot ? {
        godot: {
          pixelSize: +(1 / (ppu * sc)).toFixed(6),
          offset: [+(fw / 2 - ancS.x).toFixed(2), +(ancS.y - fh / 2).toFixed(2)],
          quadSize: [+(W / ppu).toFixed(4), +(H / ppu).toFixed(4)],
          aspectRatio: +(W / Math.max(1, H)).toFixed(4),
          sheetPath: sheetResPath,
          tres: name + '.tres',
          ...(tscnOpt ? { tscn: name + '.tscn' } : {}),
          ...(iconFile ? { icon: iconFile } : {}),
          ...(socketsFile ? { socketsScript: socketsFile } : {})
        }
      } : (iconFile ? { icon: iconFile } : {})),
      anchor: ancS,
      fps: defFps,
      ...(Object.keys(clipFps).length ? { clipFps } : {}),
      ...(Object.keys(clipLoop).length ? { clipLoop } : {}),
      tileable: !!(J.tileable || /^tile/.test(kind)),
      bakedShadow: !!J.groundShadow,
      footprintUnits: fp ? { width: fp[0] / ppu, depth: fp[1] / ppu } : null,
      facing: D.facing || (Object.keys(animations).length ? '4-dir' : 'single'),
      frames: rawFrames.map((_, p) => {
        const ci = cellIdxFor(p);
        const dur = __cliFrameDur(J.frames[p]);
        return {
          index: p,
          ...(dedupeOpt ? { cellIndex: ci } : {}),
          x: (ci % cols) * cw + pad,
          y: Math.floor(ci / cols) * ch + pad,
          w: fw,
          h: fh,
          clip: J.frames[p]?.clip || '',
          ...(dur !== 1 ? { duration: dur } : {})
        };
      }),
      clips,
      ...(Object.keys(animations).length ? { animations } : {}),
      designSpec: { hitbox: D.hitbox || null, hurtbox: D.hurtbox || null, sockets: D.sockets || null, landmarks: D.landmarks || null, slice: D.slice || null },
      source: { width: W, height: H, trimOffset: { x: 0, y: 0 }, note: 'Tọa độ designSpec tính theo pixel gốc (chưa nhân scale), gốc trên-trái canvas gốc' }
    };
    const assetJson = JSON.stringify(pack, null, 2);
    const tresText = emitGodot ? __cliMkGodotTres(pack, sheetFile, { resPath: sheetResPath }) : null;
    const tscnText = emitGodot && tscnOpt ? __cliMkGodotTscn(pack, tresResPath) : null;
    const iconIdx = Math.max(0, Math.min(rawFrames.length - 1, iconIdxRaw - 1));
    const iconPng = iconOpt ? encodePNG(__cliScaleNearest(rawFrames[iconIdx], W, H, sc), fw, fh) : null;
    const socketsGd = emitGodot && socketsOpt ? __cliMkGodotSocketsGd(pack) : null;
    const sourceJson = JSON.stringify(J, null, 2);
    const runtimeFiles = [
      { name: sheetFile, data: sheetPng },
      { name: name + '.asset.json', data: Buffer.from(assetJson, 'utf8') },
      ...(tresText ? [{ name: name + '.tres', data: Buffer.from(tresText, 'utf8') }] : []),
      ...(tscnText ? [{ name: name + '.tscn', data: Buffer.from(tscnText, 'utf8') }] : []),
      ...(iconPng ? [{ name: iconFile, data: iconPng }] : []),
      ...(socketsGd ? [{ name: socketsFile, data: Buffer.from(socketsGd, 'utf8') }] : [])
    ];
    for (const f of runtimeFiles) fs.writeFileSync(path.join(exportPackDir, f.name), f.data);
    if (!noSource && !skinSlug) {
      const srcDir = sourceDirOpt || exportPackDir;
      fs.writeFileSync(path.join(srcDir, name + '.source.json'), sourceJson, 'utf8');
    }
    let zipInfo = '';
    if (!noZip) {
      const zipDir = sourceDirOpt || exportPackDir;
      const filesZip = [...runtimeFiles, { name: baseName + '.source.json', data: Buffer.from(sourceJson, 'utf8') }];
      const zipBuf = __cliMkZip(filesZip);
      const zipPath = path.join(zipDir, name + '_assetpack.zip');
      fs.writeFileSync(zipPath, zipBuf);
      zipInfo = ` + ZIP ${(zipBuf.length / 1024).toFixed(1)}KB`;
    }
    const dedupeInfo = dedupeOpt ? `, dedupe=${dupCount}` : '';
    const extraInfo = [emitGodot && tscnOpt ? '.tscn' : '', iconOpt ? '_icon.png' : '', emitGodot && socketsOpt ? '_sockets.gd' : '', !emitGodot ? 'generic' : ''].filter(Boolean).join(' + ');
    const qiP = __cliQuadInfo(W, H, ppu, sc);
    console.log(`PACK  Đã xuất ${name} (${sW}×${sH}, ${cols}×${rows}, ${packCells.length}/${rawFrames.length} cell, pad=${pad}px, scale=${sc}×${dedupeInfo}${quantInfo}, quad=${qiP.quadSize[0]}×${qiP.quadSize[1]}m, pxSz=${qiP.pixelSize}${emitGodot ? `, res="${sheetResPath}"` : ''})${extraInfo ? ' + ' + extraInfo : ''}${zipInfo}`);
  }
}
