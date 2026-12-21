// lib/rig-render.mjs — Pure-JS hierarchical bone renderer for SpriteStudio rig.json + atlas.png.
// Evaluates parent→child transforms (rotate around joint pivot + translate) with nearest-neighbor sampling.
import fs from 'node:fs';
import path from 'node:path';
import { decodePNG } from './png.mjs';
import { readJson } from './schema.mjs';

const DEG = Math.PI / 180;
const MAX_CACHE_ENTRIES = 160;

function matMul(a, b) {
  return [
    a[0] * b[0] + a[2] * b[1],
    a[1] * b[0] + a[3] * b[1],
    a[0] * b[2] + a[2] * b[3],
    a[1] * b[2] + a[3] * b[3],
    a[0] * b[4] + a[2] * b[5] + a[4],
    a[1] * b[4] + a[3] * b[5] + a[5],
  ];
}

function matTranslate(x, y) { return [1, 0, 0, 1, x, y]; }
function matRotate(deg) {
  const r = deg * DEG, c = Math.cos(r), s = Math.sin(r);
  return [c, s, -s, c, 0, 0];
}
function matInvert(m) {
  const det = m[0] * m[3] - m[1] * m[2];
  if (Math.abs(det) < 1e-8) return [1, 0, 0, 1, 0, 0];
  const id = 1 / det;
  return [
    m[3] * id,
    -m[1] * id,
    -m[2] * id,
    m[0] * id,
    (m[2] * m[5] - m[3] * m[4]) * id,
    (m[1] * m[4] - m[0] * m[5]) * id,
  ];
}
function applyMat(m, x, y) {
  return [m[0] * x + m[2] * y + m[4], m[1] * x + m[3] * y + m[5]];
}

export function loadRigAsset(rigJsonPath, defObj = {}) {
  const spec = readJson(rigJsonPath);
  const dir = path.dirname(rigJsonPath);
  const atlasPath = path.resolve(dir, spec.atlas || 'atlas.png');
  if (!fs.existsSync(atlasPath)) {
    throw new Error(`Không tìm thấy atlas "${spec.atlas || 'atlas.png'}" cho rig ${rigJsonPath}`);
  }
  const atlas = decodePNG(fs.readFileSync(atlasPath));
  const width = Number(spec.canvas?.width ?? 64);
  const height = Number(spec.canvas?.height ?? 64);
  const anchor = Array.isArray(spec.canvas?.anchor)
    ? { x: spec.canvas.anchor[0], y: spec.canvas.anchor[1] }
    : { x: Math.floor(width / 2), y: height - 1 };

  const clipNames = Object.keys(spec.clips || {});
  const defaultClip = defObj.clip || clipNames[0] || 'idle';
  const defaultFps = Number(defObj.fps ?? spec.clips?.[defaultClip]?.fps) || 12;

  return {
    kind: 'rig',
    src: rigJsonPath,
    atlas,
    spec,
    width,
    height,
    anchor,
    fps: defaultFps,
    defaultAngle: defObj.angle || spec.angles?.[0] || 'S',
    defaultClip,
    frames: [{ width, height, data: new Uint8Array(width * height * 4), clip: defaultClip }],
    clips: new Map(clipNames.map(n => [n, [0]])),
    cache: new Map(),
  };
}

/**
 * Renders one rig pose frame to a crisp RGBA buffer (canvas.width x canvas.height).
 */
