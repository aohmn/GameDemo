// lib/rig.mjs — Lõi dựng xương cho rig-build.mjs: FK (cha→con), pose, clip, kiểm khớp, ghép khung hình.
// Quy ước pose GIỐNG HỆT engine `skeleton`/`pose` của Sprite Studio (rotate độ chiều kim đồng hồ, translate, scale, flipX, z, visible, opacity).
// 0 dependency. Xoay ảnh dùng __xfMat của lib/renderer.js (nearest-neighbor, giữ pixel sắc).

export const ANGLES8 = ['S', 'SE', 'E', 'NE', 'N', 'NW', 'W', 'SW'];

export const mm = (A, B) => [
  A[0] * B[0] + A[1] * B[2], A[0] * B[1] + A[1] * B[3],
  A[2] * B[0] + A[3] * B[2], A[2] * B[1] + A[3] * B[3],
  A[0] * B[4] + A[1] * B[5] + A[4], A[2] * B[4] + A[3] * B[5] + A[5]
];
export const ap = (m, pt) => [m[0] * pt[0] + m[1] * pt[1] + m[4], m[2] * pt[0] + m[3] * pt[1] + m[5]];
export const normPose = p => (typeof p === 'number' ? { rotate: p } : (p && typeof p === 'object' ? p : {}));
// Mảnh ở 1 góc nguồn: blueprint cho phép đè riêng offset/pivot theo góc qua part.byAngle = {E:{offset:[..],pivot:[..]}}
// (vai/hông ở góc nghiêng không nằm cùng chỗ với góc chính diện).
export const partAt = (part, angle) => {
  const o = part.byAngle && part.byAngle[angle];
  return o ? { ...part, offset: o.offset || part.offset, pivot: o.pivot || part.pivot } : part;
};
export const pivotCanvas = part => [(part.offset?.[0] ?? 0) + (part.pivot?.[0] ?? 0), (part.offset?.[1] ?? 0) + (part.pivot?.[1] ?? 0)];

// ---------- Kiểm blueprint ----------
export function validateBlueprint(bp) {
  const errors = [], warnings = [];
  const parts = Array.isArray(bp.parts) ? bp.parts : [];
  if (!parts.length) errors.push('blueprint.parts rỗng');
  const ids = new Set();
  for (const p of parts) {
    if (!p.id) { errors.push('có mảnh thiếu "id"'); continue; }
    if (ids.has(p.id)) errors.push(`trùng id mảnh: ${p.id}`);
    ids.add(p.id);
    if (!Array.isArray(p.size) || p.size.length < 2) warnings.push(`${p.id}: thiếu size [w,h]`);
    if (!Array.isArray(p.pivot)) warnings.push(`${p.id}: thiếu pivot [x,y] (mặc định giữa-trên)`);
    if (!Array.isArray(p.offset)) warnings.push(`${p.id}: thiếu offset [x,y] (mặc định 0,0)`);
    if (Array.isArray(p.size) && Array.isArray(p.pivot) &&
        (p.pivot[0] < -1 || p.pivot[1] < -1 || p.pivot[0] > p.size[0] || p.pivot[1] > p.size[1])) {
      warnings.push(`${p.id}: pivot (${p.pivot}) nằm ngoài khung mảnh ${p.size}`);
    }
  }
  for (const p of parts) {
    if (p.parent && !ids.has(p.parent)) errors.push(`${p.id}: parent "${p.parent}" không tồn tại`);
  }
  // vòng lặp cha-con
  const byId = new Map(parts.map(p => [p.id, p]));
  for (const p of parts) {
    const seen = new Set();
    let cur = p;
    while (cur && cur.parent) {
      if (seen.has(cur.id)) { errors.push(`vòng cha-con quanh "${cur.id}"`); break; }
      seen.add(cur.id);
      cur = byId.get(cur.parent);
    }
  }
  const angles = bp.angles || ['S'];
  for (const [mir, src] of Object.entries(bp.mirrorAngles || {})) {
    if (!angles.includes(src)) warnings.push(`mirrorAngles.${mir} trỏ tới góc "${src}" không có trong angles`);
  }
  return { errors, warnings };
}

// Thứ tự xương: cha trước con (ổn định theo thứ tự khai báo)
export function boneOrder(parts) {
  const byId = new Map(parts.map(p => [p.id, p]));
  const out = [], done = new Set();
  const visit = (p, depth = 0) => {
    if (done.has(p.id) || depth > 64) return;
    if (p.parent && byId.has(p.parent)) visit(byId.get(p.parent), depth + 1);
    done.add(p.id);
    out.push(p.id);
  };
  parts.forEach(p => visit(p));
  return out;
}

