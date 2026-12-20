// lib/godot-tools.mjs — Generic GDScript aspect-ratio auditor (--check-gd) and composite scene/scale preview (--preview-scene / --preview-map).
import fs from 'fs';
import path from 'path';
import { decodePNG, encodePNG, drawDigits } from './png.mjs';
import { __cliScaleNearest } from './export.mjs';

export const PREVIEW_THEMES = {
  studio: {
    label: 'Studio / 1m Grid',
    sky: [34, 39, 52],
    horizon: [44, 51, 68],
    ground: [52, 58, 72],
    groundAlt: [46, 52, 66],
    accent: [92, 225, 230],
    grid: [82, 92, 112],
    shadow: [14, 16, 24],
    ruler: [232, 224, 200]
  },
  grass: {
    label: 'Meadow / Grass',
    sky: [47, 100, 116],
    horizon: [74, 135, 144],
    ground: [91, 103, 72],
    groundAlt: [64, 76, 58],
    accent: [118, 130, 91],
    grid: [70, 82, 56],
    shadow: [25, 19, 36],
    ruler: [242, 224, 180]
  },
  desert: {
    label: 'Sand / Desert',
    sky: [112, 146, 178],
    horizon: [198, 164, 120],
    ground: [196, 156, 104],
    groundAlt: [176, 136, 88],
    accent: [148, 108, 68],
    grid: [158, 122, 78],
    shadow: [62, 42, 32],
    ruler: [255, 244, 214]
  },
  dungeon: {
    label: 'Stone / Dungeon',
    sky: [26, 24, 36],
    horizon: [42, 38, 56],
    ground: [62, 58, 74],
    groundAlt: [48, 44, 60],
    accent: [104, 96, 128],
    grid: [38, 34, 48],
    shadow: [12, 10, 18],
    ruler: [224, 214, 240]
  },
  water: {
    label: 'Ocean / Water',
    sky: [28, 74, 102],
    horizon: [42, 108, 132],
    ground: [34, 88, 112],
    groundAlt: [26, 70, 92],
    accent: [98, 178, 190],
    grid: [48, 108, 132],
    shadow: [14, 32, 48],
    ruler: [222, 246, 250]
  }
};

export function findGodotRoot(startDir) {
  let dir = path.resolve(startDir);
  while (true) {
    if (fs.existsSync(path.join(dir, 'project.godot'))) return dir;
    const parent = path.dirname(dir);
    if (parent === dir) return null;
    dir = parent;
  }
}

