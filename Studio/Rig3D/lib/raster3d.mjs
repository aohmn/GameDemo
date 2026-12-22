// lib/raster3d.mjs — Pure-JS 3D Skeleton + Software Z-buffer Pixel Rasterizer (0 deps).
// Implements the Alabaster Dawn / codixel best practices:
//  1) Real 3D FK bone hierarchy (x, y, z) -> orthographic 2.5D projection (yaw + pitch)
//  2) Hardware-free Z-buffer pixel compositing (automatic back/front occlusion)
//  3) Strict 2-3 tone flat cel-shading locked to each material's palette colors
//  4) Selective 1px outer outline applied AFTER compositing (zero overlapping joint seams!)
import { vAdd, vSub, vDot, vNorm, m4Id, m4Mul, m4Trans, m4RotX, m4RotY, m4FromEuler, m4TransformPoint, m4TransformDir } from './math3d.mjs';

export function hexToRgba(hex) {
  const h = String(hex).replace('#', '');
  return [parseInt(h.slice(0, 2), 16), parseInt(h.slice(2, 4), 16), parseInt(h.slice(4, 6), 16), 255];
}

// Compute bone world matrices (parent -> child) using Y-up coordinate system:
//  +X = character's left (screen right when facing camera at yaw=0? Wait: let's keep intuitive camera convention:)
//  When yaw=0 (facing camera S): +Z points TOWARD camera, +Y points UP, +X points viewer's RIGHT.
export function computeBoneMatrices(bones, pose = {}) {
  const byId = new Map(bones.map(b => [b.id, b]));
  const world = new Map();

  function resolve(id) {
    if (world.has(id)) return world.get(id);
    const b = byId.get(id);
    if (!b) return m4Id();
    const pos = b.pos || [0, 0, 0];
    const baseRot = b.rot || [0, 0, 0];
    const p = pose[id] || {};
    const tOff = p.translate || [0, 0, 0];
    const rOff = p.rot || [0, 0, 0];
    const local = m4Mul(
      m4Trans(pos[0] + tOff[0], pos[1] + tOff[1], pos[2] + tOff[2]),
      m4FromEuler(baseRot[0] + rOff[0], baseRot[1] + rOff[1], baseRot[2] + rOff[2]),
    );
    const m = b.parent ? m4Mul(resolve(b.parent), local) : local;
    world.set(id, m);
    return m;
  }

  for (const b of bones) resolve(b.id);
  return world;
}

// Linearly interpolate two poses at u in [0, 1] with optional ease
function lerpPose(a = {}, b = {}, u = 0) {
  const ids = new Set([...Object.keys(a), ...Object.keys(b)]);
  const out = {};
  const lerp3 = (p, q) => [p[0] + (q[0] - p[0]) * u, p[1] + (q[1] - p[1]) * u, p[2] + (q[2] - p[2]) * u];
  for (const id of ids) {
    const pa = a[id] || {}, pb = b[id] || {};
    out[id] = {
      rot: lerp3(pa.rot || [0, 0, 0], pb.rot || [0, 0, 0]),
      translate: lerp3(pa.translate || [0, 0, 0], pb.translate || [0, 0, 0]),
    };
  }
  return out;
}

export function sampleClipPose(clip, t) {
  const keys = clip?.keys || [];
  if (!keys.length) return {};
  if (keys.length === 1) return keys[0].pose || {};
  const len = clip.length || keys[keys.length - 1].t || 1;
  const loop = clip.loop !== false;
  const tt = loop ? ((t % len) + len) % len : Math.max(0, Math.min(len, t));
  let k0 = keys[0], k1 = keys[keys.length - 1];
  for (let i = 0; i < keys.length - 1; i++) {
    if (tt >= keys[i].t && tt <= keys[i + 1].t) {
      k0 = keys[i];
      k1 = keys[i + 1];
      break;
    }
  }
  if (tt > keys[keys.length - 1].t && loop) {
    k0 = keys[keys.length - 1];
    k1 = { t: len + keys[0].t, pose: keys[0].pose };
  }
  const span = Math.max(1e-6, k1.t - k0.t);
  let u = Math.max(0, Math.min(1, (tt - k0.t) / span));
  // Smooth ease-in-out
  u = u * u * (3 - 2 * u);
  return lerpPose(k0.pose, k1.pose, u);
}

