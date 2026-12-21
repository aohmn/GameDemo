// lib/compositor.mjs — Pure-JS RGBA frame compositor (nearest-neighbor pixel crisp).
// Supports: panel/rect, sprite, rig, image, text, terminal, ascii_reveal, diff_split,
// lint_overlay, progress, parallax, tilemap, particles, damage_text/floating_text, hud,
// hit-flash, camera.follow, transitions, and EN-default bilingual captions (en/vi/both).
import { hexToRgb, resolveLocalizedText } from './schema.mjs';
import { evalTrack, easeValue, clamp01 } from './easing.mjs';
import { drawText, measureText } from './font.mjs';
import { pickSpriteFrame } from './sprite-bridge.mjs';

export function fillBuffer(buf, col) {
  const r = col[0], g = col[1], b = col[2], a = col[3] ?? 255;
  for (let i = 0; i < buf.length; i += 4) {
    buf[i] = r; buf[i + 1] = g; buf[i + 2] = b; buf[i + 3] = a;
  }
}

export function drawRect(buf, cw, ch, x, y, w, h, col, alpha = 1) {
  const x0 = Math.max(0, Math.floor(x));
  const y0 = Math.max(0, Math.floor(y));
  const x1 = Math.min(cw, Math.floor(x + w));
  const y1 = Math.min(ch, Math.floor(y + h));
  const sa = clamp01(alpha * ((col[3] ?? 255) / 255));
  if (sa <= 0 || x1 <= x0 || y1 <= y0) return;
  const r = col[0], g = col[1], b = col[2], inv = 1 - sa;
  for (let py = y0; py < y1; py++) {
    let o = (py * cw + x0) * 4;
    for (let px = x0; px < x1; px++) {
      buf[o] = Math.round(r * sa + buf[o] * inv);
      buf[o + 1] = Math.round(g * sa + buf[o + 1] * inv);
      buf[o + 2] = Math.round(b * sa + buf[o + 2] * inv);
      buf[o + 3] = 255;
      o += 4;
    }
  }
}

export function drawBorder(buf, cw, ch, x, y, w, h, thickness, col, alpha = 1) {
  const t = Math.max(1, Math.round(thickness));
  drawRect(buf, cw, ch, x, y, w, t, col, alpha);
  drawRect(buf, cw, ch, x, y + h - t, w, t, col, alpha);
  drawRect(buf, cw, ch, x, y + t, t, h - t * 2, col, alpha);
  drawRect(buf, cw, ch, x + w - t, y + t, t, h - t * 2, col, alpha);
}

function drawEllipse(buf, cw, ch, cx, cy, rx, ry, col, alpha = 1) {
  const x0 = Math.max(0, Math.floor(cx - rx));
  const y0 = Math.max(0, Math.floor(cy - ry));
  const x1 = Math.min(cw - 1, Math.ceil(cx + rx));
  const y1 = Math.min(ch - 1, Math.ceil(cy + ry));
  const sa = clamp01(alpha), inv = 1 - sa;
  for (let py = y0; py <= y1; py++) {
    const ny = (py + 0.5 - cy) / Math.max(1, ry);
    for (let px = x0; px <= x1; px++) {
      const nx = (px + 0.5 - cx) / Math.max(1, rx);
      if (nx * nx + ny * ny <= 1) {
        const o = (py * cw + px) * 4;
        buf[o] = Math.round(col[0] * sa + buf[o] * inv);
        buf[o + 1] = Math.round(col[1] * sa + buf[o + 1] * inv);
        buf[o + 2] = Math.round(col[2] * sa + buf[o + 2] * inv);
        buf[o + 3] = 255;
      }
    }
  }
}

export function blitNearest(dst, dw, dh, src, sw, sh, dx, dy, scaleX, scaleY, alpha = 1, flipX = false, flash = 0, flashCol = [255, 255, 255]) {
  if (alpha <= 0 || scaleX <= 0 || scaleY <= 0) return;
  const outW = Math.round(sw * scaleX);
  const outH = Math.round(sh * scaleY);
  const x0 = Math.max(0, Math.floor(dx));
  const y0 = Math.max(0, Math.floor(dy));
  const x1 = Math.min(dw, Math.floor(dx + outW));
  const y1 = Math.min(dh, Math.floor(dy + outH));
  if (x1 <= x0 || y1 <= y0) return;
  const fl = clamp01(flash);

  for (let py = y0; py < y1; py++) {
    const sy = Math.min(sh - 1, Math.max(0, Math.floor((py - dy) / scaleY)));
    for (let px = x0; px < x1; px++) {
      let sx = Math.min(sw - 1, Math.max(0, Math.floor((px - dx) / scaleX)));
      if (flipX) sx = sw - 1 - sx;
      const si = (sy * sw + sx) * 4;
      const srcA = src[si + 3];
      if (!srcA) continue;
      const sa = (srcA / 255) * alpha;
      const sr = fl > 0 ? Math.round(src[si] * (1 - fl) + flashCol[0] * fl) : src[si];
      const sg = fl > 0 ? Math.round(src[si + 1] * (1 - fl) + flashCol[1] * fl) : src[si + 1];
      const sb = fl > 0 ? Math.round(src[si + 2] * (1 - fl) + flashCol[2] * fl) : src[si + 2];
      const di = (py * dw + px) * 4;
      if (sa >= 0.999) {
        dst[di] = sr; dst[di + 1] = sg; dst[di + 2] = sb; dst[di + 3] = 255;
      } else {
        const inv = 1 - sa;
        dst[di] = Math.round(sr * sa + dst[di] * inv);
        dst[di + 1] = Math.round(sg * sa + dst[di + 1] * inv);
        dst[di + 2] = Math.round(sb * sa + dst[di + 2] * inv);
        dst[di + 3] = 255;
      }
    }
  }
}

function drawChecker(buf, cw, ch, x, y, w, h, cell = 8, c1 = [24, 30, 42], c2 = [34, 42, 58]) {
  const x0 = Math.max(0, Math.floor(x)), y0 = Math.max(0, Math.floor(y));
  const x1 = Math.min(cw, Math.floor(x + w)), y1 = Math.min(ch, Math.floor(y + h));
  for (let py = y0; py < y1; py++) {
    const ry = Math.floor((py - y) / cell);
    for (let px = x0; px < x1; px++) {
      const rx = Math.floor((px - x) / cell);
      const c = ((rx + ry) & 1) === 0 ? c1 : c2;
      const o = (py * cw + px) * 4;
      buf[o] = c[0]; buf[o + 1] = c[1]; buf[o + 2] = c[2]; buf[o + 3] = 255;
    }
  }
}