export function checkGdAspectRatios(gdPath, baseDir, bad, warn) {
  if (!fs.existsSync(gdPath)) { bad(`Không tìm thấy file GDScript: ${gdPath}`); return; }
  const text = fs.readFileSync(gdPath, 'utf8');
  const lines = text.split('\n');
  const root = findGodotRoot(path.dirname(gdPath)) || path.resolve(baseDir, '..');
  const constDirs = {};
  for (const l of lines) {
    const cm = /const\s+(\w+)\s*:=\s*"(res:\/\/[^"]+)"/.exec(l);
    if (cm) constDirs[cm[1]] = cm[2];
  }
  const varPaths = {};
  for (const l of lines) {
    const vm1 = /var\s+(\w+)\s*:=\s*(\w+)\s*\+\s*"([^"]+\.png)"/.exec(l);
    if (vm1 && constDirs[vm1[2]]) varPaths[vm1[1]] = constDirs[vm1[2]] + vm1[3];
    const vm2 = /var\s+(\w+)\s*:=\s*"(res:\/\/[^"]+\.png)"/.exec(l);
    if (vm2) varPaths[vm2[1]] = vm2[2];
  }
  let checked = 0, issues = 0;
  let funcStart = 0;
  for (let i = 0; i < lines.length; i++) {
    const l = lines[i];
    if (/^func\s+/.test(l)) funcStart = i;
    const vecM = /Vector2\(\s*([\d.]+)\s*,\s*([\d.]+)\s*\)/.exec(l);
    if (!vecM) continue;
    let resPng = null;
    const litM = /(\w+)\s*\+\s*"([^"]+\.png)"/.exec(l);
    if (litM && constDirs[litM[1]]) resPng = constDirs[litM[1]] + litM[2];
    if (!resPng) {
      const litM2 = /"(res:\/\/[^"]+\.png)"/.exec(l);
      if (litM2) resPng = litM2[1];
    }
    if (!resPng && /prop_?billboard\.create|create_from_texture/i.test([lines[i - 3] || '', lines[i - 2] || '', lines[i - 1] || '', l].join(' '))) {
      const callCtx = [lines[i - 3] || '', lines[i - 2] || '', lines[i - 1] || '', l].join(' ');
      for (const [vn, rp] of Object.entries(varPaths)) {
        if (new RegExp('\\b' + vn + '\\b').test(callCtx)) { resPng = rp; break; }
      }
      if (!resPng) {
        for (let k = i - 1; k >= funcStart; k--) {
          for (const [vn, rp] of Object.entries(varPaths)) {
            if (lines[k].includes('var ' + vn)) { resPng = rp; break; }
          }
          if (resPng) break;
        }
      }
    }
    if (!resPng) continue;
    const abs = path.join(root, resPng.replace(/^res:\/\//, ''));
    if (!fs.existsSync(abs)) continue;
    const b = fs.readFileSync(abs);
    if (b.length < 24 || b[0] !== 137) continue;
    const pw = b.readUInt32BE(16), ph = b.readUInt32BE(20);
    const qw = parseFloat(vecM[1]), qh = parseFloat(vecM[2]);
    if (qh <= 0 || ph <= 0) continue;
    const imgR = pw / ph, quadR = qw / qh;
    const drift = Math.abs(quadR - imgR) / imgR;
    checked++;
    if (drift > 0.05) {
      issues++;
      const sugH = +(qw / imgR).toFixed(2);
      const sugW = +(qh * imgR).toFixed(2);
      warn(`${path.basename(gdPath)}:${i + 1}: ${path.basename(abs)} (${pw}×${ph}, tỉ lệ ${imgR.toFixed(3)}) đang đặt Vector2(${qw}, ${qh}) (tỉ lệ ${quadR.toFixed(3)}, lệch ${(drift * 100).toFixed(1)}%) — gợi ý Vector2(${qw}, ${sugH}) hoặc Vector2(${sugW}, ${qh})`);
    }
  }
  console.log(`ASPECT Đã kiểm tra ${checked} lời gọi billboard/PNG trong ${path.basename(gdPath)} (${issues} lệch tỉ lệ >5%).`);
}

function hasMapAssets(dir) {
  if (!dir || !fs.existsSync(dir)) return false;
  try {
    if (!fs.statSync(dir).isDirectory()) return false;
    const tiles = path.join(dir, 'assets', 'tiles_25d');
    const props = path.join(dir, 'assets', 'props_25d');
    if (fs.existsSync(tiles) || fs.existsSync(props)) return true;
    const entries = fs.readdirSync(dir);
    return entries.some(e => /\.png$/i.test(e));
  } catch { return false; }
}

function discoverChildMapDirs(parent) {
  if (!parent || !fs.existsSync(parent)) return [];
  try {
    if (!fs.statSync(parent).isDirectory()) return [];
    return fs.readdirSync(parent)
      .map(name => path.join(parent, name))
      .filter(d => hasMapAssets(d))
      .sort();
  } catch { return []; }
}

export function findDefaultMapDir(mapDirArg, baseDir, configMapDir) {
  if (mapDirArg) return fs.existsSync(mapDirArg) && fs.statSync(mapDirArg).isDirectory() ? mapDirArg : null;
  if (configMapDir) {
    const resolved = path.resolve(configMapDir);
    if (fs.existsSync(resolved) && fs.statSync(resolved).isDirectory()) return resolved;
  }
  const searchRoots = [
    path.resolve(baseDir, '..'),
    process.cwd()
  ];
  const mapParents = [];
  for (const r of searchRoots) {
    mapParents.push(
      path.join(r, 'module', 'maps'),
      path.join(r, 'maps'),
      path.join(r, 'assets', 'maps')
    );
  }
  for (const mp of mapParents) {
    const found = discoverChildMapDirs(mp);
    if (found.length) return found[0];
  }
  return null;
}

