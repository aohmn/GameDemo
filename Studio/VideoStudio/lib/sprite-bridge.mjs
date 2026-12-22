// lib/sprite-bridge.mjs — Reads SpriteStudio assets directly (zero deps):
// - ASCII grid JSON (*.ascii.json or JSON with grid / frames[].grid)
// - Godot/SpriteStudio exported *.asset.json + sheet PNG
// - Spritesheet PNG (with frameW/frameH)
// - Static PNG image
import fs from 'node:fs';
import path from 'node:path';
import { decodePNG } from './png.mjs';
import { hexToRgb, readJson, resolveAssetPath } from './schema.mjs';
import { loadRigAsset, renderRigFrame } from './rig-render.mjs';

function applyAutoOutline(px, w, h, colorHex) {
  const col = hexToRgb(colorHex);
  const out = new Uint8Array(px);
  for (let y = 0; y < h; y++) {
    for (let x = 0; x < w; x++) {
      const o = (y * w + x) * 4;
      if (px[o + 3] > 0) continue;
      let touch = false;
      const nb = [[x - 1, y], [x + 1, y], [x, y - 1], [x, y + 1]];
      for (const [nx, ny] of nb) {
        if (nx >= 0 && ny >= 0 && nx < w && ny < h && px[(ny * w + nx) * 4 + 3] > 0) {
          touch = true;
          break;
        }
      }
      if (touch) {
        out[o] = col[0]; out[o + 1] = col[1]; out[o + 2] = col[2]; out[o + 3] = col[3];
      }
    }
  }
  return out;
}

function rasterizeAsciiFrame(frame, palette, pad = 0, autoOutline = null) {
  const layers = Array.isArray(frame.layers) && frame.layers.length ? frame.layers : [{ grid: frame.grid }];
  const grids = layers.map(l => l?.grid).filter(Array.isArray);
  if (!grids.length) return { width: 1, height: 1, data: new Uint8Array(4), rows: [] };
  const gh = Math.max(...grids.map(g => g.length));
  const gw = Math.max(...grids.flatMap(g => g.map(r => String(r).length)));
  const w = gw + pad * 2;
  const h = gh + pad * 2;
  const data = new Uint8Array(w * h * 4);
  const rows = [];

  for (let y = 0; y < gh; y++) {
    let rowStr = '';
    for (let x = 0; x < gw; x++) {
      let ch = '.';
      for (let li = 0; li < grids.length; li++) {
        const c = String(grids[li][y] ?? '')[x] ?? '.';
        if (c !== '.' && c !== ' ') ch = c;
      }
      rowStr += ch;
      if (ch === '.' || ch === ' ') continue;
      const hex = palette[ch];
      if (!hex) continue;
      const col = hexToRgb(hex);
      const o = ((y + pad) * w + (x + pad)) * 4;
      data[o] = col[0]; data[o + 1] = col[1]; data[o + 2] = col[2]; data[o + 3] = col[3];
    }
    rows.push(rowStr);
  }

  const finalData = autoOutline ? applyAutoOutline(data, w, h, autoOutline) : data;
  return {
    width: w,
    height: h,
    data: finalData,
    rows,
    clip: frame.clip || frame.anim || 'idle',
    direction: frame.direction || '',
    duration: Number(frame.duration ?? frame.dur) || 1,
  };
}

function cropRegion(img, sx, sy, sw, sh) {
  const out = new Uint8Array(sw * sh * 4);
  for (let y = 0; y < sh; y++) {
    const ty = sy + y;
    if (ty < 0 || ty >= img.height) continue;
    for (let x = 0; x < sw; x++) {
      const tx = sx + x;
      if (tx < 0 || tx >= img.width) continue;
      const si = (ty * img.width + tx) * 4;
      const di = (y * sw + x) * 4;
      out[di] = img.data[si];
      out[di + 1] = img.data[si + 1];
      out[di + 2] = img.data[si + 2];
      out[di + 3] = img.data[si + 3];
    }
  }
  return out;
}