// ---------- Clip ----------
// Hỗ trợ: {fps, loop, frames:[{pose:{...}} | {...pose}]}  hoặc  {fps, loop, length, keys:[{t, pose}]} (tự nội suy)
const lerp = (a, b, k) => a + (b - a) * k;
function lerpPoseVal(a, b, k) {
  const A = normPose(a), B = normPose(b), out = { ...A };
  if (A.rotate !== undefined || B.rotate !== undefined) out.rotate = lerp(+A.rotate || 0, +B.rotate || 0, k);
  if (A.translate || B.translate) {
    const ta = A.translate || [0, 0], tb = B.translate || [0, 0];
    out.translate = [lerp(+ta[0] || 0, +tb[0] || 0, k), lerp(+ta[1] || 0, +tb[1] || 0, k)];
  }
  if (typeof A.scale === 'number' || typeof B.scale === 'number') out.scale = lerp(+A.scale || 1, +B.scale || 1, k);
  return out;
}
const framePose = fr => (fr && fr.pose && typeof fr.pose === 'object' ? fr.pose : (fr && typeof fr === 'object' ? fr : {}));

export function expandClip(name, clip) {
  const fps = Math.max(1, Math.min(60, +clip.fps || 8));
  const loop = clip.loop !== false;
  let frames = [];
  if (Array.isArray(clip.frames) && clip.frames.length) {
    frames = clip.frames.map(framePose);
  } else if (Array.isArray(clip.keys) && clip.keys.length) {
    const keys = [...clip.keys].sort((a, b) => (+a.t || 0) - (+b.t || 0));
    const length = Math.max(1, Math.round(+clip.length || ((+keys[keys.length - 1].t || 0) + (loop ? 0 : 1)) || 1));
    const ids = new Set();
    keys.forEach(k => Object.keys(framePose(k)).forEach(i => ids.add(i)));
    for (let f = 0; f < length; f++) {
      let a = keys[0], b = keys[0], ta = +keys[0].t || 0, tb = ta;
      for (let i = 0; i < keys.length; i++) {
        if ((+keys[i].t || 0) <= f) { a = keys[i]; ta = +keys[i].t || 0; }
      }
      const nxt = keys.find(k => (+k.t || 0) > f);
      if (nxt) { b = nxt; tb = +nxt.t || 0; }
      else if (loop) { b = keys[0]; tb = length + (+keys[0].t || 0); }
      else { b = a; tb = ta; }
      const k = tb > ta ? (f - ta) / (tb - ta) : 0;
      const pa = framePose(a), pb = framePose(b), fr = {};
      for (const id of ids) {
        const va = pa[id] !== undefined ? pa[id] : {}, vb = pb[id] !== undefined ? pb[id] : va;
        fr[id] = lerpPoseVal(va, vb, k);
      }
      frames.push(fr);
    }
  }
  return { name, fps, loop, frames };
}

export function expandClips(...sources) {
  const out = {};
  for (const src of sources) {
    if (!src || typeof src !== 'object') continue;
    const c = src.clips && typeof src.clips === 'object' ? src.clips : src;
    for (const [name, clip] of Object.entries(c)) {
      if (clip && typeof clip === 'object') {
        const ex = expandClip(name, clip);
        if (ex.frames.length) out[name] = ex;
      }
    }
  }
  return out;
}
// Clip riêng cho 1 góc: "walk@S" ưu tiên hơn "walk"
export const pickClip = (clips, name, angle) => clips[`${name}@${angle}`] || clips[name] || null;