function blitTiled(dst, dW, dH, src, x0, y0, w, h) {
  const sx0 = Math.max(0, Math.floor(x0)), sy0 = Math.max(0, Math.floor(y0));
  const sx1 = Math.min(dW, Math.ceil(x0 + w)), sy1 = Math.min(dH, Math.ceil(y0 + h));
  for (let y = sy0; y < sy1; y++) {
    const ty = ((y - Math.floor(y0)) % src.height + src.height) % src.height;
    for (let x = sx0; x < sx1; x++) {
      const tx = ((x - Math.floor(x0)) % src.width + src.width) % src.width;
      const si = (ty * src.width + tx) * 4;
      const a = src.data[si + 3] / 255;
      if (a <= 0) continue;
      const di = (y * dW + x) * 4;
      dst[di] = Math.round(src.data[si] * a + dst[di] * (1 - a));
      dst[di + 1] = Math.round(src.data[si + 1] * a + dst[di + 1] * (1 - a));
      dst[di + 2] = Math.round(src.data[si + 2] * a + dst[di + 2] * (1 - a));
      dst[di + 3] = 255;
    }
  }
}

function fillRectAlpha(dst, dW, dH, x0, y0, w, h, rgb, alpha) {
  const sx0 = Math.max(0, Math.floor(x0)), sy0 = Math.max(0, Math.floor(y0));
  const sx1 = Math.min(dW, Math.ceil(x0 + w)), sy1 = Math.min(dH, Math.ceil(y0 + h));
  for (let y = sy0; y < sy1; y++) {
    for (let x = sx0; x < sx1; x++) {
      const di = (y * dW + x) * 4;
      dst[di] = Math.round(rgb[0] * alpha + dst[di] * (1 - alpha));
      dst[di + 1] = Math.round(rgb[1] * alpha + dst[di + 1] * (1 - alpha));
      dst[di + 2] = Math.round(rgb[2] * alpha + dst[di + 2] * (1 - alpha));
      dst[di + 3] = 255;
    }
  }
}

function strokeRectAlpha(dst, dW, dH, x0, y0, w, h, rgb, alpha) {
  fillRectAlpha(dst, dW, dH, x0, y0, w, 1, rgb, alpha);
  fillRectAlpha(dst, dW, dH, x0, y0 + h - 1, w, 1, rgb, alpha);
  fillRectAlpha(dst, dW, dH, x0, y0, 1, h, rgb, alpha);
  fillRectAlpha(dst, dW, dH, x0 + w - 1, y0, 1, h, rgb, alpha);
}

function fillEllipseAlpha(dst, dW, dH, cx, cy, rx, ry, rgb, alpha) {
  const sx0 = Math.max(0, Math.floor(cx - rx)), sy0 = Math.max(0, Math.floor(cy - ry));
  const sx1 = Math.min(dW - 1, Math.ceil(cx + rx)), sy1 = Math.min(dH - 1, Math.ceil(cy + ry));
  for (let y = sy0; y <= sy1; y++) {
    const dy = (y - cy) / ry;
    for (let x = sx0; x <= sx1; x++) {
      const dx = (x - cx) / rx;
      if (dx * dx + dy * dy <= 1) {
        const di = (y * dW + x) * 4;
        dst[di] = Math.round(rgb[0] * alpha + dst[di] * (1 - alpha));
        dst[di + 1] = Math.round(rgb[1] * alpha + dst[di + 1] * (1 - alpha));
        dst[di + 2] = Math.round(rgb[2] * alpha + dst[di + 2] * (1 - alpha));
        dst[di + 3] = 255;
      }
    }
  }
}

function blitSpriteScaled(dst, dW, dH, img, footX, footY, targetW, targetH) {
  const dw = Math.max(1, Math.round(targetW)), dh = Math.max(1, Math.round(targetH));
  const ox = Math.round(footX - dw / 2), oy = Math.round(footY - dh);
  for (let y = 0; y < dh; y++) {
    const dy = oy + y;
    if (dy < 0 || dy >= dH) continue;
    const sy = Math.min(img.height - 1, Math.floor(y * img.height / dh));
    for (let x = 0; x < dw; x++) {
      const dx = ox + x;
      if (dx < 0 || dx >= dW) continue;
      const sx = Math.min(img.width - 1, Math.floor(x * img.width / dw));
      const si = (sy * img.width + sx) * 4;
      const a = img.data[si + 3] / 255;
      if (a <= 0.1) continue;
      const di = (dy * dW + dx) * 4;
      dst[di] = Math.round(img.data[si] * a + dst[di] * (1 - a));
      dst[di + 1] = Math.round(img.data[si + 1] * a + dst[di + 1] * (1 - a));
      dst[di + 2] = Math.round(img.data[si + 2] * a + dst[di + 2] * (1 - a));
      dst[di + 3] = 255;
    }
  }
}