export function loadSpriteAsset(def, baseDir, toolRoot) {
  const defObj = typeof def === 'string' ? { src: def } : def;
  const fullPath = resolveAssetPath(defObj.src, baseDir, toolRoot);
  if (!fullPath || !fs.existsSync(fullPath)) {
    throw new Error(`Không tìm thấy asset: ${defObj.src}`);
  }
  const ext = path.extname(fullPath).toLowerCase();

  // Case 1: SpriteStudio JSON (rig.json, ASCII, or .asset.json metadata)
  if (ext === '.json') {
    const spec = readJson(fullPath);
    if (spec.format === 'sprite-studio-rig' || (spec.atlas && spec.parts && spec.order)) {
      return loadRigAsset(fullPath, defObj);
    }
    const isAscii = Array.isArray(spec.grid)
      || (Array.isArray(spec.layers) && spec.layers.some(l => Array.isArray(l?.grid)))
      || (Array.isArray(spec.frames) && spec.frames.some(f => Array.isArray(f?.grid) || (Array.isArray(f?.layers) && f.layers.some(l => Array.isArray(l?.grid)))));

    if (isAscii) {
      const palette = spec.palette || {};
      const pad = Number(defObj.pad ?? Math.min(2, Number(spec.pad ?? 1)));
      const rawFrames = Array.isArray(spec.frames) && spec.frames.length ? spec.frames : [spec];
      const frames = rawFrames.map(f => rasterizeAsciiFrame(f, palette, pad, spec.autoOutline || null));
      const clips = new Map();
      frames.forEach((f, idx) => {
        const key = f.direction ? `${f.clip}_${f.direction.toLowerCase()}` : f.clip;
        if (!clips.has(key)) clips.set(key, []);
        clips.get(key).push(idx);
        if (!clips.has(f.clip)) clips.set(f.clip, []);
        if (key !== f.clip) clips.get(f.clip).push(idx);
      });
      return {
        kind: 'ascii',
        src: fullPath,
        fps: Number(defObj.fps ?? spec.fps) || 6,
        width: frames[0].width,
        height: frames[0].height,
        anchor: spec.anchor || { x: Math.floor(frames[0].width / 2), y: frames[0].height - pad - 1 },
        palette,
        frames,
        clips,
        raw: spec,
      };
    }

    // Exported SpriteStudio *.asset.json pointing to a sheet PNG
    const sh = typeof spec.sheet === 'object' && spec.sheet ? spec.sheet : {};
    const sheetName = sh.image || (typeof spec.sheet === 'string' && spec.sheet) || spec.texture || spec.image || `${path.basename(fullPath).replace(/\.asset\.json$/i, '')}_sheet.png`;
    const sheetPath = path.resolve(path.dirname(fullPath), sheetName);
    if (!fs.existsSync(sheetPath)) {
      throw new Error(`Không tìm thấy spritesheet "${sheetName}" cho ${defObj.src}`);
    }
    const img = decodePNG(fs.readFileSync(sheetPath));
    const fw = Number(sh.frameWidth ?? spec.frameSize?.[0] ?? spec.frameWidth ?? spec.width ?? img.width);
    const fh = Number(sh.frameHeight ?? spec.frameSize?.[1] ?? spec.frameHeight ?? spec.height ?? img.height);
    const cols = Math.max(1, Math.floor(img.width / fw));
    const rows = Math.max(1, Math.floor(img.height / fh));
    const frames = [];
    const frameMeta = Array.isArray(spec.frames) ? spec.frames : [];
    const count = frameMeta.length || cols * rows;
    for (let i = 0; i < count; i++) {
      const m = frameMeta[i];
      const rx = Number(m?.x ?? ((i % cols) * fw));
      const ry = Number(m?.y ?? (Math.floor(i / cols) * fh));
      const rw = Number(m?.w ?? fw);
      const rh = Number(m?.h ?? fh);
      frames.push({
        width: rw,
        height: rh,
        data: cropRegion(img, rx, ry, rw, rh),
        clip: m?.clip || m?.anim || 'idle',
        direction: m?.direction || '',
        duration: Number(m?.duration ?? 1),
      });
    }
    const clips = new Map();
    frames.forEach((f, idx) => {
      const cName = f.clip || 'idle';
      if (!clips.has(cName)) clips.set(cName, []);
      clips.get(cName).push(idx);
    });
    if (clips.size === 0) clips.set('idle', frames.map((_, i) => i));
    return {
      kind: 'sheet',
      src: fullPath,
      fps: Number(defObj.fps ?? spec.fps) || 8,
      width: fw,
      height: fh,
      anchor: spec.anchor || { x: Math.floor(fw / 2), y: fh - 1 },
      frames,
      clips,
      raw: spec,
    };
  }

  // Case 2: PNG image or PNG spritesheet
  if (ext === '.png') {
    const img = decodePNG(fs.readFileSync(fullPath));
    const fw = Number(defObj.frameW ?? defObj.frameWidth ?? img.width);
    const fh = Number(defObj.frameH ?? defObj.frameHeight ?? img.height);
    if (fw < img.width || fh < img.height) {
      const cols = Math.max(1, Math.floor(img.width / fw));
      const rows = Math.max(1, Math.floor(img.height / fh));
      const count = Number(defObj.frameCount ?? cols * rows);
      const frames = [];
      for (let i = 0; i < count; i++) {
        const cx = (i % cols) * fw;
        const cy = Math.floor(i / cols) * fh;
        frames.push({ width: fw, height: fh, data: cropRegion(img, cx, cy, fw, fh), clip: 'idle', duration: 1 });
      }
      return {
        kind: 'sheet',
        src: fullPath,
        fps: Number(defObj.fps) || 8,
        width: fw,
        height: fh,
        anchor: defObj.anchor || { x: Math.floor(fw / 2), y: fh - 1 },
        frames,
        clips: new Map([['idle', frames.map((_, i) => i)]]),
      };
    }
    return {
      kind: 'image',
      src: fullPath,
      fps: 1,
      width: img.width,
      height: img.height,
      anchor: defObj.anchor || { x: Math.floor(img.width / 2), y: Math.floor(img.height / 2) },
      frames: [{ width: img.width, height: img.height, data: img.data, clip: 'idle', duration: 1 }],
      clips: new Map([['idle', [0]]]),
    };
  }

  throw new Error(`Chưa hỗ trợ định dạng asset: ${ext} (${defObj.src})`);
}