// Rasterize one frame at given size, camera yaw (deg), camera pitch (deg)
export function renderRig3DFrame(spec, opts = {}) {
  const size = opts.size || spec.canvas?.size || 64;
  const w = opts.width || size;
  const h = opts.height || size;
  const yaw = opts.yaw || 0;       // 0 = front (S), 90 = left side (W), 180 = back (N), 270 = right side (E)
  const pitch = opts.pitch ?? spec.canvas?.pitch ?? 18;
  const scale = opts.scale ?? spec.canvas?.scale ?? (h / 52);
  const footY = opts.footY ?? (h - Math.max(5, Math.round(h * 0.10)));
  const centerX = opts.centerX ?? Math.round(w / 2);
  const outlinePass = opts.outline !== false;
  const maskMode = !!opts.mask;

  const mats = {};
  for (const [k, m] of Object.entries(spec.materials || {})) {
    mats[k] = {
      shadow: hexToRgba(m.shadow || m.base),
      base: hexToRgba(m.base),
      highlight: hexToRgba(m.highlight || m.base),
      outline: hexToRgba(m.outline || spec.outline || '#211A29'),
      unlit: !!m.unlit,
      noOutline: !!m.noOutline,
      maskColor: m.maskColor ? hexToRgba(m.maskColor) : hexToRgba(m.base),
    };
  }

  // Consistent top-left key light in CAMERA space
  const lightDir = vNorm(opts.lightDir || [-0.55, 0.72, 0.42]);

  // Camera transform: rotate world by -yaw around Y, then +pitch around X so looking slightly down (2.5D!)
  const camMat = m4Mul(m4RotX(pitch), m4RotY(-yaw));

  const pose = opts.pose || {};
  const boneWorld = computeBoneMatrices(spec.bones || [], pose);

  const rgba = new Uint8Array(w * h * 4);
  const zbuf = new Float32Array(w * h).fill(-1e9);
  const matIdBuf = new Array(w * h).fill(null);
  const boneIdBuf = new Array(w * h).fill(null);

  function writePx(sx, sy, z, normalCam, matKey, boneId) {
    if (sx < 1 || sx >= w - 1 || sy < 1 || sy >= h - 1) return;
    const idx = sy * w + sx;
    if (z <= zbuf[idx]) return;
    const m = mats[matKey];
    if (!m) return;
    zbuf[idx] = z;
    matIdBuf[idx] = matKey;
    boneIdBuf[idx] = boneId;

    let col;
    if (maskMode) {
      col = m.maskColor;
    } else if (m.unlit) {
      col = m.base;
    } else {
      const ndl = vDot(vNorm(normalCam), lightDir);
      if (ndl > 0.48) col = m.highlight;
      else if (ndl < -0.05) col = m.shadow;
      else col = m.base;
    }
    const o = idx * 4;
    rgba[o] = col[0];
    rgba[o + 1] = col[1];
    rgba[o + 2] = col[2];
    rgba[o + 3] = 255;
  }

  // Helper: project camera-space point to integer screen pixel
  function toScreen(pc) {
    return [
      Math.round(centerX + pc[0] * scale),
      Math.round(footY - pc[1] * scale),
      pc[2],
    ];
  }

  // Render every primitive in spec.shapes
  for (const sh of spec.shapes || []) {
    const bm = boneWorld.get(sh.bone);
    if (!bm) continue;
    const sm = m4Mul(camMat, bm);
    const offset = sh.pos || [0, 0, 0];
    const srot = sh.rot || [0, 0, 0];
    const shapeMat = m4Mul(sm, m4Mul(m4Trans(offset[0], offset[1], offset[2]), m4FromEuler(srot[0], srot[1], srot[2])));

    if (sh.type === 'ellipsoid' || sh.type === 'sphere') {
      const r = sh.radius || sh.size || [1, 1, 1];
      const rx = Array.isArray(r) ? r[0] : r;
      const ry = Array.isArray(r) ? r[1] : r;
      const rz = Array.isArray(r) ? r[2] : r;
      const steps = Math.max(16, Math.ceil(Math.max(rx, ry, rz) * scale * 4.2));
      for (let iy = 0; iy <= steps; iy++) {
        const v = (iy / steps) * Math.PI;
        const sinV = Math.sin(v), cosV = Math.cos(v);
        const ring = Math.max(12, Math.ceil(sinV * steps * 3.0));
        for (let ix = 0; ix < ring; ix++) {
          const u = (ix / ring) * Math.PI * 2;
          const lx = rx * sinV * Math.cos(u);
          const ly = ry * cosV;
          const lz = rz * sinV * Math.sin(u);
          const nx = (sinV * Math.cos(u)) / Math.max(0.01, rx);
          const ny = cosV / Math.max(0.01, ry);
          const nz = (sinV * Math.sin(u)) / Math.max(0.01, rz);
          const pc = m4TransformPoint(shapeMat, [lx, ly, lz]);
          const nc = m4TransformDir(shapeMat, [nx, ny, nz]);
          if (nc[2] < -0.15) continue;
          const [sx, sy, sz] = toScreen(pc);
          writePx(sx, sy, sz, nc, sh.material, sh.bone);
        }
      }
    } else if (sh.type === 'box') {
      const [bx, by, bz] = sh.size || [2, 2, 2];
      const hx = bx / 2, hy = by / 2, hz = bz / 2;
      const faces = [
        { n: [0, 0, 1], a: [-hx, -hy, hz], u: [bx, 0, 0], v: [0, by, 0] },
        { n: [0, 0, -1], a: [hx, -hy, -hz], u: [-bx, 0, 0], v: [0, by, 0] },
        { n: [1, 0, 0], a: [hx, -hy, hz], u: [0, 0, -bz], v: [0, by, 0] },
        { n: [-1, 0, 0], a: [-hx, -hy, -hz], u: [0, 0, bz], v: [0, by, 0] },
        { n: [0, 1, 0], a: [-hx, hy, hz], u: [bx, 0, 0], v: [0, 0, -bz] },
        { n: [0, -1, 0], a: [-hx, -hy, -hz], u: [bx, 0, 0], v: [0, 0, bz] },
      ];
      for (const f of faces) {
        const nc = m4TransformDir(shapeMat, f.n);
        if (nc[2] < -0.05) continue;
        const nu = Math.max(3, Math.ceil(Math.hypot(...f.u) * scale * 2.0));
        const nv = Math.max(3, Math.ceil(Math.hypot(...f.v) * scale * 2.0));
        for (let iu = 0; iu <= nu; iu++) {
          const fu = iu / nu;
          for (let iv = 0; iv <= nv; iv++) {
            const fv = iv / nv;
            const lp = [
              f.a[0] + f.u[0] * fu + f.v[0] * fv,
              f.a[1] + f.u[1] * fu + f.v[1] * fv,
              f.a[2] + f.u[2] * fu + f.v[2] * fv,
            ];
            const pc = m4TransformPoint(shapeMat, lp);
            const [sx, sy, sz] = toScreen(pc);
            writePx(sx, sy, sz, nc, sh.material, sh.bone);
          }
        }
      }
    } else if (sh.type === 'capsule' || sh.type === 'rod') {
      const a = sh.from || [0, 0, 0];
      const b = sh.to || [0, -4, 0];
      const r0 = sh.r0 ?? sh.radius ?? 1.0;
      const r1 = sh.r1 ?? sh.radius ?? 1.0;
      const d = vSub(b, a);
      const len = Math.hypot(...d);
      const steps = Math.max(4, Math.ceil(len * scale * 2.5));
      for (let i = 0; i <= steps; i++) {
        const t = i / steps;
        const cx = a[0] + d[0] * t, cy = a[1] + d[1] * t, cz = a[2] + d[2] * t;
        const r = r0 + (r1 - r0) * t;
        const rs = Math.max(6, Math.ceil(r * scale * 4));
        const pcCenter = m4TransformPoint(shapeMat, [cx, cy, cz]);
        const [sx0, sy0, sz0] = toScreen(pcCenter);
        // Quick high-quality billboarded sphere stamp for smooth tapered limbs/rods!
        const pr = Math.max(0.5, r * scale);
        const ir = Math.ceil(pr);
        for (let dy = -ir; dy <= ir; dy++) {
          for (let dx = -ir; dx <= ir; dx++) {
            const dist2 = (dx * dx + dy * dy) / (pr * pr);
            if (dist2 <= 1.0) {
              const nz = Math.sqrt(Math.max(0, 1 - dist2));
              const nc = [dx / pr, -dy / pr, nz];
              writePx(sx0 + dx, sy0 + dy, sz0 + nz * r, nc, sh.material, sh.bone);
            }
          }
        }
      }
    } else if (sh.type === 'disc') {
      const r = sh.radius || 5;
      const th = sh.thickness || 0.8;
      const stepsR = Math.max(12, Math.ceil(r * scale * 3.4));
      for (let ir = 0; ir <= stepsR; ir++) {
        const rr = (ir / stepsR) * r;
        const seg = Math.max(10, Math.ceil(rr * scale * 6.5));
        for (let is = 0; is < seg; is++) {
          const ang = (is / seg) * Math.PI * 2;
          const lx = rr * Math.cos(ang), lz = rr * Math.sin(ang);
          // Top face
          const pt = m4TransformPoint(shapeMat, [lx, th / 2, lz]);
          const nt = m4TransformDir(shapeMat, [0, 1, 0]);
          const [tx, ty, tz] = toScreen(pt);
          writePx(tx, ty, tz, nt, sh.material, sh.bone);
          // Bottom face
          const pb = m4TransformPoint(shapeMat, [lx, -th / 2, lz]);
          const nb = m4TransformDir(shapeMat, [0, -1, 0]);
          const [bx, by, bz] = toScreen(pb);
          writePx(bx, by, bz, nb, sh.material, sh.bone);
        }
      }
    } else if (sh.type === 'eye') {
      // Crisp directional eye decal only visible when facing roughly toward camera
      const pc = m4TransformPoint(shapeMat, [0, 0, 0]);
      const nc = m4TransformDir(shapeMat, [0, 0, 1]);
      if (nc[2] < 0.22) continue;
      const [sx, sy, sz] = toScreen(pc);
      if (sh.style === 'pixel' || sh.rx !== undefined || sh.ry !== undefined) {
        // Clean pixel-art vertical pill eye (solid rectangular core, rounded feel, optional top-left glint)
        const wPx = Math.max(1, Math.round((sh.rx ?? 0.36) * 2 * scale));
        const hPx = Math.max(2, Math.round((sh.ry ?? 0.56) * 2 * scale));
        const xStart = -Math.floor(wPx / 2);
        const yStart = -Math.floor(hPx / 2);
        for (let iy = 0; iy < hPx; iy++) {
          for (let ix = 0; ix < wPx; ix++) {
            // Optional subtle sclera on bottom-outer corner only when wide enough (>= 3px)
            let matKey = sh.material;
            if (!maskMode) {
              if (wPx >= 2 && hPx >= 3 && ix === 0 && iy === 0) {
                matKey = sh.specMaterial || 'white';
              } else if (sh.scleraMaterial && wPx >= 3 && ix === wPx - 1 && iy === hPx - 1) {
                matKey = sh.scleraMaterial;
              }
            }
            writePx(sx + xStart + ix, sy + yStart + iy, sz + 0.72, [0, 0, 1], matKey, sh.bone);
          }
        }
      } else {
        const rad = Math.max(0.7, (sh.radius || 0.85) * scale);
        const ir = Math.ceil(rad);
        for (let dy = -ir; dy <= ir + 1; dy++) {
          for (let dx = -ir; dx <= ir; dx++) {
            if (dx * dx + dy * dy <= rad * rad + 0.4) {
              // Top-left white specular highlight on iris!
              const isSpec = dx === -Math.max(0, ir - 1) && dy === -Math.max(0, ir - 1);
              const matKey = isSpec ? (sh.specMaterial || 'white') : sh.material;
              writePx(sx + dx, sy + dy, sz + 0.65, [0, 0, 1], matKey, sh.bone);
            }
          }
        }
      }
    }
  }

  // ---------- POST-PASS: Selective 1px outer outline (zero overlapping seams!) ----------
  if (outlinePass && !maskMode) {
    const src = new Uint8Array(rgba);
    const dirs = [[1, 0], [-1, 0], [0, 1], [0, -1]];
    for (let y = 0; y < h; y++) {
      for (let x = 0; x < w; x++) {
        const idx = y * w + x;
        if (src[idx * 4 + 3] > 0) continue;
        let pickMat = null;
        let bestZ = -1e9;
        for (const [dx, dy] of dirs) {
          const nx = x + dx, ny = y + dy;
          if (nx < 0 || nx >= w || ny < 0 || ny >= h) continue;
          const nIdx = ny * w + nx;
          if (src[nIdx * 4 + 3] > 0 && !mats[matIdBuf[nIdx]]?.noOutline && zbuf[nIdx] > bestZ) {
            bestZ = zbuf[nIdx];
            pickMat = matIdBuf[nIdx];
          }
        }
        if (pickMat) {
          const ol = mats[pickMat].outline;
          const o = idx * 4;
          rgba[o] = ol[0];
          rgba[o + 1] = ol[1];
          rgba[o + 2] = ol[2];
          rgba[o + 3] = 255;
        }
      }
    }
  }

  return { width: w, height: h, rgba, anchor: [centerX, footY] };
}

