/**
 * Pixel2D v2 — PixelGrid buffer, deterministic PRNG, pixel-art primitives,
 * curve cleanup, selective dark-tinted outline, shading, glints, and ground shadow.
 * Pure portable ESM module (zero dependencies).
 */

import {
  clamp,
  deriveOutlineColor,
  luminance,
  packRGBA,
  parseColor,
  toHex,
  unpackRGBA,
} from './color.js';

/**
 * Deterministic 32-bit seeded PRNG (mulberry32).
 * @param {number} seed
 * @returns {() => number} returns float in [0, 1)
 */
export function createRng(seed = 1337) {
  let a = (seed >>> 0) || 1;
  return function next() {
    a |= 0;
    a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

/**
 * Hash a 2D integer coordinate with a seed to a deterministic float in [0, 1).
 */
export function hash2D(x, y, seed = 1) {
  let n = Math.imul(x, 374761393) + Math.imul(y, 668265263) + Math.imul(seed, 1442695041);
  n = (n ^ (n >>> 13)) | 0;
  n = Math.imul(n, 1274126177);
  return ((n ^ (n >>> 16)) >>> 0) / 4294967296;
}

/**
 * 4×4 ordered Bayer matrix (values 0..15 / 16) for clean retro dithering.
 */
export const BAYER_4X4 = [
  [0, 8, 2, 10],
  [12, 4, 14, 6],
  [3, 11, 1, 9],
  [15, 7, 13, 5],
];

export function bayerThreshold(x, y) {
  return (BAYER_4X4[y & 3][x & 3] + 0.5) / 16;
}

/**
 * Pack any hex / array / packed int color into uint32 RGBA (0 for transparent).
 */
export function toPacked(color) {
  if (color === 0 || color == null) return 0;
  if (typeof color === 'number') return color >>> 0;
  const rgba = parseColor(color);
  if (!rgba || rgba[3] === 0) return 0;
  return packRGBA(rgba[0], rgba[1], rgba[2], rgba[3]);
}

/**
 * Native-resolution pixel buffer storing 0xRRGGBBAA uint32 values.
 */
export class PixelGrid {
  /**
   * @param {number} width
   * @param {number} height
   * @param {Uint32Array} [data]
   */
  constructor(width, height, data) {
    this.w = Math.max(1, Math.round(width));
    this.h = Math.max(1, Math.round(height));
    this.data = data ? new Uint32Array(data) : new Uint32Array(this.w * this.h);
  }

  clone() {
    return new PixelGrid(this.w, this.h, this.data);
  }

  inBounds(x, y) {
    return x >= 0 && y >= 0 && x < this.w && y < this.h;
  }

  idx(x, y) {
    return y * this.w + x;
  }

  get(x, y) {
    const ix = Math.round(x);
    const iy = Math.round(y);
    if (!this.inBounds(ix, iy)) return 0;
    return this.data[iy * this.w + ix];
  }

  getHex(x, y) {
    const v = this.get(x, y);
    return v === 0 ? null : toHex(v);
  }

  isOpaque(x, y) {
    const v = this.get(x, y);
    return (v & 255) > 0;
  }

  /**
   * Set pixel directly (alpha-over when color alpha < 255 unless overwrite=true).
   */
  set(x, y, color, overwrite = false) {
    const ix = Math.round(x);
    const iy = Math.round(y);
    if (!this.inBounds(ix, iy)) return;
    const p = toPacked(color);
    if (p === 0) {
      if (overwrite || color === null || color === '.' || color === 'transparent' || color === 0) {
        this.data[iy * this.w + ix] = 0;
      }
      return;
    }
    const sa = p & 255;
    if (overwrite || sa === 255) {
      this.data[iy * this.w + ix] = p;
      return;
    }
    const dst = this.data[iy * this.w + ix];
    const da = dst & 255;
    if (da === 0) {
      this.data[iy * this.w + ix] = p;
      return;
    }
    const srcA = sa / 255;
    const dstA = da / 255;
    const outA = srcA + dstA * (1 - srcA);
    const [sr, sg, sb] = unpackRGBA(p);
    const [dr, dg, db] = unpackRGBA(dst);
    const r = Math.round((sr * srcA + dr * dstA * (1 - srcA)) / outA);
    const g = Math.round((sg * srcA + dg * dstA * (1 - srcA)) / outA);
    const b = Math.round((sb * srcA + db * dstA * (1 - srcA)) / outA);
    this.data[iy * this.w + ix] = packRGBA(r, g, b, Math.round(outA * 255));
  }

  /**
   * Set pixel only if it is currently empty (transparent).
   */
  setIfEmpty(x, y, color) {
    if (!this.isOpaque(x, y)) this.set(x, y, color, true);
  }

  /**
   * Replace pixel only if it is already opaque (useful for glints, shading, texture).
   */
  setIfOpaque(x, y, color) {
    if (this.isOpaque(x, y)) this.set(x, y, color, false);
  }

  clear() {
    this.data.fill(0);
  }

  fill(color) {
    const p = toPacked(color);
    this.data.fill(p);
  }

  fillRect(x, y, w, h, color, overwrite = false) {
    const x0 = Math.round(x);
    const y0 = Math.round(y);
    const x1 = x0 + Math.round(w);
    const y1 = y0 + Math.round(h);
    for (let py = y0; py < y1; py++) {
      for (let px = x0; px < x1; px++) {
        this.set(px, py, color, overwrite);
      }
    }
  }

  strokeRect(x, y, w, h, color) {
    const x0 = Math.round(x);
    const y0 = Math.round(y);
    const x1 = x0 + Math.round(w) - 1;
    const y1 = y0 + Math.round(h) - 1;
    for (let px = x0; px <= x1; px++) {
      this.set(px, y0, color);
      this.set(px, y1, color);
    }
    for (let py = y0; py <= y1; py++) {
      this.set(x0, py, color);
      this.set(x1, py, color);
    }
  }

  /**
   * Pixel-art rounded rectangle (trims sharp 1px corners cleanly).
   */
  fillRoundRect(x, y, w, h, r, color) {
    const x0 = Math.round(x);
    const y0 = Math.round(y);
    const rw = Math.round(w);
    const rh = Math.round(h);
    const rad = Math.max(0, Math.min(Math.round(r), Math.floor(Math.min(rw, rh) / 2)));
    for (let dy = 0; dy < rh; dy++) {
      for (let dx = 0; dx < rw; dx++) {
        let inside = true;
        if (rad === 1) {
          if ((dx === 0 || dx === rw - 1) && (dy === 0 || dy === rh - 1)) inside = false;
        } else if (rad > 1) {
          const cx = dx < rad ? rad - 1 - dx : dx >= rw - rad ? dx - (rw - rad) : -1;
          const cy = dy < rad ? rad - 1 - dy : dy >= rh - rad ? dy - (rh - rad) : -1;
          if (cx >= 0 && cy >= 0) {
            inside = cx * cx + cy * cy < rad * rad - 0.15;
          }
        }
        if (inside) this.set(x0 + dx, y0 + dy, color);
      }
    }
  }

  /**
   * Symmetric pixel-art ellipse using half-pixel center bias so even diameters stay clean.
   */
  fillEllipse(cx, cy, rx, ry, color) {
    if (rx <= 0 || ry <= 0) return;
    const x0 = Math.floor(cx - rx - 1);
    const x1 = Math.ceil(cx + rx + 1);
    const y0 = Math.floor(cy - ry - 1);
    const y1 = Math.ceil(cy + ry + 1);
    for (let py = y0; py <= y1; py++) {
      for (let px = x0; px <= x1; px++) {
        const dx = (px - cx) / rx;
        const dy = (py - cy) / ry;
        if (dx * dx + dy * dy <= 1.02) {
          this.set(px, py, color);
        }
      }
    }
  }

  fillCircle(cx, cy, r, color) {
    this.fillEllipse(cx, cy, r, r, color);
  }

  fillDiamond(cx, cy, rx, ry, color) {
    const x0 = Math.floor(cx - rx);
    const x1 = Math.ceil(cx + rx);
    const y0 = Math.floor(cy - ry);
    const y1 = Math.ceil(cy + ry);
    for (let py = y0; py <= y1; py++) {
      for (let px = x0; px <= x1; px++) {
        if (Math.abs(px - cx) / Math.max(0.5, rx) + Math.abs(py - cy) / Math.max(0.5, ry) <= 1.04) {
          this.set(px, py, color);
        }
      }
    }
  }

  /**
   * Scanline polygon fill.
   * @param {Array<[number, number]>} points
   * @param {string|number} color
   */
  fillPoly(points, color) {
    if (!Array.isArray(points) || points.length < 3) return;
    let minY = Infinity;
    let maxY = -Infinity;
    for (const p of points) {
      if (p[1] < minY) minY = p[1];
      if (p[1] > maxY) maxY = p[1];
    }
    const yStart = Math.max(0, Math.floor(minY));
    const yEnd = Math.min(this.h - 1, Math.ceil(maxY));
    for (let y = yStart; y <= yEnd; y++) {
      const scanY = y + 0.5;
      const xs = [];
      for (let i = 0, j = points.length - 1; i < points.length; j = i++) {
        const [x1, y1] = points[j];
        const [x2, y2] = points[i];
        if ((y1 <= scanY && y2 > scanY) || (y2 <= scanY && y1 > scanY)) {
          xs.push(x1 + ((scanY - y1) * (x2 - x1)) / (y2 - y1));
        }
      }
      xs.sort((a, b) => a - b);
      for (let i = 0; i + 1 < xs.length; i += 2) {
        const x0 = Math.max(0, Math.ceil(xs[i] - 0.5));
        const x1 = Math.min(this.w - 1, Math.floor(xs[i + 1] + 0.5));
        for (let x = x0; x <= x1; x++) this.set(x, y, color);
      }
    }
  }

  /**
   * Draw a pixel-perfect Bresenham line (optionally stripping L-shaped double corners).
   */
  drawLine(x0, y0, x1, y1, color, pixelPerfect = true) {
    let ix0 = Math.round(x0);
    let iy0 = Math.round(y0);
    const ix1 = Math.round(x1);
    const iy1 = Math.round(y1);
    const pts = [];
    const dx = Math.abs(ix1 - ix0);
    const dy = Math.abs(iy1 - iy0);
    const sx = ix0 < ix1 ? 1 : -1;
    const sy = iy0 < iy1 ? 1 : -1;
    let err = dx - dy;

    while (true) {
      pts.push([ix0, iy0]);
      if (ix0 === ix1 && iy0 === iy1) break;
      const e2 = err * 2;
      if (e2 > -dy) {
        err -= dy;
        ix0 += sx;
      }
      if (e2 < dx) {
        err += dx;
        iy0 += sy;
      }
    }

    const cleaned = pixelPerfect ? cleanupPixelPerfectPath(pts) : pts;
    for (const [px, py] of cleaned) this.set(px, py, color);
  }

  /**
   * Stamp an ASCII sprite block onto this grid using a character-to-color map.
   * Characters '.', ' ', or unmapped chars are skipped (transparent).
   */
  blitRows(rows, paletteMap, ox = 0, oy = 0) {
    for (let y = 0; y < rows.length; y++) {
      const row = rows[y];
      for (let x = 0; x < row.length; x++) {
        const ch = row[x];
        if (ch === '.' || ch === ' ') continue;
        const c = paletteMap[ch];
        if (c) this.set(ox + x, oy + y, c);
      }
    }
  }

  /**
   * Composite another PixelGrid onto this grid at (ox, oy).
   */
  blit(src, ox = 0, oy = 0, opts = {}) {
    const flipX = Boolean(opts.flipX);
    const flipY = Boolean(opts.flipY);
    const tint = opts.tint ? toPacked(opts.tint) : 0;
    const alpha = opts.alpha ?? 1;
    for (let sy = 0; sy < src.h; sy++) {
      for (let sx = 0; sx < src.w; sx++) {
        let p = src.data[sy * src.w + sx];
        if ((p & 255) === 0) continue;
        if (tint) {
          const [r, g, b, a] = unpackRGBA(p);
          const [tr, tg, tb] = unpackRGBA(tint);
          p = packRGBA(
            Math.round((r * tr) / 255),
            Math.round((g * tg) / 255),
            Math.round((b * tb) / 255),
            Math.round(a * alpha)
          );
        } else if (alpha < 1) {
          const [r, g, b, a] = unpackRGBA(p);
          p = packRGBA(r, g, b, Math.round(a * alpha));
        }
        const tx = ox + (flipX ? src.w - 1 - sx : sx);
        const ty = oy + (flipY ? src.h - 1 - sy : sy);
        this.set(tx, ty, p, false);
      }
    }
  }

  /**
   * Compute opaque bounding box or null if grid is completely transparent.
   */
  bounds() {
    let minX = this.w;
    let minY = this.h;
    let maxX = -1;
    let maxY = -1;
    for (let y = 0; y < this.h; y++) {
      for (let x = 0; x < this.w; x++) {
        if ((this.data[y * this.w + x] & 255) > 0) {
          if (x < minX) minX = x;
          if (y < minY) minY = y;
          if (x > maxX) maxX = x;
          if (y > maxY) maxY = y;
        }
      }
    }
    if (maxX < minX) return null;
    return { x: minX, y: minY, w: maxX - minX + 1, h: maxY - minY + 1, maxX, maxY };
  }

  /**
   * Apply selective dark-tinted outer outline around all opaque pixels.
   * When color is null/"auto", each outline pixel derives a cool darker tone
   * from its brightest/closest opaque cardinal neighbor (never pure black).
   */
  applyOutline(color = 'auto', opts = {}) {
    const mode = opts.mode || '4'; // '4' cardinal (cleanest for 16-bit), '8' full
    const keepMargin = Boolean(opts.keepMargin);
    const additions = [];
    const fixedColor = color && color !== 'auto' ? toPacked(color) : 0;

    // Cohesive modern 16-bit selective inks: deep cool indigo-plum for shadow edges,
    // slightly lifted slate-plum for sunlit top-left edges (keeps total palette tight!).
    const inkDeep = toPacked('#1f192b');
    const inkWarm = toPacked('#2b1c26');
    const inkLit = toPacked('#38304a');

    const dirs =
      mode === '8'
        ? [
            [0, -1],
            [-1, 0],
            [1, 0],
            [0, 1],
            [-1, -1],
            [1, -1],
            [-1, 1],
            [1, 1],
          ]
        : [
            [0, -1],
            [-1, 0],
            [1, 0],
            [0, 1],
          ];

    for (let y = 0; y < this.h; y++) {
      for (let x = 0; x < this.w; x++) {
        if (keepMargin && (x === 0 || y === 0 || x === this.w - 1 || y === this.h - 1)) continue;
        if (this.isOpaque(x, y)) continue;
        let sample = 0;
        let bestLum = -1;
        let hit = false;
        for (const [dx, dy] of dirs) {
          const np = this.get(x + dx, y + dy);
          if ((np & 255) > 0) {
            hit = true;
            const nl = luminance(np);
            if (sample === 0 || (dy === -1 ? nl > bestLum : nl < bestLum)) {
              sample = np;
              bestLum = nl;
            }
          }
        }
        if (!hit) continue;
        if (fixedColor) {
          additions.push([x, y, fixedColor]);
        } else {
          // Pick cohesive ink based on light direction and neighbor warmth
          const isTopLeftRim =
            (this.isOpaque(x + 1, y) || this.isOpaque(x, y + 1)) &&
            !this.isOpaque(x - 1, y) &&
            !this.isOpaque(x, y - 1);
          const sr = (sample >>> 24) & 255;
          const sb = (sample >>> 8) & 255;
          const isWarm = sr > sb + 28;
          const ink = isTopLeftRim && bestLum > 0.36 ? inkLit : isWarm ? inkWarm : inkDeep;
          additions.push([x, y, ink]);
        }
      }
    }

    for (const [x, y, p] of additions) {
      this.set(x, y, p, true);
    }
    return this;
  }

  /**
   * Apply directional top-left key-light shading across a filled shape using a ramp.
   * Respects cluster continuity by quantizing lighting bands cleanly (no speckle noise).
   * @param {string[]} ramp darkest -> brightest
   * @param {object} [opts]
   * @param {boolean} [opts.dither=false]
   * @param {number} [opts.ditherAmount=0.14]
   * @param {number} [opts.lightX=-0.7]
   * @param {number} [opts.lightY=-0.7]
   */
  applyFormShade(ramp, opts = {}) {
    const b = this.bounds();
    if (!b || !ramp || ramp.length < 2) return this;
    const lx = opts.lightX ?? -0.7;
    const ly = opts.lightY ?? -0.7;
    const useDither = Boolean(opts.dither);
    const ditherAmount = opts.ditherAmount ?? 0.14;
    const cx = b.x + (b.w - 1) / 2;
    const cy = b.y + (b.h - 1) / 2;
    const rx = Math.max(1, b.w / 2);
    const ry = Math.max(1, b.h / 2);

    const out = this.data.slice();
    for (let y = b.y; y <= b.maxY; y++) {
      for (let x = b.x; x <= b.maxX; x++) {
        if ((this.data[y * this.w + x] & 255) === 0) continue;
        const nx = (x - cx) / rx;
        const ny = (y - cy) / ry;
        const nz = Math.sqrt(Math.max(0.05, 1 - Math.min(0.95, nx * nx + ny * ny)));
        const dot = (nx * lx + ny * ly + nz * 0.65) / 1.45;
        let t = clamp(dot * 0.85 + 0.34, 0, 1);

        // Edge highlight boost on top/left inner boundary
        if (!this.isOpaque(x - 1, y) || !this.isOpaque(x, y - 1)) t = clamp(t + 0.18, 0, 1);
        // Bottom/right inner ambient occlusion
        if (!this.isOpaque(x + 1, y) || !this.isOpaque(x, y + 1)) t = clamp(t - 0.16, 0, 1);

        if (useDither) {
          t = clamp(t + (bayerThreshold(x, y) - 0.5) * ditherAmount, 0, 1);
        }
        const ri = Math.min(ramp.length - 1, Math.floor(t * ramp.length));
        out[y * this.w + x] = toPacked(ramp[ri]);
      }
    }
    this.data = out;
    return this;
  }

  /**
   * Place a subtle translucent dark-violet ground shadow ellipse below the sprite's footline.
   */
  applyGroundShadow(opts = {}) {
    const b = this.bounds();
    if (!b) return this;
    const color = opts.color ?? '#241d36';
    const alpha = opts.alpha ?? 0.34;
    const [r, g, bl] = parseColor(color) ?? [36, 29, 54];
    const shadowPacked = packRGBA(r, g, bl, Math.round(alpha * 255));
    const sy = Math.min(this.h - 1, b.maxY);
    const cx = b.x + (b.w - 1) / 2;
    const rx = Math.max(2, Math.round(b.w * 0.42));
    for (let x = Math.floor(cx - rx); x <= Math.ceil(cx + rx); x++) {
      if (this.inBounds(x, sy) && !this.isOpaque(x, sy)) {
        this.set(x, sy, shadowPacked, true);
      }
    }
    return this;
  }

  /**
   * Recolor pixels matching exact hex entries from a map.
   */
  recolor(colorMap) {
    if (!colorMap) return this;
    const lookup = new Map();
    for (const [from, to] of Object.entries(colorMap)) {
      const fp = toPacked(from);
      const tp = toPacked(to);
      if (fp) lookup.set(fp, tp);
    }
    for (let i = 0; i < this.data.length; i++) {
      const p = this.data[i];
      if (lookup.has(p)) this.data[i] = lookup.get(p);
    }
    return this;
  }

  /**
   * Extract a rectangular sub-grid.
   */
  crop(x, y, w, h) {
    const out = new PixelGrid(w, h);
    for (let py = 0; py < h; py++) {
      for (let px = 0; px < w; px++) {
        out.set(px, py, this.get(x + px, y + py), true);
      }
    }
    return out;
  }

  /**
   * Return unique opaque hex colors used, sorted by luminance ascending.
   */
  uniqueColors() {
    const set = new Set();
    for (let i = 0; i < this.data.length; i++) {
      const p = this.data[i];
      if ((p & 255) > 0) set.add(toHex(p));
    }
    return Array.from(set).sort((a, b) => luminance(a) - luminance(b));
  }

  /**
   * Color histogram: Map<hex, count>.
   */
  colorCounts() {
    const map = new Map();
    for (let i = 0; i < this.data.length; i++) {
      const p = this.data[i];
      if ((p & 255) === 0) continue;
      const h = toHex(p);
      map.set(h, (map.get(h) || 0) + 1);
    }
    return map;
  }

  /**
   * Nearest-neighbor integer scale into a new PixelGrid.
   */
  scale(factor) {
    const f = Math.max(1, Math.round(factor));
    if (f === 1) return this.clone();
    const out = new PixelGrid(this.w * f, this.h * f);
    for (let y = 0; y < this.h; y++) {
      for (let x = 0; x < this.w; x++) {
        const p = this.data[y * this.w + x];
        if ((p & 255) === 0) continue;
        for (let dy = 0; dy < f; dy++) {
          const rowOff = (y * f + dy) * out.w + x * f;
          for (let dx = 0; dx < f; dx++) out.data[rowOff + dx] = p;
        }
      }
    }
    return out;
  }

  /**
   * Export raw RGBA Uint8ClampedArray (width * height * 4) for browser Canvas or Node PNG encoder.
   */
  toRGBA() {
    const out = new Uint8ClampedArray(this.w * this.h * 4);
    for (let i = 0; i < this.data.length; i++) {
      const p = this.data[i];
      const o = i * 4;
      out[o] = (p >>> 24) & 255;
      out[o + 1] = (p >>> 16) & 255;
      out[o + 2] = (p >>> 8) & 255;
      out[o + 3] = p & 255;
    }
    return out;
  }

  /**
   * Create a PixelGrid from raw RGBA bytes.
   */
  static fromRGBA(width, height, rgba) {
    const g = new PixelGrid(width, height);
    for (let i = 0; i < g.data.length; i++) {
      const o = i * 4;
      const a = rgba[o + 3];
      if (a > 0) g.data[i] = packRGBA(rgba[o], rgba[o + 1], rgba[o + 2], a);
    }
    return g;
  }

  /**
   * Composite this grid onto a checkerboard backdrop (useful for CLI preview.png).
   */
  toCheckerPreview(scaleFactor = 4, dark = true) {
    const scaled = this.scale(scaleFactor);
    const out = new PixelGrid(scaled.w, scaled.h);
    const tile = Math.max(4, Math.min(16, scaleFactor * 2));
    const c1 = toPacked(dark ? '#1c202a' : '#d7dce6');
    const c2 = toPacked(dark ? '#252a38' : '#c0c7d6');
    for (let y = 0; y < out.h; y++) {
      for (let x = 0; x < out.w; x++) {
        out.data[y * out.w + x] = ((Math.floor(x / tile) + Math.floor(y / tile)) & 1) === 0 ? c1 : c2;
      }
    }
    out.blit(scaled, 0, 0);
    return out;
  }
}

/**
 * Remove L-shaped "double" corners along a 1px rasterized stroke path.
 */
export function cleanupPixelPerfectPath(points) {
  if (points.length <= 2) return points;
  const out = [];
  for (let i = 0; i < points.length; i++) {
    const curr = points[i];
    const prev = out[out.length - 1];
    const next = points[i + 1];
    if (prev && next) {
      const dx1 = Math.abs(curr[0] - prev[0]);
      const dy1 = Math.abs(curr[1] - prev[1]);
      const dx2 = Math.abs(next[0] - curr[0]);
      const dy2 = Math.abs(next[1] - curr[1]);
      const isLCorner =
        ((dx1 === 1 && dy1 === 0 && dx2 === 0 && dy2 === 1) ||
          (dx1 === 0 && dy1 === 1 && dx2 === 1 && dy2 === 0)) &&
        Math.abs(next[0] - prev[0]) === 1 &&
        Math.abs(next[1] - prev[1]) === 1;
      if (isLCorner) continue;
    }
    out.push(curr);
  }
  return out;
}

/**
 * Pack an array of equal-sized PixelGrid frames into a single horizontal sprite sheet.
 */
export function packHorizontalAtlas(frames) {
  if (!frames.length) return new PixelGrid(1, 1);
  const w = frames[0].w;
  const h = frames[0].h;
  const atlas = new PixelGrid(w * frames.length, h);
  for (let i = 0; i < frames.length; i++) {
    atlas.blit(frames[i], i * w, 0);
  }
  return atlas;
}

/**
 * Slice a horizontal/grid sprite sheet into individual PixelGrid frames.
 */
export function sliceSheet(sheet, cellW, cellH) {
  const cols = Math.floor(sheet.w / cellW);
  const rows = Math.floor(sheet.h / cellH);
  const out = [];
  for (let r = 0; r < rows; r++) {
    for (let c = 0; c < cols; c++) {
      out.push(sheet.crop(c * cellW, r * cellH, cellW, cellH));
    }
  }
  return out;
}