export function renderRigFrame(asset, timeSec, opts = {}) {
  const { spec, atlas, width: W, height: H } = asset;
  const reqAngle = String(opts.angle || asset.defaultAngle || 'S').toUpperCase();
  const mapInfo = spec.angleMap?.[reqAngle] || { source: reqAngle, flipX: false };
  const srcAngle = mapInfo.source || reqAngle;
  const flipX = !!mapInfo.flipX;

  const clipName = opts.clip || asset.defaultClip || 'idle';
  const clip = spec.clips?.[clipName]
    || spec.clips?.[`${clipName}@${srcAngle}`]
    || spec.clips?.[Object.keys(spec.clips || {})[0]];
  const fps = Number(opts.fps ?? clip?.fps ?? asset.fps) || 12;
  const frameCount = clip?.frames?.length || 1;
  let fi = 0;
  if (typeof opts.frame === 'number') {
    fi = Math.max(0, Math.min(frameCount - 1, Math.floor(opts.frame)));
  } else if (frameCount > 1) {
    const rawIdx = Math.floor(Math.max(0, timeSec) * fps);
    const shouldLoop = opts.loop !== undefined ? opts.loop : (clip?.loop !== false);
    fi = shouldLoop ? (rawIdx % frameCount) : Math.min(frameCount - 1, rawIdx);
  }

  const cacheKey = `${clipName}:${reqAngle}:${fi}`;
  const hit = asset.cache.get(cacheKey);
  if (hit) {
    // Refresh LRU recency
    asset.cache.delete(cacheKey);
    asset.cache.set(cacheKey, hit);
    return { width: W, height: H, data: hit };
  }

  const poseMap = clip?.frames?.[fi] || {};
  const order = Array.isArray(spec.order) && spec.order.length ? spec.order : Object.keys(spec.parts || {});
  const worldMats = {};

  // Evaluate hierarchical bone matrices (parent before child)
  for (const pid of order) {
    const part = spec.parts?.[pid];
    if (!part) continue;
    const reg = part.regions?.[srcAngle] || part.regions?.[spec.angles?.[0]] || Object.values(part.regions || {})[0];
    if (!reg) continue;
    const joint = reg.joint || part.joint || [Math.floor(W / 2), Math.floor(H / 2)];
    const pose = poseMap[pid];
    let rot = 0, tx = 0, ty = 0;
    if (typeof pose === 'number') rot = pose;
    else if (pose && typeof pose === 'object') {
      rot = Number(pose.rotate ?? pose.rot ?? 0);
      if (Array.isArray(pose.translate)) { tx = Number(pose.translate[0]) || 0; ty = Number(pose.translate[1]) || 0; }
      else { tx = Number(pose.dx) || 0; ty = Number(pose.dy) || 0; }
    }
    const local = matMul(matMul(matTranslate(joint[0] + tx, joint[1] + ty), matRotate(rot)), matTranslate(-joint[0], -joint[1]));
    const parentMat = part.parent && worldMats[part.parent] ? worldMats[part.parent] : [1, 0, 0, 1, 0, 0];
    worldMats[pid] = matMul(parentMat, local);
  }

  // Sort parts by z / zByAngle
  const drawList = order
    .map(pid => {
      const part = spec.parts?.[pid];
      if (!part) return null;
      const z = part.zByAngle?.[srcAngle] ?? part.zByAngle?.[reqAngle] ?? part.z ?? 0;
      const reg = part.regions?.[srcAngle] || part.regions?.[spec.angles?.[0]] || Object.values(part.regions || {})[0];
      if (!reg || !worldMats[pid]) return null;
      return { pid, part, reg, z };
    })
    .filter(Boolean)
    .sort((a, b) => a.z - b.z);

  const out = new Uint8Array(W * H * 4);
  for (const { pid, reg } of drawList) {
    const [rx, ry, rw, rh] = reg.rect || [0, 0, 0, 0];
    const [ox, oy] = reg.offset || [0, 0];
    const [trimX, trimY] = reg.trimOffset || [0, 0];
    const m = worldMats[pid];
    const inv = matInvert(m);

    // Compute transformed bbox without allocating temporary arrays
    const bx = ox + trimX, by = oy + trimY;
    const c0 = applyMat(m, bx, by);
    const c1 = applyMat(m, bx + rw, by);
    const c2 = applyMat(m, bx, by + rh);
    const c3 = applyMat(m, bx + rw, by + rh);
    const x0 = Math.max(0, Math.floor(Math.min(c0[0], c1[0], c2[0], c3[0]) - 1));
    const x1 = Math.min(W - 1, Math.ceil(Math.max(c0[0], c1[0], c2[0], c3[0]) + 1));
    const y0 = Math.max(0, Math.floor(Math.min(c0[1], c1[1], c2[1], c3[1]) - 1));
    const y1 = Math.min(H - 1, Math.ceil(Math.max(c0[1], c1[1], c2[1], c3[1]) + 1));

    for (let y = y0; y <= y1; y++) {
      for (let x = x0; x <= x1; x++) {
        const lx = inv[0] * (x + 0.5) + inv[2] * (y + 0.5) + inv[4];
        const ly = inv[1] * (x + 0.5) + inv[3] * (y + 0.5) + inv[5];
        const sx = Math.floor(lx - bx);
        const sy = Math.floor(ly - by);
        if (sx < 0 || sy < 0 || sx >= rw || sy >= rh) continue;
        const ai = ((ry + sy) * atlas.width + (rx + sx)) * 4;
        const sa = atlas.data[ai + 3];
        if (!sa) continue;
        const dx = flipX ? (W - 1 - x) : x;
        const di = (y * W + dx) * 4;
        if (sa >= 250) {
          out[di] = atlas.data[ai]; out[di + 1] = atlas.data[ai + 1]; out[di + 2] = atlas.data[ai + 2]; out[di + 3] = 255;
        } else {
          const a = sa / 255, invA = 1 - a;
          out[di] = Math.round(atlas.data[ai] * a + out[di] * invA);
          out[di + 1] = Math.round(atlas.data[ai + 1] * a + out[di + 1] * invA);
          out[di + 2] = Math.round(atlas.data[ai + 2] * a + out[di + 2] * invA);
          out[di + 3] = Math.min(255, Math.round(sa + out[di + 3] * invA));
        }
      }
    }
  }

  // LRU eviction for low-RAM mobile environments
  if (asset.cache.size >= MAX_CACHE_ENTRIES) {
    const oldestKey = asset.cache.keys().next().value;
    if (oldestKey !== undefined) asset.cache.delete(oldestKey);
  }
  asset.cache.set(cacheKey, out);
  return { width: W, height: H, data: out };
}