// ---------- FK ----------
export function worldMatrices(parts, poseMap) {
  const byId = new Map(parts.map(p => [p.id, p]));
  const cache = new Map(), visiting = new Set();
  const get = id => {
    if (cache.has(id)) return cache.get(id);
    if (visiting.has(id)) throw new Error(`Xương bị tham chiếu vòng: ${id}`);
    const p = byId.get(id);
    if (!p) throw new Error(`Không có xương: ${id}`);
    visiting.add(id);
    const [px, py] = pivotCanvas(p);
    const po = normPose(poseMap && poseMap[id]);
    const rot = (+po.rotate || 0) * Math.PI / 180;
    const tr = Array.isArray(po.translate) ? po.translate : [0, 0];
    const tx = +tr[0] || 0, ty = +tr[1] || 0;
    const sc = po.scale;
    const sx = Array.isArray(sc) ? (+sc[0] || 1) : (sc !== undefined ? (+sc || 1) : 1);
    const sy = Array.isArray(sc) ? (+sc[1] || 1) : sx;
    const kx = po.flipX ? -sx : sx;
    const c = Math.cos(rot), s = Math.sin(rot);
    const a = c * kx, b0 = -s * sy, c0 = s * kx, d = c * sy;
    const loc = [a, b0, c0, d, px + tx - (a * px + b0 * py), py + ty - (c0 * px + d * py)];
    const res = p.parent && byId.has(p.parent) ? mm(get(p.parent), loc) : loc;
    visiting.delete(id);
    cache.set(id, res);
    return res;
  };
  for (const p of parts) get(p.id);
  return cache;
}

// ---------- Ảnh ----------
export function blit(dst, dw, dh, src, sw, sh, dx, dy) {
  for (let sy = 0; sy < sh; sy++) {
    const ty = dy + sy;
    if (ty < 0 || ty >= dh) continue;
    for (let sx = 0; sx < sw; sx++) {
      const si = (sy * sw + sx) * 4;
      const sa = src[si + 3];
      if (sa === 0) continue;
      const tx = dx + sx;
      if (tx < 0 || tx >= dw) continue;
      const di = (ty * dw + tx) * 4;
      const da = dst[di + 3];
      if (sa === 255 || da === 0) {
        dst[di] = src[si]; dst[di + 1] = src[si + 1]; dst[di + 2] = src[si + 2]; dst[di + 3] = sa;
      } else {
        const a = sa / 255, ia = 1 - a;
        dst[di] = Math.round(src[si] * a + dst[di] * ia);
        dst[di + 1] = Math.round(src[si + 1] * a + dst[di + 1] * ia);
        dst[di + 2] = Math.round(src[si + 2] * a + dst[di + 2] * ia);
        dst[di + 3] = Math.min(255, Math.round(sa + da * ia));
      }
    }
  }
}

export function mirrorBuf(buf, W, H, axisX) {
  const out = new Uint8Array(W * H * 4);
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      const nx = 2 * axisX - 1 - x;
      if (nx < 0 || nx >= W) continue;
      const si = (y * W + x) * 4, di = (y * W + nx) * 4;
      out[di] = buf[si]; out[di + 1] = buf[si + 1]; out[di + 2] = buf[si + 2]; out[di + 3] = buf[si + 3];
    }
  }
  return out;
}

const isIdentity = m => Math.abs(m[0] - 1) < 1e-9 && Math.abs(m[1]) < 1e-9 && Math.abs(m[2]) < 1e-9 && Math.abs(m[3] - 1) < 1e-9 && Math.abs(m[4]) < 1e-9 && Math.abs(m[5]) < 1e-9;

export function zFor(part, idx, angleName, srcAngle, po) {
  if (po && po.z !== undefined) return +po.z;
  const zb = part.zByAngle || {};
  return zb[angleName] ?? zb[srcAngle] ?? part.z ?? idx;
}

// Ghép 1 khung hình. assets: Map "id:angle" -> {rgba,width,height}. poseMap: {id: pose}.
export function composeFrame({ parts, assets, poseMap = {}, angleName, mapInfo, W, H, anchor, xfMat }) {
  const src = mapInfo.source;
  parts = parts.map(p => partAt(p, src));
  const worlds = worldMatrices(parts, poseMap);
  const order = parts.map((p, i) => ({ p, i, z: zFor(p, i, angleName, src, normPose(poseMap[p.id])) }))
    .sort((a, b) => a.z - b.z || a.i - b.i);
  let comp = new Uint8Array(W * H * 4);
  for (const { p } of order) {
    const po = normPose(poseMap[p.id]);
    if (po.visible === false) continue;
    const a = assets.get(`${p.id}:${src}`);
    if (!a) continue;
    let layer = new Uint8ClampedArray(W * H * 4);
    blit(layer, W, H, a.rgba, a.width, a.height, p.offset?.[0] ?? 0, p.offset?.[1] ?? 0);
    const m = worlds.get(p.id);
    if (!isIdentity(m)) layer = xfMat(layer, W, H, m, false);
    if (po.opacity !== undefined && +po.opacity < 1) {
      const o = Math.max(0, +po.opacity);
      for (let i = 3; i < layer.length; i += 4) layer[i] = Math.round(layer[i] * o);
    }
    blit(comp, W, H, layer, W, H, 0, 0);
  }
  const pivots = parts.map(p => {
    const w = ap(worlds.get(p.id), pivotCanvas(p));
    return [mapInfo.flipX ? 2 * anchor[0] - 1 - Math.floor(w[0]) : Math.floor(w[0]), Math.floor(w[1]), p.id];
  });
  if (mapInfo.flipX) comp = mirrorBuf(comp, W, H, anchor[0]);
  return { buf: comp, pivots };
}

