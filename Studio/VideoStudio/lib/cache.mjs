// lib/cache.mjs — Lightweight per-shot raw frame cache (zlib-compressed) for fast iterative renders.
// Hashes only assets actually referenced by each shot + includes automatic size/count pruning for mobile.
import fs from 'node:fs';
import path from 'node:path';
import zlib from 'node:zlib';
import crypto from 'node:crypto';

export function collectShotAssetIds(shot) {
  const ids = new Set();
  for (const l of shot?.layers || []) {
    if (!l || typeof l !== 'object') continue;
    if (l.asset) ids.add(l.asset);
    if (l.leftAsset) ids.add(l.leftAsset);
    if (l.rightAsset) ids.add(l.rightAsset);
    if (l.type === 'tilemap' && l.tiles && typeof l.tiles === 'object') {
      for (const v of Object.values(l.tiles)) {
        if (typeof v === 'string' && !v.startsWith('#')) ids.add(v);
      }
    }
    if (l.type === 'parallax' && Array.isArray(l.planes)) {
      for (const p of l.planes) {
        if (p?.asset) ids.add(p.asset);
      }
    }
  }
  return [...ids].sort();
}

export function computeShotHash(spec, shot, assets) {
  const usedIds = collectShotAssetIds(shot);
  const assetSig = {};
  for (const id of usedIds) {
    const a = assets.get(id);
    if (a?.src && fs.existsSync(a.src)) {
      const st = fs.statSync(a.src);
      assetSig[id] = `${a.src}:${st.size}:${Math.floor(st.mtimeMs)}`;
    } else if (a) {
      assetSig[id] = a.kind || 'inline';
    }
  }
  const h = crypto.createHash('sha1');
  h.update(JSON.stringify({
    v: 2,
    w: spec.width,
    h: spec.height,
    fps: spec.fps,
    lang: spec.lang,
    theme: spec.theme,
    overlays: spec.overlays,
    shot,
    assets: assetSig,
  }));
  return h.digest('hex').slice(0, 16);
}

export class ShotCache {
  constructor(cacheDir) {
    this.dir = cacheDir;
    fs.mkdirSync(this.dir, { recursive: true });
    this.hits = 0;
    this.misses = 0;
  }

  framePath(hash, localFrame) {
    return path.join(this.dir, `${hash}_${String(localFrame).padStart(4, '0')}.bin.gz`);
  }

  get(hash, localFrame, expectedLen) {
    const p = this.framePath(hash, localFrame);
    if (!fs.existsSync(p)) {
      this.misses++;
      return null;
    }
    try {
      const raw = zlib.inflateSync(fs.readFileSync(p));
      if (raw.length !== expectedLen) return null;
      this.hits++;
      return new Uint8Array(raw.buffer, raw.byteOffset, raw.byteLength);
    } catch {
      this.misses++;
      return null;
    }
  }

  set(hash, localFrame, buf) {
    const p = this.framePath(hash, localFrame);
    try {
      fs.writeFileSync(p, zlib.deflateSync(buf, { level: 1 }));
    } catch { /* ignore cache write failure */ }
  }

  /**
   * Prunes oldest .bin.gz files if total cache size exceeds maxBytes (default 256 MB).
   */
  prune(maxBytes = 256 * 1024 * 1024) {
    try {
      const entries = [];
      let total = 0;
      for (const name of fs.readdirSync(this.dir)) {
        if (!name.endsWith('.bin.gz')) continue;
        const full = path.join(this.dir, name);
        const st = fs.statSync(full);
        total += st.size;
        entries.push({ full, size: st.size, mtimeMs: st.mtimeMs });
      }
      if (total <= maxBytes) return { removed: 0, totalBytes: total };
      entries.sort((a, b) => a.mtimeMs - b.mtimeMs);
      let removed = 0;
      for (const e of entries) {
        if (total <= maxBytes) break;
        try {
          fs.unlinkSync(e.full);
          total -= e.size;
          removed++;
        } catch { /* ignore */ }
      }
      return { removed, totalBytes: total };
    } catch {
      return { removed: 0, totalBytes: 0 };
    }
  }
}