function cropPNG(img, sx, sy, sw, sh) {
  const out = new Uint8Array(sw * sh * 4);
  for (let y = 0; y < sh; y++) {
    for (let x = 0; x < sw; x++) {
      const si = ((sy + y) * img.width + (sx + x)) * 4;
      const di = (y * sw + x) * 4;
      if (sx + x < img.width && sy + y < img.height) {
        out[di] = img.data[si]; out[di + 1] = img.data[si + 1]; out[di + 2] = img.data[si + 2]; out[di + 3] = img.data[si + 3];
      }
    }
  }
  return { width: sw, height: sh, data: out };
}

function readMetaPpu(assetPath, fallback) {
  const candidates = [
    assetPath.replace(/\.png$/i, '.asset.json'),
    assetPath.replace(/\.png$/i, '.json')
  ];
  for (const cp of candidates) {
    if (!fs.existsSync(cp)) continue;
    try {
      const j = JSON.parse(fs.readFileSync(cp, 'utf8'));
      const ppu = Number(j.world?.pixelsPerUnit || j.designSpec?.ppu || j.ppu);
      if (ppu > 0) return ppu;
    } catch { /* ignore invalid sidecar */ }
  }
  return fallback;
}

export function writeScenePreviewPNG(mapDir, outPath, extraJobs, opts = {}) {
  const W = 640, H = 360, PPU = Math.max(12, Math.min(64, Number(opts.ppu) || 28));
  const themeKey = opts.theme && PREVIEW_THEMES[opts.theme] ? opts.theme : (mapDir ? 'grass' : 'studio');
  const th = PREVIEW_THEMES[themeKey];
  const buf = new Uint8Array(W * H * 4);
  const horizonY = 112;

  // Backdrop gradient-like bands + 1m ground grid
  fillRectAlpha(buf, W, H, 0, 0, W, horizonY, th.sky, 1);
  fillRectAlpha(buf, W, H, 0, horizonY - 12, W, 12, th.horizon, 0.7);
  fillRectAlpha(buf, W, H, 0, horizonY, W, H - horizonY, th.ground, 1);
  for (let y = horizonY; y < H; y += PPU) {
    for (let x = 0; x < W; x += PPU) {
      if (((x / PPU) + (y / PPU)) % 2 === 0) fillRectAlpha(buf, W, H, x, y, PPU, PPU, th.groundAlt, 0.35);
    }
  }
  fillRectAlpha(buf, W, H, 0, horizonY - 2, W, 4, th.shadow, 0.38);

  const loadPng = p => p && fs.existsSync(p) ? decodePNG(fs.readFileSync(p)) : null;

  // Optional auto-discovered map folder tiles & props (zero game-specific filenames hardcoded)
  const items = [];
  if (mapDir && fs.existsSync(mapDir)) {
    const tilesDir = path.join(mapDir, 'assets', 'tiles_25d');
    const propsDir = path.join(mapDir, 'assets', 'props_25d');
    const ground = loadPng(path.join(tilesDir, 'ground.png'));
    const water = loadPng(path.join(tilesDir, 'water.png'));
    const wood = loadPng(path.join(tilesDir, 'wood.png'));
    if (ground) blitTiled(buf, W, H, ground, 0, horizonY, W, H - horizonY);
    if (water) blitTiled(buf, W, H, water, 0, 0, W, horizonY);
    if (wood) blitTiled(buf, W, H, wood, 268, 72, 68, 66);

    if (fs.existsSync(propsDir) && fs.statSync(propsDir).isDirectory()) {
      const propFiles = fs.readdirSync(propsDir).filter(f => /\.png$/i.test(f)).sort().slice(0, 12);
      propFiles.forEach((f, idx) => {
        const full = path.join(propsDir, f);
        const img = loadPng(full);
        if (!img) return;
        const pPpu = readMetaPpu(full, 32);
        const dw = (img.width / pPpu) * PPU;
        const dh = (img.height / pPpu) * PPU;
        const col = idx % 4, row = Math.floor(idx / 4);
        const px = 84 + col * 118 + (row % 2) * 24;
        const py = 186 + row * 62;
        items.push({ img, x: px, y: py, dw, dh, shadowRx: dw * 0.34, label: f.replace(/\.png$/i, '') });
      });
    }
  }

  // Subtle 1m metric grid on top of ground for universal scale inspection
  for (let x = 0; x < W; x += PPU) fillRectAlpha(buf, W, H, x, horizonY, 1, H - horizonY, th.grid, 0.28);
  for (let y = horizonY; y < H; y += PPU) fillRectAlpha(buf, W, H, 0, y, W, 1, th.grid, 0.28);

  // Universal scale reference silhouettes (1.0m block, 1.7m character, 3.0m tree/wall, 4.5m structure)
  const baseLineY = 278;
  const refs = [
    { x: 76, wm: 1.0, hm: 1.0, rgb: [120, 148, 168], label: '1.0M' },
    { x: 146, wm: 0.9, hm: 1.7, rgb: [220, 196, 146], label: '1.7M' },
    { x: 540, wm: 2.8, hm: 3.0, rgb: [82, 138, 108], label: '3.0M' }
  ];
  for (const r of refs) {
    const rw = Math.round(r.wm * PPU), rh = Math.round(r.hm * PPU);
    const rx = Math.round(r.x - rw / 2), ry = Math.round(baseLineY - rh);
    fillEllipseAlpha(buf, W, H, r.x, baseLineY - 1, rw * 0.45, 5, th.shadow, 0.28);
    fillRectAlpha(buf, W, H, rx, ry, rw, rh, r.rgb, 0.38);
    strokeRectAlpha(buf, W, H, rx, ry, rw, rh, r.rgb, 0.85);
    drawDigits(buf, W, H, r.label, rx + 2, Math.max(horizonY + 4, ry - 9), th.ruler);
  }

  // Optional user-supplied reference sprite (--ref-sprite path.png)
  if (opts.refSprite && fs.existsSync(opts.refSprite)) {
    const refImg = loadPng(opts.refSprite);
    if (refImg) {
      const refPpu = readMetaPpu(opts.refSprite, 32);
      const crop = refImg.width > 256 && refImg.height > 256 ? cropPNG(refImg, 0, 0, Math.min(128, refImg.width), Math.min(160, refImg.height)) : refImg;
      const dw = (crop.width / refPpu) * PPU;
      const dh = (crop.height / refPpu) * PPU;
      items.push({ img: crop, x: 222, y: baseLineY, dw, dh, shadowRx: dw * 0.36, label: 'ref' });
    }
  }

  // Active sprite jobs being previewed
  if (extraJobs && extraJobs.length) {
    const startX = 320 - Math.max(0, extraJobs.length - 1) * 44;
    extraJobs.forEach((job, idx) => {
      const ppuJ = Number(job.J.designSpec?.ppu || job.J.ppu) || 32;
      const dw = (job.W / ppuJ) * PPU, dh = (job.H / ppuJ) * PPU;
      items.push({
        img: { width: job.W, height: job.H, data: job.frames[0] },
        x: startX + idx * 88,
        y: baseLineY,
        dw, dh,
        shadowRx: dw * 0.36,
        highlight: true,
        label: job.J.name || path.basename(job.file, '.json')
      });
    });
  }

  items.sort((a, b) => a.y - b.y);
  for (const it of items) {
    if (it.shadowRx > 0) fillEllipseAlpha(buf, W, H, it.x, it.y - 2, it.shadowRx, Math.max(4, it.shadowRx * 0.28), th.shadow, 0.32);
    blitSpriteScaled(buf, W, H, it.img, it.x, it.y, it.dw, it.dh);
    if (it.highlight) {
      const dw = Math.max(1, Math.round(it.dw)), dh = Math.max(1, Math.round(it.dh));
      strokeRectAlpha(buf, W, H, Math.round(it.x - dw / 2), Math.round(it.y - dh), dw, dh, th.accent, 0.9);
    }
  }

  // Ground baseline & banner
  fillRectAlpha(buf, W, H, 0, baseLineY, W, 1, th.accent, 0.45);
  fillRectAlpha(buf, W, H, 6, 6, 268, 14, th.shadow, 0.72);
  drawDigits(buf, W, H, `SCENE SCALE ${themeKey.toUpperCase()} 1M=${PPU}PX`, 10, 10, th.ruler);

  const out2x = __cliScaleNearest(buf, W, H, 2);
  fs.mkdirSync(path.dirname(path.resolve(outPath)), { recursive: true });
  fs.writeFileSync(outPath, encodePNG(out2x, W * 2, H * 2));
  const srcNote = mapDir ? `map=${path.basename(mapDir)}` : `theme=${themeKey}`;
  console.log(`PREVIEW Đã ghép cảnh composite ${W * 2}×${H * 2}px (${srcNote}, ${items.length} sprite đúng tỉ lệ): ${outPath}`);
}

// Backwards-compatible alias
export const writeMapPreviewPNG = writeScenePreviewPNG;