// Deterministic seeded PRNG (Mulberry32) so particles never flicker across renders
function mulberry32(seed) {
  let a = seed | 0;
  return () => {
    a |= 0; a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function applyLayerOpacity(layer, lt, shotDur) {
  let alpha = evalTrack(layer.opacity, lt, 1);
  if (layer.fadeIn) alpha *= easeValue(lt / layer.fadeIn, 'easeOut');
  if (layer.fadeOut) {
    const end = layer.to ?? shotDur;
    alpha *= easeValue((end - lt) / layer.fadeOut, 'easeIn');
  }
  return clamp01(alpha);
}

// Parallax scrolling sky / mountain / hill bands or repeating PNG strip
function drawParallaxLayer(buf, cw, ch, assets, layer, lt, camX, alpha) {
  const scrollBase = evalTrack(layer.scrollX, lt, camX);
  const speed = Number(layer.speedX ?? 0.3);
  const offset = scrollBase * speed;

  if (layer.asset && assets.has(layer.asset)) {
    const asset = assets.get(layer.asset);
    const frame = pickSpriteFrame(asset, lt, { frame: 0 });
    if (!frame) return;
    const scale = Math.max(1, Math.round(Number(layer.scale ?? 1)));
    const tileW = frame.width * scale;
    const y = Math.round(evalTrack(layer.y, lt, 0));
    const shift = ((-Math.round(offset) % tileW) + tileW) % tileW;
    for (let x = shift - tileW; x < cw; x += tileW) {
      blitNearest(buf, cw, ch, frame.data, frame.width, frame.height, x, y, scale, scale, alpha);
    }
    return;
  }

  // Procedural crisp pixel parallax bands (sky + stars/clouds + distant hills)
  const yStart = Math.round(Number(layer.y ?? 0));
  const hTotal = Math.round(Number(layer.h ?? ch - yStart));
  const bands = Array.isArray(layer.bands) && layer.bands.length ? layer.bands : [
    { color: layer.topColor || '#16213e', frac: 0.45 },
    { color: layer.midColor || '#1f305e', frac: 0.3 },
    { color: layer.lowColor || '#264653', frac: 0.25 },
  ];
  let cy = yStart;
  for (const b of bands) {
    const bh = Math.round(hTotal * Number(b.frac ?? 0.33));
    drawRect(buf, cw, ch, 0, cy, cw, bh + 1, hexToRgb(b.color), alpha);
    cy += bh;
  }

  if (layer.hills !== false) {
    const hillCol = hexToRgb(layer.hillColor || '#1d3557');
    const farCol = hexToRgb(layer.farHillColor || '#263859');
    const baseFar = yStart + Math.round(hTotal * 0.72);
    const baseNear = yStart + Math.round(hTotal * 0.88);
    const step = Math.max(4, Math.round(layer.pixelStep ?? 8));
    for (let x = 0; x < cw; x += step) {
      const wf = (x + offset * 0.5) * 0.012;
      const yf = baseFar - Math.round((Math.sin(wf) * 0.5 + Math.cos(wf * 0.45) * 0.5 + 1) * (hTotal * 0.14));
      drawRect(buf, cw, ch, x, yf, step, ch - yf, farCol, alpha);

      const wn = (x + offset * 1.1) * 0.022 + 1.7;
      const yn = baseNear - Math.round((Math.sin(wn) * 0.6 + Math.cos(wn * 0.7) * 0.4 + 1) * (hTotal * 0.12));
      drawRect(buf, cw, ch, x, yn, step, ch - yn, hillCol, alpha);
    }
  }

  if (layer.clouds !== false) {
    const rng = mulberry32(Number(layer.seed ?? 42));
    const cloudCol = hexToRgb(layer.cloudColor || '#cfd8e3');
    const count = Number(layer.cloudCount ?? 5);
    for (let i = 0; i < count; i++) {
      const w = 48 + Math.floor(rng() * 56);
      const h = 14 + Math.floor(rng() * 10);
      const baseX = rng() * (cw + 160);
      const baseY = yStart + 24 + rng() * (hTotal * 0.36);
      const span = cw + 180;
      const px = (((baseX - offset * (0.25 + (i % 3) * 0.1) - lt * 8) % span) + span) % span - 90;
      drawRect(buf, cw, ch, px, baseY, w, h, cloudCol, alpha * 0.16);
      drawRect(buf, cw, ch, px + 10, baseY - 6, w - 20, 6, cloudCol, alpha * 0.16);
    }
  }
}

// Tilemap layer (grid of ASCII chars mapped to SpriteStudio tile assets or hex colors)
function drawTilemapLayer(buf, cw, ch, assets, layer, lt, camX, camY, alpha) {
  const grid = Array.isArray(layer.grid) ? layer.grid : [];
  if (!grid.length) return;
  const tileSize = Math.max(4, Math.round(Number(layer.tileSize ?? 16)));
  const scale = Math.max(1, Math.round(Number(layer.scale ?? 2)));
  const cell = tileSize * scale;
  const scrollX = evalTrack(layer.scrollX, lt, camX);
  const scrollY = evalTrack(layer.scrollY, lt, camY);
  const ox = Math.round(evalTrack(layer.x, lt, 0) - scrollX);
  const oy = Math.round(evalTrack(layer.y, lt, 0) - scrollY);
  const tilesMap = layer.tiles || {};
  const defaultPalette = {
    'G': ['#4d8b55', '#34623d'], // grass top + dirt edge
    'D': ['#6c4a32', '#523624'], // dirt
    'S': ['#5c677d', '#3e485c'], // stone
    'W': ['#2c7da0', '#1d5a76'], // water
    'B': ['#8f5f3b', '#6d4528'], // brick
    '=': ['#4895ef', '#3a7bc8'], // platform
  };

  for (let row = 0; row < grid.length; row++) {
    const line = String(grid[row]);
    const py = oy + row * cell;
    if (py + cell < 0 || py > ch) continue;
    for (let col = 0; col < line.length; col++) {
      const ch0 = line[col];
      if (ch0 === '.' || ch0 === ' ') continue;
      const px = ox + col * cell;
      if (px + cell < 0 || px > cw) continue;
      const mapped = tilesMap[ch0];
      if (mapped && assets.has(mapped)) {
        const asset = assets.get(mapped);
        const fr = pickSpriteFrame(asset, lt, { frame: 0 });
        if (fr) blitNearest(buf, cw, ch, fr.data, fr.width, fr.height, px, py, cell / fr.width, cell / fr.height, alpha);
      } else if (typeof mapped === 'string' && mapped.startsWith('#')) {
        drawRect(buf, cw, ch, px, py, cell, cell, hexToRgb(mapped), alpha);
      } else {
        const pair = defaultPalette[ch0] || ['#4a5568', '#2d3748'];
        drawRect(buf, cw, ch, px, py, cell, cell, hexToRgb(pair[0]), alpha);
        drawRect(buf, cw, ch, px, py + Math.round(cell * 0.72), cell, cell - Math.round(cell * 0.72), hexToRgb(pair[1]), alpha);
        if (ch0 === 'G') {
          // Crisp pixel grass highlight blade edge
          drawRect(buf, cw, ch, px, py, cell, Math.max(2, scale * 2), hexToRgb('#72b06b'), alpha);
        } else if (ch0 === 'W') {
          const wave = Math.sin(lt * 5 + col * 0.9) > 0 ? 0 : scale;
          drawRect(buf, cw, ch, px + wave, py + scale, Math.max(4, Math.round(cell * 0.45)), Math.max(2, scale), hexToRgb('#74c0fc'), alpha * 0.75);
        } else if (ch0 === 'S' || ch0 === 'B') {
          drawBorder(buf, cw, ch, px, py, cell, cell, Math.max(1, Math.floor(scale / 2)), hexToRgb('#1a202c'), alpha * 0.55);
        }
      }
    }
  }
}

// Deterministic seeded particles (burst / sparks / dust / rain / snow / petals)
function drawParticlesLayer(buf, cw, ch, layer, lt, camX, camY, alpha) {
  const preset = layer.preset || 'sparks';
  const count = Math.max(1, Math.min(200, Math.round(Number(layer.count ?? 24))));
  const rng = mulberry32(Number(layer.seed ?? 1337));
  const worldSpace = layer.world !== false && (preset === 'burst' || preset === 'sparks');
  const ox = evalTrack(layer.x, lt, preset === 'burst' || preset === 'sparks' ? cw / 2 : 0) - (worldSpace ? camX : 0);
  const oy = evalTrack(layer.y, lt, preset === 'burst' || preset === 'sparks' ? ch / 2 : 0) - (worldSpace ? camY : 0);
  const w = Number(layer.w ?? cw);
  const h = Number(layer.h ?? ch);
  const colors = Array.isArray(layer.colors) && layer.colors.length
    ? layer.colors.map(c => hexToRgb(c))
    : [hexToRgb(layer.color || (preset === 'rain' ? '#74c0fc' : preset === 'snow' ? '#f1f5f9' : preset === 'petals' ? '#fda4af' : '#ffcb6b'))];
  const baseSize = Math.max(1, Math.round(Number(layer.size ?? (preset === 'rain' ? 2 : 4))));

  if (preset === 'burst' || preset === 'sparks') {
    const startAt = Number(layer.burstAt ?? layer.at ?? 0);
    const dur = Math.max(0.15, Number(layer.dur ?? 0.9));
    const dt = lt - startAt;
    if (dt < 0 || dt > dur) return;
    const progress = dt / dur;
    const speed = Number(layer.speed ?? 140);
    const gravity = Number(layer.gravity ?? 260);
    for (let i = 0; i < count; i++) {
      const ang = rng() * Math.PI * 2;
      const spd = speed * (0.4 + rng() * 0.8);
      const sz = Math.max(2, Math.round(baseSize * (0.6 + rng() * 0.7)));
      const px = ox + Math.cos(ang) * spd * dt;
      const py = oy + Math.sin(ang) * spd * dt + 0.5 * gravity * dt * dt;
      const col = colors[i % colors.length];
      drawRect(buf, cw, ch, px, py, sz, sz, col, alpha * (1 - progress));
    }
    return;
  }

  // Ambient looping particles (dust, rain, snow, petals)
  for (let i = 0; i < count; i++) {
    const sx = rng() * w;
    const sy = rng() * h;
    const spd = (preset === 'rain' ? 260 : preset === 'snow' ? 42 : preset === 'petals' ? 56 : 18) * (0.6 + rng() * 0.8);
    const drift = preset === 'rain' ? -50 : preset === 'petals' ? Math.sin(lt * 2.5 + i) * 24 + 18 : Math.sin(lt * 1.4 + i) * 14;
    const px = (((sx + drift * lt) % w) + w) % w + ox;
    const py = (((sy + spd * lt) % h) + h) % h + oy;
    const col = colors[i % colors.length];
    if (preset === 'rain') {
      drawRect(buf, cw, ch, px, py, Math.max(1, baseSize - 1), baseSize * 5, col, alpha * 0.65);
    } else {
      const sz = Math.max(2, Math.round(baseSize * (0.7 + rng() * 0.6)));
      drawRect(buf, cw, ch, px, py, sz, sz, col, alpha * (preset === 'dust' ? 0.45 : 0.85));
    }
  }
}

// Floating combat / damage numbers & pop-ups
function drawDamageText(buf, cw, ch, layer, lt, camX, camY, theme, alpha) {
  const at = Number(layer.at ?? 0);
  const dur = Math.max(0.2, Number(layer.dur ?? 1.0));
  const dt = lt - at;
  if (dt < 0 || dt > dur) return;
  const u = dt / dur;
  const worldSpace = layer.world !== false;
  const x = evalTrack(layer.x, lt, cw / 2) - (worldSpace ? camX : 0);
  const baseY = evalTrack(layer.y, lt, ch / 2) - (worldSpace ? camY : 0);
  const rise = Number(layer.rise ?? 48);
  const y = baseY - easeValue(u, 'easeOut') * rise;
  const baseScale = Math.max(1, Math.round(Number(layer.scale ?? (layer.crit ? 4 : 3))));
  const scale = layer.crit && dt < 0.16 ? baseScale + 1 : baseScale;
  const txt = String(layer.text ?? '');
  const col = hexToRgb(layer.color || (layer.crit ? theme.accent : theme.danger));
  const fade = u < 0.7 ? 1 : clamp01((1 - u) / 0.3);
  const shCol = hexToRgb('#05070b');
  const a = alpha * fade;
  drawText(buf, cw, ch, txt, x - 1, y, shCol, { scale, align: 'center', alpha: a });
  drawText(buf, cw, ch, txt, x + 1, y, shCol, { scale, align: 'center', alpha: a });
  drawText(buf, cw, ch, txt, x, y - 1, shCol, { scale, align: 'center', alpha: a });
  drawText(buf, cw, ch, txt, x, y + 2, shCol, { scale, align: 'center', alpha: a });
  drawText(buf, cw, ch, txt, x, y, col, { scale, align: 'center', alpha: a });
}

// Pixel-art gameplay HUD (HP / MP bars, stage badge, score/coins)
function drawHudLayer(buf, cw, ch, layer, lt, theme, alpha) {
  const scale = Math.max(1, Math.round(layer.scale ?? (cw >= 960 ? 2 : 1)));
  const x = Math.round(evalTrack(layer.x, lt, cw >= 960 ? 28 : 14));
  const y = Math.round(evalTrack(layer.y, lt, cw >= 960 ? 24 : 12));
  const barW = Math.round(Number(layer.w ?? (cw >= 960 ? 210 : 120)));
  const barH = Math.round(10 * scale);
  const pad = Math.round(6 * scale);
  const hasMp = layer.mp !== undefined;
  const boxH = pad * 2 + (barH + 4 * scale) * (hasMp ? 2 : 1) + (layer.label ? 8 * scale : 0);

  drawRect(buf, cw, ch, x, y, barW + pad * 2 + 44 * scale, boxH, [10, 14, 22], alpha * 0.85);
  drawBorder(buf, cw, ch, x, y, barW + pad * 2 + 44 * scale, boxH, 1, hexToRgb(theme.panelBorder), alpha);

  let cy = y + pad;
  if (layer.label) {
    drawText(buf, cw, ch, String(layer.label), x + pad, cy, hexToRgb(theme.accent), { scale, alpha });
    cy += 9 * scale;
  }

  const hp = Math.max(0, evalTrack(layer.hp, lt, 100));
  const maxHp = Math.max(1, Number(layer.maxHp ?? 100));
  const hpRatio = clamp01(hp / maxHp);
  drawText(buf, cw, ch, 'HP', x + pad, cy + scale, hexToRgb('#f8fafc'), { scale, alpha });
  const bx = x + pad + 18 * scale;
  drawRect(buf, cw, ch, bx, cy, barW, barH, [30, 36, 48], alpha);
  drawRect(buf, cw, ch, bx, cy, barW * hpRatio, barH, hexToRgb(hpRatio > 0.35 ? '#48bb78' : '#f56565'), alpha);
  drawBorder(buf, cw, ch, bx, cy, barW, barH, 1, [20, 24, 32], alpha);
  drawText(buf, cw, ch, `${Math.round(hp)}`, bx + barW + 6 * scale, cy + scale, hexToRgb('#e2e8f0'), { scale, alpha });

  if (hasMp) {
    cy += barH + 4 * scale;
    const mp = Math.max(0, evalTrack(layer.mp, lt, 50));
    const maxMp = Math.max(1, Number(layer.maxMp ?? 50));
    drawText(buf, cw, ch, 'MP', x + pad, cy + scale, hexToRgb('#f8fafc'), { scale, alpha });
    drawRect(buf, cw, ch, bx, cy, barW, barH, [30, 36, 48], alpha);
    drawRect(buf, cw, ch, bx, cy, barW * clamp01(mp / maxMp), barH, hexToRgb('#4299e1'), alpha);
    drawBorder(buf, cw, ch, bx, cy, barW, barH, 1, [20, 24, 32], alpha);
    drawText(buf, cw, ch, `${Math.round(mp)}`, bx + barW + 6 * scale, cy + scale, hexToRgb('#e2e8f0'), { scale, alpha });
  }

  // Right-side stage & score badge
  if (layer.stage || layer.score !== undefined) {
    const rightTxt = [layer.stage ? String(layer.stage) : '', layer.score !== undefined ? `SCORE ${Math.round(evalTrack(layer.score, lt, 0))}` : ''].filter(Boolean).join('  ');
    const rw = measureText(rightTxt, scale).w + pad * 2;
    const rx = cw - x - rw;
    drawRect(buf, cw, ch, rx, y, rw, 7 * scale + pad * 2, [10, 14, 22], alpha * 0.85);
    drawBorder(buf, cw, ch, rx, y, rw, 7 * scale + pad * 2, 1, hexToRgb(theme.accent2), alpha * 0.8);
    drawText(buf, cw, ch, rightTxt, rx + pad, y + pad, hexToRgb(theme.accent2), { scale, alpha });
  }
}

function drawTerminalLayer(buf, cw, ch, layer, lt, theme, alpha) {
  const x = evalTrack(layer.x, lt, 24);
  const y = evalTrack(layer.y, lt, 24);
  const w = Number(layer.w ?? cw - 48);
  const h = Number(layer.h ?? ch - 48);
  const barH = cw >= 960 ? 32 : 20;
  const bg = hexToRgb(layer.bg || theme.terminalBg);
  const bar = hexToRgb(layer.barBg || theme.terminalBar);
  const border = hexToRgb(layer.border || theme.panelBorder);
  const accent = hexToRgb(layer.accent || theme.accent);
  const textCol = hexToRgb(layer.color || theme.text);
  const muted = hexToRgb(theme.muted);
  const okCol = hexToRgb(theme.ok);
  const errCol = hexToRgb(theme.danger);
  const scale = Math.max(1, Math.round(layer.fontScale ?? (cw >= 960 ? 2 : 1)));
  const dotSize = cw >= 960 ? 9 : 5;
  const dotY = y + Math.floor((barH - dotSize) / 2);

  drawRect(buf, cw, ch, x, y, w, h, bg, alpha);
  drawRect(buf, cw, ch, x, y, w, barH, bar, alpha);
  drawBorder(buf, cw, ch, x, y, w, h, 1, border, alpha);
  drawRect(buf, cw, ch, x + 12, dotY, dotSize, dotSize, [239, 68, 68], alpha);
  drawRect(buf, cw, ch, x + 12 + dotSize + 6, dotY, dotSize, dotSize, [245, 158, 11], alpha);
  drawRect(buf, cw, ch, x + 12 + (dotSize + 6) * 2, dotY, dotSize, dotSize, [34, 197, 94], alpha);
  if (layer.title) {
    const tScale = cw >= 960 ? 2 : 1;
    drawText(buf, cw, ch, layer.title, x + 16 + (dotSize + 6) * 3 + 6, y + Math.floor((barH - 7 * tScale) / 2), muted, { scale: tScale, alpha });
  }

  const lines = Array.isArray(layer.lines) ? layer.lines : [];
  const lineStep = (7 + 5) * scale;
  const padX = 12;
  let cy = y + barH + 10;
  const maxY = y + h - 8;

  for (const item of lines) {
    if (cy + 7 * scale > maxY) break;
    const obj = typeof item === 'string' ? { text: item } : item;
    const at = Number(obj.at ?? 0);
    if (lt < at) continue;
    const display = String(obj.text ?? '');
    if (obj.type === 'cmd') {
      const cps = Number(obj.cps ?? 34);
      const shown = Math.floor((lt - at) * cps);
      const typed = [...display].slice(0, Math.max(0, shown)).join('');
      const cursorOn = shown < [...display].length && Math.floor(lt * 4) % 2 === 0;
      drawText(buf, cw, ch, '$ ', x + padX, cy, accent, { scale, alpha });
      drawText(buf, cw, ch, typed + (cursorOn ? '_' : ''), x + padX + 12 * scale, cy, textCol, { scale, alpha });
      cy += lineStep;
    } else {
      const col = obj.type === 'ok' ? okCol : obj.type === 'err' ? errCol : obj.type === 'accent' ? accent : obj.type === 'muted' ? muted : textCol;
      const linesUsed = Math.max(1, Math.ceil([...display].length / Math.max(1, Math.floor((w - padX * 2) / (6 * scale)))));
      drawText(buf, cw, ch, display, x + padX, cy, col, { scale, alpha, maxWidth: w - padX * 2 });
      cy += lineStep * linesUsed;
    }
  }
}

function drawAsciiRevealLayer(buf, cw, ch, layer, asset, lt, shotDur, theme, alpha) {
  if (!asset || asset.kind !== 'ascii') return;
  const frame = pickSpriteFrame(asset, lt, { clip: layer.clip, fps: layer.fps, frame: layer.frame ?? 0 });
  if (!frame || !frame.rows?.length) return;
  const rows = frame.rows;
  const gh = rows.length;
  const gw = Math.max(...rows.map(r => r.length));
  const x = evalTrack(layer.x, lt, 32);
  const y = evalTrack(layer.y, lt, 40);
  const cell = Math.max(2, Math.round(layer.cellSize ?? Math.min((cw * 0.45) / gw, (ch * 0.65) / gh)));
  const revealDur = Math.max(0.2, Number(layer.revealDur ?? shotDur * 0.75));
  const progress = easeValue(lt / revealDur, 'easeInOut');
  const splitCol = progress * gw;

  drawRect(buf, cw, ch, x - 6, y - 6, gw * cell + 12, gh * cell + 12, hexToRgb(theme.panelBg), alpha);
  drawBorder(buf, cw, ch, x - 6, y - 6, gw * cell + 12, gh * cell + 12, 1, hexToRgb(theme.panelBorder), alpha);

  for (let ry = 0; ry < gh; ry++) {
    for (let rx = 0; rx < gw; rx++) {
      const ch0 = rows[ry][rx] || '.';
      const px = x + rx * cell;
      const py = y + ry * cell;
      if (rx < splitCol) {
        if (ch0 !== '.' && ch0 !== ' ' && asset.palette?.[ch0]) {
          drawRect(buf, cw, ch, px, py, cell, cell, hexToRgb(asset.palette[ch0]), alpha);
        } else {
          const dark = ((rx + ry) & 1) === 0;
          drawRect(buf, cw, ch, px, py, cell, cell, dark ? [22, 27, 38] : [28, 35, 49], alpha);
        }
      } else {
        drawRect(buf, cw, ch, px, py, cell, cell, [12, 15, 22], alpha);
        if (ch0 !== '.' && ch0 !== ' ') {
          const cs = cell >= 16 ? 2 : 1;
          drawText(buf, cw, ch, ch0, px + Math.max(0, Math.floor((cell - 5 * cs) / 2)), py + Math.max(0, Math.floor((cell - 7 * cs) / 2)), hexToRgb(theme.accent), { scale: cs, alpha });
        }
      }
    }
  }
  if (progress > 0.01 && progress < 0.99) {
    const dx = Math.round(x + splitCol * cell);
    drawRect(buf, cw, ch, dx - 1, y - 6, 2, gh * cell + 12, hexToRgb(theme.accent), alpha);
  }
}

function drawDiffSplitLayer(buf, cw, ch, layer, leftAsset, rightAsset, lt, shotDur, theme, alpha) {
  const x = evalTrack(layer.x, lt, Math.round(cw * 0.1));
  const y = evalTrack(layer.y, lt, Math.round(ch * 0.18));
  const w = Number(layer.w ?? Math.round(cw * 0.8));
  const h = Number(layer.h ?? Math.round(ch * 0.6));
  const divider = evalTrack(layer.split, lt, 0.5 + 0.35 * Math.sin((lt / Math.max(0.5, shotDur)) * Math.PI * 2 - Math.PI / 2));
  const splitX = Math.round(x + clamp01(divider) * w);

  drawChecker(buf, cw, ch, x, y, w, h, 8);

  const renderSide = (asset, clipX0, clipX1, isLeft) => {
    if (!asset) return;
    const frame = pickSpriteFrame(asset, lt, { clip: isLeft ? layer.leftClip : layer.rightClip, fps: layer.fps, angle: isLeft ? layer.leftAngle : layer.rightAngle });
    if (!frame) return;
    const intScale = Math.max(1, Math.floor(Math.min((w - 16) / frame.width, (h - 24) / frame.height)));
    const sx = Math.round(x + (w - frame.width * intScale) / 2);
    const sy = Math.round(y + (h - frame.height * intScale) / 2);
    const tmp = new Uint8Array(cw * ch * 4);
    tmp.set(buf);
    blitNearest(tmp, cw, ch, frame.data, frame.width, frame.height, sx, sy, intScale, intScale, alpha);
    for (let py = Math.max(0, y); py < Math.min(ch, y + h); py++) {
      for (let px = Math.max(0, clipX0); px < Math.min(cw, clipX1); px++) {
        const o = (py * cw + px) * 4;
        if (isLeft && layer.leftGray) {
          const g = Math.round(0.299 * tmp[o] + 0.587 * tmp[o + 1] + 0.114 * tmp[o + 2]);
          buf[o] = g; buf[o + 1] = g; buf[o + 2] = g; buf[o + 3] = 255;
        } else {
          buf[o] = tmp[o]; buf[o + 1] = tmp[o + 1]; buf[o + 2] = tmp[o + 2]; buf[o + 3] = 255;
        }
      }
    }
  };

  renderSide(leftAsset, x, splitX, true);
  renderSide(rightAsset, splitX, x + w, false);

  drawBorder(buf, cw, ch, x, y, w, h, cw >= 960 ? 2 : 1, hexToRgb(theme.panelBorder), alpha);
  drawRect(buf, cw, ch, splitX - (cw >= 960 ? 2 : 1), y, cw >= 960 ? 4 : 2, h, hexToRgb(theme.accent), alpha);
  const lblScale = cw >= 960 ? 2 : 1;
  if (layer.leftLabel) drawText(buf, cw, ch, layer.leftLabel, x + 14, y + 12, hexToRgb(theme.muted), { scale: lblScale, alpha, shadow: [5, 7, 11] });
  if (layer.rightLabel) drawText(buf, cw, ch, layer.rightLabel, x + w - 14, y + 12, hexToRgb(theme.accent), { scale: lblScale, align: 'right', alpha, shadow: [5, 7, 11] });
}

function drawLintOverlay(buf, cw, ch, layer, asset, lt, theme, alpha) {
  if (!asset) return;
  const frame = pickSpriteFrame(asset, lt, { clip: layer.clip, fps: layer.fps, angle: layer.angle });
  if (!frame) return;
  const scale = Math.max(1, Math.round(evalTrack(layer.scale, lt, 4)));
  const x = Math.round(evalTrack(layer.x, lt, cw / 2 - (frame.width * scale) / 2));
  const y = Math.round(evalTrack(layer.y, lt, ch / 2 - (frame.height * scale) / 2));
  const bw = frame.width * scale, bh = frame.height * scale;

  if (layer.checker !== false) drawChecker(buf, cw, ch, x, y, bw, bh, Math.max(4, scale * 2));
  blitNearest(buf, cw, ch, frame.data, frame.width, frame.height, x, y, scale, scale, alpha);

  drawBorder(buf, cw, ch, x, y, bw, bh, 1, hexToRgb(theme.panelBorder), alpha * 0.9);
  const m = 4 * scale;
  if (bw > m * 2 && bh > m * 2) {
    drawBorder(buf, cw, ch, x + m, y + m, bw - m * 2, bh - m * 2, 1, hexToRgb(theme.ok), alpha * 0.65);
  }
  if (asset.anchor) {
    const ax = Math.round(x + (asset.anchor.x + 0.5) * scale);
    const ay = Math.round(y + (asset.anchor.y + 0.5) * scale);
    drawRect(buf, cw, ch, ax - 6, ay, 13, 1, hexToRgb(theme.accent), alpha);
    drawRect(buf, cw, ch, ax, ay - 6, 1, 13, hexToRgb(theme.accent), alpha);
  }
  const tags = Array.isArray(layer.tags) ? layer.tags : [];
  const tScale = Math.max(1, Math.round(layer.tagScale ?? (cw >= 960 ? 2 : 1)));
  const badgeH = 7 * tScale + 12;
  let ty = y;
  for (const tag of tags) {
    const txt = String(tag);
    const tw = measureText(txt, tScale).w + 18;
    const isOk = /(^|\s)(OK|0\s+(ERR|ERROR|WARN|DRIFT|POP|FROZEN|DUP))/i.test(txt);
    const isErr = !isOk && /(ERR|ERROR|DRIFT|POP|FROZEN|DUP|FAIL)/i.test(txt);
    const c = hexToRgb(isErr ? theme.danger : isOk ? theme.ok : theme.accent);
    drawRect(buf, cw, ch, x + bw + 16, ty, tw, badgeH, [14, 18, 28], alpha * 0.95);
    drawBorder(buf, cw, ch, x + bw + 16, ty, tw, badgeH, 1, c, alpha);
    drawText(buf, cw, ch, txt, x + bw + 25, ty + 6, c, { scale: tScale, alpha });
    ty += badgeH + 10;
  }
}

function drawLayer(buf, spec, assets, layer, lt, shotDur, camX = 0, camY = 0) {
  const { width: cw, height: ch, theme, lang } = spec;
  const from = Number(layer.from ?? 0);
  const to = Number(layer.to ?? shotDur);
  if (lt < from || lt > to) return;

  const alpha = applyLayerOpacity(layer, lt, shotDur);
  if (alpha <= 0.01) return;

  switch (layer.type) {
    case 'parallax':
      drawParallaxLayer(buf, cw, ch, assets, layer, lt, camX, alpha);
      break;
    case 'tilemap':
      drawTilemapLayer(buf, cw, ch, assets, layer, lt, camX, camY, alpha);
      break;
    case 'particles':
      drawParticlesLayer(buf, cw, ch, layer, lt, camX, camY, alpha);
      break;
    case 'damage_text':
    case 'floating_text':
      drawDamageText(buf, cw, ch, layer, lt, camX, camY, theme, alpha);
      break;
    case 'hud':
      drawHudLayer(buf, cw, ch, layer, lt, theme, alpha);
      break;
    case 'rect':
    case 'panel': {
      const x = evalTrack(layer.x, lt, 0);
      const y = evalTrack(layer.y, lt, 0);
      const w = evalTrack(layer.w, lt, 100);
      const h = evalTrack(layer.h, lt, 60);
      drawRect(buf, cw, ch, x, y, w, h, hexToRgb(layer.color || theme.panelBg), alpha);
      if (layer.border) drawBorder(buf, cw, ch, x, y, w, h, layer.borderWidth || 1, hexToRgb(layer.border), alpha);
      break;
    }
    case 'progress': {
      const x = evalTrack(layer.x, lt, 0);
      const y = evalTrack(layer.y, lt, ch - 4);
      const w = evalTrack(layer.w, lt, cw);
      const h = evalTrack(layer.h, lt, 4);
      const ratio = layer.ratio !== undefined ? evalTrack(layer.ratio, lt, 0) : clamp01(lt / Math.max(0.1, shotDur));
      drawRect(buf, cw, ch, x, y, w, h, hexToRgb(layer.bg || theme.panelBorder), alpha);
      drawRect(buf, cw, ch, x, y, w * ratio, h, hexToRgb(layer.color || theme.accent), alpha);
      break;
    }
    case 'text': {
      const x = evalTrack(layer.x, lt, cw / 2);
      const y = evalTrack(layer.y, lt, ch / 2);
      const scale = Math.max(1, Math.round(evalTrack(layer.scale, lt, 2)));
      let content = resolveLocalizedText(layer, lang).primary;
      if (layer.typewriter) {
        const cps = Number(layer.cps ?? 28);
        const shown = Math.floor(Math.max(0, lt - from) * cps);
        content = [...content].slice(0, shown).join('');
      }
      const maxWidth = layer.maxWidth ?? null;
      const m = measureText(content, scale, layer.lineGap ?? 3);
      if (layer.bg) {
        const px = Number(layer.padX ?? 10), py = Number(layer.padY ?? 6);
        const bw = (maxWidth ? Math.min(maxWidth, m.w) : m.w) + px * 2;
        const bx = layer.align === 'center' ? x - bw / 2 : layer.align === 'right' ? x - bw : x - px;
        drawRect(buf, cw, ch, bx, y - py, bw, m.h + py * 2, hexToRgb(layer.bg), alpha * (layer.bgOpacity ?? 0.8));
      }
      drawText(buf, cw, ch, content, x, y, hexToRgb(layer.color || theme.text), {
        scale,
        alpha,
        align: layer.align || 'left',
        lineGap: layer.lineGap ?? 3,
        maxWidth,
        shadow: layer.shadow === false ? null : hexToRgb('#05070b'),
      });
      break;
    }
    case 'sprite':
    case 'rig':
    case 'image': {
      const asset = assets.get(layer.asset);
      if (!asset) return;
      // Optional clip timeline: [{ t: 0, clip: "walk" }, { t: 2.0, clip: "attack" }]
      let activeClip = layer.clip;
      if (Array.isArray(layer.clipTimeline)) {
        for (const ev of layer.clipTimeline) {
          if (lt >= Number(ev.t ?? 0)) activeClip = ev.clip;
        }
      }
      const frame = pickSpriteFrame(asset, lt - from, {
        clip: activeClip,
        angle: layer.angle,
        fps: layer.fps,
        frame: layer.frame,
        loop: layer.loop,
      });
      if (!frame) return;
      const rawScale = evalTrack(layer.scale, lt, 1);
      const scale = layer.nearest !== false ? Math.max(1, Math.round(rawScale)) : rawScale;
      const w = frame.width * scale;
      const h = frame.height * scale;
      const worldSpace = layer.world !== false && layer.type !== 'image';
      const baseX = evalTrack(layer.x, lt, cw / 2) - (worldSpace ? camX : 0);
      const baseY = evalTrack(layer.y, lt, ch / 2) - (worldSpace ? camY : 0);
      const x = baseX - (layer.anchor === 'center' ? w / 2 : layer.anchor === 'bottom' ? w / 2 : 0);
      const y = baseY - (layer.anchor === 'center' ? h / 2 : layer.anchor === 'bottom' ? h : 0);
      const flash = evalTrack(layer.flash, lt, 0);
      const flashCol = layer.flashColor ? hexToRgb(layer.flashColor) : [255, 255, 255];

      if (layer.shadow) {
        drawEllipse(buf, cw, ch, x + w / 2, y + h - scale, w * 0.36, Math.max(3, scale * 1.4), [0, 0, 0], alpha * 0.38);
      }
      if (layer.checker) drawChecker(buf, cw, ch, x - 4, y - 4, w + 8, h + 8, Math.max(4, scale * 2));
      blitNearest(buf, cw, ch, frame.data, frame.width, frame.height, x, y, scale, scale, alpha, !!layer.flipX, flash, flashCol);
      break;
    }
    case 'terminal': {
      const asset = layer.asset ? assets.get(layer.asset) : null;
      const merged = asset && asset.kind === 'terminal' ? { ...asset, ...layer } : layer;
      drawTerminalLayer(buf, cw, ch, merged, lt - from, theme, alpha);
      break;
    }
    case 'ascii_reveal': {
      const asset = assets.get(layer.asset);
      drawAsciiRevealLayer(buf, cw, ch, layer, asset, lt - from, to - from, theme, alpha);
      break;
    }
    case 'diff_split': {
      const left = assets.get(layer.leftAsset || layer.asset);
      const right = assets.get(layer.rightAsset || layer.asset);
      drawDiffSplitLayer(buf, cw, ch, layer, left, right, lt - from, to - from, theme, alpha);
      break;
    }
    case 'lint_overlay': {
      const asset = assets.get(layer.asset);
      drawLintOverlay(buf, cw, ch, layer, asset, lt - from, theme, alpha);
      break;
    }
    default:
      break;
  }
}

function drawCaptions(buf, spec, shot, lt) {
  const { width: cw, height: ch, theme, safeArea, lang } = spec;
  for (const cap of shot.captions || []) {
    const at = Number(cap.at ?? 0);
    const dur = Number(cap.duration ?? cap.dur ?? 2);
    if (lt < at || lt > at + dur) continue;
    const scale = Math.max(1, Math.round(cap.scale ?? (cw >= 960 ? 2 : 1)));
    const secScale = Math.max(1, scale - (scale >= 2 ? 1 : 0));
    const maxW = Math.max(80, cw - safeArea.left - safeArea.right - 24);
    const { primary, secondary } = resolveLocalizedText(cap, lang);
    const m1 = measureText(primary, scale, 3);
    const m2 = secondary ? measureText(secondary, secScale, 2) : { w: 0, h: 0 };
    const gapBetween = secondary ? 5 * scale : 0;
    const padTop = 6 + 3 * scale;
    const padBot = 6 + 2 * scale;
    const bw = Math.min(maxW, Math.max(m1.w, m2.w)) + 22;
    const bh = m1.h + gapBetween + m2.h + padTop + padBot;
    const cx = cw / 2;
    const cy = cap.pos === 'top' ? safeArea.top : ch - safeArea.bottom - bh;
    const fade = Math.min(1, (lt - at) / 0.15, (at + dur - lt) / 0.15);

    drawRect(buf, cw, ch, cx - bw / 2, cy, bw, bh, [8, 11, 18], 0.86 * fade);
    drawBorder(buf, cw, ch, cx - bw / 2, cy, bw, bh, 1, hexToRgb(theme.accent), 0.72 * fade);
    drawText(buf, cw, ch, primary, cx, cy + padTop, hexToRgb(theme.text), {
      scale,
      align: 'center',
      maxWidth: maxW,
      alpha: fade,
      lineGap: 3,
    });
    if (secondary) {
      drawText(buf, cw, ch, secondary, cx, cy + padTop + m1.h + gapBetween, hexToRgb(theme.muted), {
        scale: secScale,
        align: 'center',
        maxWidth: maxW,
        alpha: fade * 0.95,
        lineGap: 2,
      });
    }
  }
}

function resolveCameraOffset(spec, shot, lt) {
  const cam = shot.camera;
  if (!cam) return { camX: 0, camY: 0, shake: 0 };
  let camX = evalTrack(cam.x, lt, 0);
  let camY = evalTrack(cam.y, lt, 0);
  if (cam.follow) {
    const target = shot.layers.find(l => l.id === cam.follow);
    if (target) {
      const tx = evalTrack(target.x, lt, spec.width / 2);
      const ty = evalTrack(target.y, lt, spec.height / 2);
      camX = tx - spec.width / 2 + Number(cam.offsetX ?? 0);
      camY = ty - spec.height / 2 + Number(cam.offsetY ?? 0);
      if (cam.minX !== undefined) camX = Math.max(Number(cam.minX), camX);
      if (cam.maxX !== undefined) camX = Math.min(Number(cam.maxX), camX);
      if (cam.minY !== undefined) camY = Math.max(Number(cam.minY), camY);
      if (cam.maxY !== undefined) camY = Math.min(Number(cam.maxY), camY);
    }
  }
  const shake = evalTrack(cam.shake, lt, 0);
  return { camX, camY, shake };
}

function applyCameraPost(buf, cw, ch, camera, lt, shake) {
  if (!camera) return buf;
  const zoom = evalTrack(camera.zoom, lt, 1);
  if (Math.abs(zoom - 1) < 0.001 && shake <= 0.1) return buf;
  const sxOff = shake > 0 ? Math.sin(lt * 67) * shake : 0;
  const syOff = shake > 0 ? Math.cos(lt * 83) * shake : 0;
  const out = new Uint8Array(cw * ch * 4);
  const halfW = cw / 2, halfH = ch / 2;
  for (let y = 0; y < ch; y++) {
    const sy = Math.round((y - halfH) / zoom + halfH + syOff);
    for (let x = 0; x < cw; x++) {
      const sx = Math.round((x - halfW) / zoom + halfW + sxOff);
      const di = (y * cw + x) * 4;
      if (sx < 0 || sy < 0 || sx >= cw || sy >= ch) {
        out[di] = 8; out[di + 1] = 10; out[di + 2] = 16; out[di + 3] = 255;
      } else {
        const si = (sy * cw + sx) * 4;
        out[di] = buf[si]; out[di + 1] = buf[si + 1]; out[di + 2] = buf[si + 2]; out[di + 3] = 255;
      }
    }
  }
  return out;
}

export function renderShotFrame(spec, assets, shot, localFrame) {
  const { width: cw, height: ch } = spec;
  const lt = localFrame / spec.fps;
  const buf = new Uint8Array(cw * ch * 4);
  fillBuffer(buf, hexToRgb(shot.bg));

  const { camX, camY, shake } = resolveCameraOffset(spec, shot, lt);

  // Render world layers first, then screen-locked HUD/captions/overlays
  for (const layer of shot.layers) {
    if (layer.type === 'hud') continue;
    drawLayer(buf, spec, assets, layer, lt, shot.duration, camX, camY);
  }
  const postBuf = applyCameraPost(buf, cw, ch, shot.camera, lt, shake);

  // HUD stays razor-sharp and locked to screen
  for (const layer of shot.layers) {
    if (layer.type !== 'hud') continue;
    drawLayer(postBuf, spec, assets, layer, lt, shot.duration, 0, 0);
  }
  drawCaptions(postBuf, spec, shot, lt);

  for (const ov of spec.overlays || []) {
    drawLayer(postBuf, spec, assets, ov, shot.startSec + lt, spec.totalDuration, 0, 0);
  }
  return postBuf;
}

export function blendTransition(a, b, cw, ch, type, t) {
  const u = clamp01(t);
  const out = new Uint8Array(cw * ch * 4);
  if (type === 'wipe_px' || type === 'wipe') {
    const cut = Math.round(u * cw);
    for (let y = 0; y < ch; y++) {
      const row = y * cw * 4;
      out.set(b.subarray(row, row + cut * 4), row);
      out.set(a.subarray(row + cut * 4, row + cw * 4), row + cut * 4);
    }
    return out;
  }
  if (type === 'slide') {
    const shift = Math.round(easeValue(u, 'easeInOut') * cw);
    for (let y = 0; y < ch; y++) {
      for (let x = 0; x < cw; x++) {
        const di = (y * cw + x) * 4;
        if (x < cw - shift) {
          const si = (y * cw + x + shift) * 4;
          out[di] = a[si]; out[di + 1] = a[si + 1]; out[di + 2] = a[si + 2]; out[di + 3] = 255;
        } else {
          const si = (y * cw + x - (cw - shift)) * 4;
          out[di] = b[si]; out[di + 1] = b[si + 1]; out[di + 2] = b[si + 2]; out[di + 3] = 255;
        }
      }
    }
    return out;
  }
  if (type === 'flash') {
    const amt = u < 0.5 ? u * 2 : (1 - u) * 2;
    const src = u < 0.5 ? a : b;
    for (let i = 0; i < out.length; i += 4) {
      out[i] = Math.round(src[i] + (255 - src[i]) * amt);
      out[i + 1] = Math.round(src[i + 1] + (255 - src[i + 1]) * amt);
      out[i + 2] = Math.round(src[i + 2] + (255 - src[i + 2]) * amt);
      out[i + 3] = 255;
    }
    return out;
  }
  const inv = 1 - u;
  for (let i = 0; i < out.length; i += 4) {
    out[i] = Math.round(a[i] * inv + b[i] * u);
    out[i + 1] = Math.round(a[i + 1] * inv + b[i + 1] * u);
    out[i + 2] = Math.round(a[i + 2] * inv + b[i + 2] * u);
    out[i + 3] = 255;
  }
  return out;
}

export function renderFrameAt(spec, assets, frameIndex, cache = null, shotHashes = null) {
  const f = Math.max(0, Math.min(spec.totalFrames - 1, frameIndex));
  const shot = spec.shots.find(s => f >= s.startFrame && f < s.endFrame) || spec.shots[spec.shots.length - 1];
  const local = f - shot.startFrame;
  const expectedLen = spec.width * spec.height * 4;

  const getCachedShotFrame = (sh, lf) => {
    if (!cache || !shotHashes) return renderShotFrame(spec, assets, sh, lf);
    const h = shotHashes.get(sh.id);
    if (!h) return renderShotFrame(spec, assets, sh, lf);
    const hit = cache.get(h, lf, expectedLen);
    if (hit) return hit;
    const rendered = renderShotFrame(spec, assets, sh, lf);
    cache.set(h, lf, rendered);
    return rendered;
  };

  const base = getCachedShotFrame(shot, local);
  const tr = shot.transitionOut;
  const nextShot = spec.shots[shot.index + 1];
  if (tr && nextShot) {
    const trFrames = Math.max(1, Math.min(Math.floor(shot.frameCount / 2), Math.round((tr.duration ?? 0.35) * spec.fps)));
    const remain = shot.frameCount - local;
    if (remain <= trFrames) {
      const nextFrame = getCachedShotFrame(nextShot, 0);
      const t = (trFrames - remain + 1) / (trFrames + 1);
      return blendTransition(base, nextFrame, spec.width, spec.height, tr.type || 'crossfade', t);
    }
  }
  return base;
}