// ---------- Chẩn đoán ----------
export function nearestOpaque(rgba, w, h, px, py, R) {
  let best = Infinity;
  const x0 = Math.max(0, Math.floor(px - R)), x1 = Math.min(w - 1, Math.ceil(px + R));
  const y0 = Math.max(0, Math.floor(py - R)), y1 = Math.min(h - 1, Math.ceil(py + R));
  for (let y = y0; y <= y1; y++) {
    for (let x = x0; x <= x1; x++) {
      if (rgba[(y * w + x) * 4 + 3] === 0) continue;
      const d = Math.hypot(x + 0.5 - px, y + 0.5 - py);
      if (d < best) best = d;
    }
  }
  return best;
}

// Khớp hở: pivot của con phải nằm trên/sát pixel của cha và của chính nó
export function jointWarnings(partsIn, assets, angles, tol = 2.5) {
  const out = [];
  for (const ang of angles) {
    const parts = partsIn.map(p => partAt(p, ang));
    const byId = new Map(parts.map(p => [p.id, p]));
    for (const p of parts) {
      const c = assets.get(`${p.id}:${ang}`);
      if (!c) continue;
      const [jx, jy] = pivotCanvas(p);
      const own = nearestOpaque(c.rgba, c.width, c.height, jx - (p.offset?.[0] ?? 0), jy - (p.offset?.[1] ?? 0), tol + 3);
      if (own > tol) out.push(`[khớp] ${p.id}_${ang}: pivot (${jx},${jy}) cách pixel của chính mảnh ${own === Infinity ? '>' + (tol + 3).toFixed(0) : own.toFixed(1)}px — pivot đang nằm ngoài hình`);
      if (!p.parent) continue;
      const par = byId.get(p.parent), pa = par && assets.get(`${par.id}:${ang}`);
      if (!pa) continue;
      const d = nearestOpaque(pa.rgba, pa.width, pa.height, jx - (par.offset?.[0] ?? 0), jy - (par.offset?.[1] ?? 0), tol + 3);
      if (d > tol) out.push(`[khớp] ${p.id}_${ang}: khớp (${jx},${jy}) cách mảnh cha ${par.id} ${d === Infinity ? '>' + (tol + 3).toFixed(0) : d.toFixed(1)}px — hở khi xoay, chỉnh pivot/offset hoặc vẽ đệm khớp tròn`);
    }
  }
  return out;
}

// Mảnh nổi: các cụm pixel rời nhau (8-liên thông) sau khi ghép. Trả [{size,bbox}] không tính cụm lớn nhất.
export function floatingIslands(buf, W, H, minSize = 4) {
  const lab = new Int32Array(W * H);
  const comps = [];
  const stack = [];
  for (let s = 0; s < W * H; s++) {
    if (buf[s * 4 + 3] === 0 || lab[s]) continue;
    const id = comps.length + 1;
    let size = 0, minX = W, minY = H, maxX = -1, maxY = -1;
    stack.length = 0; stack.push(s); lab[s] = id;
    while (stack.length) {
      const q = stack.pop();
      const x = q % W, y = (q / W) | 0;
      size++;
      if (x < minX) minX = x; if (x > maxX) maxX = x; if (y < minY) minY = y; if (y > maxY) maxY = y;
      for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) {
        if (!dx && !dy) continue;
        const nx = x + dx, ny = y + dy;
        if (nx < 0 || ny < 0 || nx >= W || ny >= H) continue;
        const n = ny * W + nx;
        if (lab[n] || buf[n * 4 + 3] === 0) continue;
        lab[n] = id; stack.push(n);
      }
    }
    comps.push({ size, bbox: [minX, minY, maxX, maxY] });
  }
  if (comps.length <= 1) return [];
  const sorted = [...comps].sort((a, b) => b.size - a.size);
  return sorted.slice(1).filter(c => c.size >= minSize);
}