// Strict validation: catch wrong bone IDs, material names, and clip pose bone references
export function validateRig3DSpec(spec) {
  const errors = [];
  if (!spec || typeof spec !== 'object') {
    return ['Invalid spec: expected JSON object'];
  }
  const bones = Array.isArray(spec.bones) ? spec.bones : [];
  const boneIds = new Set();
  for (let i = 0; i < bones.length; i++) {
    const b = bones[i];
    if (!b?.id) {
      errors.push(`bones[${i}]: missing bone id`);
      continue;
    }
    if (boneIds.has(b.id)) errors.push(`bones[${i}]: duplicate bone id "${b.id}"`);
    boneIds.add(b.id);
  }
  for (const b of bones) {
    if (b?.parent && !boneIds.has(b.parent)) {
      errors.push(`bone "${b.id}": unknown parent bone "${b.parent}"`);
    }
  }
  const materials = spec.materials && typeof spec.materials === 'object' ? spec.materials : {};
  const matIds = new Set(Object.keys(materials));
  const VALID_SHAPE_TYPES = new Set(['ellipsoid', 'sphere', 'box', 'capsule', 'rod', 'disc', 'eye']);
  for (let i = 0; i < (spec.shapes || []).length; i++) {
    const sh = spec.shapes[i];
    if (!sh.type || !VALID_SHAPE_TYPES.has(sh.type)) {
      errors.push(`shapes[${i}]: unknown shape type "${sh.type}". Valid: ${[...VALID_SHAPE_TYPES].join(', ')}`);
    }
    if (!sh.bone || !boneIds.has(sh.bone)) {
      errors.push(`shapes[${i}]: unknown bone "${sh.bone}"`);
    }
    if (!sh.material || !matIds.has(sh.material)) {
      errors.push(`shapes[${i}]: unknown material "${sh.material}"`);
    }
    if (sh.specMaterial && !matIds.has(sh.specMaterial)) {
      errors.push(`shapes[${i}]: unknown specMaterial "${sh.specMaterial}"`);
    }
    if (sh.scleraMaterial && !matIds.has(sh.scleraMaterial)) {
      errors.push(`shapes[${i}]: unknown scleraMaterial "${sh.scleraMaterial}"`);
    }
  }
  if (spec.clips && typeof spec.clips === 'object') {
    for (const [cname, clip] of Object.entries(spec.clips)) {
      for (let ki = 0; ki < (clip?.keys || []).length; ki++) {
        const pose = clip.keys[ki]?.pose || {};
        for (const bid of Object.keys(pose)) {
          if (!boneIds.has(bid)) {
            errors.push(`clip "${cname}" key[${ki}]: unknown bone "${bid}"`);
          }
        }
      }
    }
  }
  return errors;
}