export function loadAllAssets(spec, toolRoot) {
  const map = new Map();
  const errors = [];
  for (const [id, def] of Object.entries(spec.assets || {})) {
    const defObj = typeof def === 'string' ? { src: def } : def;
    if (defObj.type === 'audio' || /\.(mp3|wav|ogg|m4a)$/i.test(defObj.src || '')) {
      const fullPath = resolveAssetPath(defObj.src, spec.baseDir, toolRoot);
      if (!fullPath || !fs.existsSync(fullPath)) {
        errors.push({ code: 'MISSING_ASSET', target: id, msg: `Missing audio file: ${defObj.src}` });
      } else {
        map.set(id, { ...defObj, kind: 'audio', src: fullPath });
      }
      continue;
    }
    if (defObj.type === 'terminal') {
      map.set(id, { kind: 'terminal', ...defObj });
      continue;
    }
    try {
      map.set(id, loadSpriteAsset(defObj, spec.baseDir, toolRoot));
    } catch (e) {
      errors.push({ code: 'MISSING_ASSET', target: id, msg: e.message });
    }
  }
  return { assets: map, errors };
}

export function pickSpriteFrame(asset, timeSec, opts = {}) {
  if (!asset) return null;
  if (asset.kind === 'rig') {
    return renderRigFrame(asset, timeSec, opts);
  }
  if (!asset.frames?.length) return null;
  const clipName = opts.clip || null;
  const indices = (clipName && asset.clips?.get(clipName)) || asset.frames.map((_, i) => i);
  if (!indices.length) return asset.frames[0];
  if (typeof opts.frame === 'number') {
    const idx = indices[Math.max(0, Math.min(indices.length - 1, Math.floor(opts.frame)))];
    return asset.frames[idx];
  }
  const fps = Number(opts.fps ?? asset.fps) || 6;
  const rawIdx = Math.floor(Math.max(0, timeSec) * fps);
  const idx = opts.loop === false
    ? indices[Math.min(indices.length - 1, rawIdx)]
    : indices[rawIdx % indices.length];
  return asset.frames[idx];
}
