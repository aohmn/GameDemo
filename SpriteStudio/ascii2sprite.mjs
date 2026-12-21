#!/usr/bin/env node
/**
 * ascii2sprite.mjs — Chuyển lưới ký tự ASCII thành JSON sprite-agent sắc nét
 * Không cần thư viện ngoài (chạy độc lập trên Node/Android Termux).
 *
 * Ví dụ:
 *   node ascii2sprite.mjs .sprite-work/hero.ascii.json --out .sprite-work/hero.json --preview .sprite-work/hero.png
 *   node ascii2sprite.mjs .sprite-work/hero.ascii.json --out .sprite-work/hero.json --json
 */
import fs from 'node:fs';
import path from 'node:path';
import { encodePNG } from './lib/png.mjs';

const args = process.argv.slice(2);
if (!args.length || args.includes('--help') || args.includes('-h')) {
  console.log([
    'Dùng: node ascii2sprite.mjs <input.ascii.json> [tùy chọn]',
    '  --out <file.json>     Đường dẫn xuất JSON (mặc định: <input>_sprite.json trong thư mục chạy lệnh)',
    '  --scale <N>           Ghi đè hệ số phóng nguyên (1–8, mặc định lấy theo file input hoặc 1)',
    '  --preview <file.png>  Xuất thêm PNG phóng 4× để AI/người soi nhanh bằng mắt',
    '  --raw                 Tắt autoOutline khi xuất (giữ nguyên pixel gốc)',
    '  --json                In kết quả tóm tắt gọn dạng JSON',
    '',
    'Cấu trúc input.ascii.json tối giản:',
    '  {',
    '    "name": "hero",',
    '    "kind": "character",',
    '    "scale": 1,',
    '    "autoOutline": "#1a1426",',
    '    "palette": { "h": "#c27a48", "s": "#f5c6a3", ".": null },',
    '    "grid": [ "....hh....", "...hssh..." ]',
    '  }',
    'Hỗ trợ multi-frame ("frames": [{ "clip", "direction", "anim", "grid" | "layers" }])',
    'và multi-layer ("layers": [{ "name", "grid", "opacity", "blend" }]).',
  ].join('\n'));
  process.exit(0);
}

function getFlag(name) {
  const i = args.indexOf(name);
  return i >= 0 && i + 1 < args.length ? args[i + 1] : null;
}

const inputArg = args.find((a, i) => !a.startsWith('-') && (i === 0 || !['--out', '--scale', '--preview'].includes(args[i - 1])));
const inputPath = inputArg ? path.resolve(inputArg) : null;
if (!inputPath || !fs.existsSync(inputPath)) {
  console.error('Lỗi: không tìm thấy file input:', inputArg || '(trống)');
  process.exit(1);
}

const jsonMode = args.includes('--json');
const rawMode = args.includes('--raw');
const outFlag = getFlag('--out');
const defaultOutName = path.basename(inputPath).replace(/\.ascii\.json$/i, '.json').replace(/(\.[^.]+)?$/, (m) => (m === '.json' ? '_sprite.json' : '.json'));
const outPath = path.resolve(outFlag || defaultOutName);
const previewArg = getFlag('--preview');
const previewPath = previewArg ? path.resolve(previewArg) : null;

const spec = JSON.parse(fs.readFileSync(inputPath, 'utf8'));
const scale = Math.max(1, Math.min(8, Math.round(Number(getFlag('--scale') ?? spec.scale ?? 1))));
const pad = Math.max(0, Math.min(32, Math.round(Number(spec.pad ?? (spec.autoOutline === false || rawMode ? 0 : 1)))));
const palette = spec.palette || {};

function parseHex(hex) {
  if (typeof hex !== 'string') return null;
  let m = /^#([0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})$/i.exec(hex.trim());
  if (!m) return null;
  let s = m[1];
  if (s.length === 3) s = s.split('').map((c) => c + c).join('');
  if (s.length === 6) s += 'ff';
  return [
    parseInt(s.slice(0, 2), 16),
    parseInt(s.slice(2, 4), 16),
    parseInt(s.slice(4, 6), 16),
    parseInt(s.slice(6, 8), 16),
  ];
}

// Chuẩn hóa danh sách frame & layer
let rawFrames = [];
if (Array.isArray(spec.frames) && spec.frames.length) {
  rawFrames = spec.frames;
} else if (Array.isArray(spec.layers) && spec.layers.length) {
  rawFrames = [{ clip: spec.clip || spec.name || 'idle', direction: spec.direction || '', anim: spec.anim || '', layers: spec.layers }];
} else if (Array.isArray(spec.grid)) {
  rawFrames = [{ clip: spec.clip || spec.name || 'idle', direction: spec.direction || '', anim: spec.anim || '', grid: spec.grid }];
} else {
  console.error('Lỗi: file input cần có "grid", "layers", hoặc "frames".');
  process.exit(1);
}

const errors = [];
const warnings = [];
let gridW = 0;
let gridH = 0;

for (let fi = 0; fi < rawFrames.length; fi++) {
  const fr = rawFrames[fi];
  const layers = Array.isArray(fr.layers) ? fr.layers : [{ name: 'Artwork', grid: fr.grid }];
  for (let li = 0; li < layers.length; li++) {
    const la = layers[li];
    if (!Array.isArray(la.grid) || !la.grid.length) {
      errors.push(`Frame ${fi + 1} layer "${la.name || li + 1}": thiếu grid.`);
      continue;
    }
    if (!gridH) gridH = la.grid.length;
    if (la.grid.length !== gridH) {
      errors.push(`Frame ${fi + 1} layer "${la.name || li + 1}": chiều cao ${la.grid.length} khác ${gridH}.`);
    }
    for (let y = 0; y < la.grid.length; y++) {
      const row = String(la.grid[y]);
      if (!gridW) gridW = row.length;
      if (row.length !== gridW) {
        errors.push(`Frame ${fi + 1} layer "${la.name || li + 1}" dòng ${y}: dài ${row.length} khác ${gridW}.`);
      }
      for (let x = 0; x < row.length; x++) {
        const ch = row[x];
        if (ch === '.' || ch === ' ') continue;
        if (!(ch in palette)) {
          errors.push(`Frame ${fi + 1} dòng ${y} cột ${x}: ký tự "${ch}" chưa có trong palette.`);
        } else if (palette[ch] !== null && !parseHex(palette[ch])) {
          errors.push(`Palette "${ch}": màu "${palette[ch]}" không hợp lệ (#RRGGBB).`);
        }
      }
    }
  }
}

if (errors.length) {
  if (jsonMode) console.log(JSON.stringify({ ok: false, errors: errors.slice(0, 30) }));
  else errors.slice(0, 30).forEach((e) => console.error('ERROR:', e));
  process.exit(1);
}

const outW = (gridW + pad * 2) * scale;
const outH = (gridH + pad * 2) * scale;
const usedTokens = new Set();

function gridToCommands(grid) {
  const cmds = [];
  for (let y = 0; y < grid.length; y++) {
    const row = String(grid[y]);
    let x = 0;
    while (x < row.length) {
      const ch = row[x];
      if (ch === '.' || ch === ' ' || palette[ch] == null) {
        x++;
        continue;
      }
      let end = x + 1;
      while (end < row.length && row[end] === ch) end++;
      usedTokens.add(ch);
      const color = palette[ch];
      cmds.push({
        type: 'rect',
        x: (x + pad) * scale,
        y: (y + pad) * scale,
        w: (end - x) * scale,
        h: scale,
        color,
        fill: true,
      });
      x = end;
    }
  }
  return cmds;
}

const outFrames = rawFrames.map((fr) => {
  const srcLayers = Array.isArray(fr.layers) ? fr.layers : [{ name: 'Artwork', grid: fr.grid }];
  const layers = srcLayers.map((la) => ({
    name: la.name || 'Artwork',
    visible: la.visible !== false,
    opacity: la.opacity ?? 1,
    ...(la.blend ? { blend: la.blend } : {}),
    commands: gridToCommands(la.grid),
  }));
  const f = {
    clip: fr.clip || spec.clip || spec.name || 'idle',
    ...(fr.direction ? { direction: fr.direction } : {}),
    ...(fr.anim ? { anim: fr.anim } : {}),
    layers,
  };
  return f;
});

// Tính footY để đặt anchor mặc định ở đáy giữa bàn chân
let maxY = -1;
for (const fr of rawFrames) {
  const srcLayers = Array.isArray(fr.layers) ? fr.layers : [{ grid: fr.grid }];
  for (const la of srcLayers) {
    for (let y = 0; y < la.grid.length; y++) {
      const row = String(la.grid[y]);
      for (let x = 0; x < row.length; x++) {
        const ch = row[x];
        if (ch !== '.' && ch !== ' ' && palette[ch] != null) maxY = Math.max(maxY, y);
      }
    }
  }
}

const anchor = spec.anchor
  ? { x: Math.round(spec.anchor.x * scale), y: Math.round(spec.anchor.y * scale) }
  : { x: Math.floor(outW / 2), y: maxY >= 0 ? Math.min(outH - 1, (maxY + pad + 1) * scale - 1) : outH - 1 };

const autoOutline = rawMode ? false : (spec.autoOutline !== undefined ? spec.autoOutline : '#1a1426');

const output = {
  format: 'sprite-agent',
  style: spec.style || 'pixel-art',
  name: spec.name || path.basename(inputPath, path.extname(inputPath)).replace(/\.ascii$/i, ''),
  width: outW,
  height: outH,
  fps: Number(spec.fps) || 6,
  anchor,
  tileable: !!spec.tileable,
  autoOutline,
  celShade: false,
  innerOutline: false,
  rimLight: false,
  groundShadow: !!spec.groundShadow,
  pixelPerfect: spec.pixelPerfect !== undefined ? !!spec.pixelPerfect : true,
  ...(spec.kind || spec.designSpec ? { designSpec: { ...(spec.designSpec || {}), ...(spec.kind ? { kind: spec.kind } : {}) } } : {}),
  frames: outFrames,
};

fs.mkdirSync(path.dirname(path.resolve(outPath)), { recursive: true });
fs.writeFileSync(outPath, JSON.stringify(output, null, 2), 'utf8');

// Xuất PNG xem nhanh (phóng 4× trên nền caro tối, kèm autoOutline đơn giản nếu bật)
if (previewPath) {
  const pvScale = Math.max(1, Math.min(8, Math.floor(256 / Math.max(outW, outH)) || 1));
  const cols = Math.min(outFrames.length, 4);
  const rows = Math.ceil(outFrames.length / cols);
  const gap = 8;
  const cellW = outW * pvScale;
  const cellH = outH * pvScale;
  const imgW = cols * cellW + (cols + 1) * gap;
  const imgH = rows * cellH + (rows + 1) * gap;
  const rgba = new Uint8ClampedArray(imgW * imgH * 4);
  const outlineRGB = typeof autoOutline === 'string' ? parseHex(autoOutline) : null;

  // Nền ngoài
  for (let i = 0; i < imgW * imgH; i++) {
    rgba[i * 4] = 24;
    rgba[i * 4 + 1] = 26;
    rgba[i * 4 + 2] = 36;
    rgba[i * 4 + 3] = 255;
  }

  for (let fi = 0; fi < outFrames.length; fi++) {
    const fr = outFrames[fi];
    const buf = new Uint8ClampedArray(outW * outH * 4);
    for (const la of fr.layers) {
      if (la.visible === false) continue;
      for (const c of la.commands) {
        if (c.type !== 'rect') continue;
        const col = parseHex(c.color);
        if (!col) continue;
        for (let yy = c.y; yy < c.y + c.h; yy++) {
          for (let xx = c.x; xx < c.x + c.w; xx++) {
            if (xx < 0 || yy < 0 || xx >= outW || yy >= outH) continue;
            const o = (yy * outW + xx) * 4;
            buf[o] = col[0]; buf[o + 1] = col[1]; buf[o + 2] = col[2]; buf[o + 3] = col[3];
          }
        }
      }
    }
    if (outlineRGB) {
      const base = new Uint8ClampedArray(buf);
      for (let y = 0; y < outH; y++) {
        for (let x = 0; x < outW; x++) {
          const o = (y * outW + x) * 4;
          if (base[o + 3] > 0) continue;
          const adj =
            (x > 0 && base[(y * outW + x - 1) * 4 + 3] > 0) ||
            (x + 1 < outW && base[(y * outW + x + 1) * 4 + 3] > 0) ||
            (y > 0 && base[((y - 1) * outW + x) * 4 + 3] > 0) ||
            (y + 1 < outH && base[((y + 1) * outW + x) * 4 + 3] > 0);
          if (adj) {
            buf[o] = outlineRGB[0]; buf[o + 1] = outlineRGB[1]; buf[o + 2] = outlineRGB[2]; buf[o + 3] = 255;
          }
        }
      }
    }
    const cx0 = gap + (fi % cols) * (cellW + gap);
    const cy0 = gap + Math.floor(fi / cols) * (cellH + gap);
    for (let y = 0; y < outH; y++) {
      for (let x = 0; x < outW; x++) {
        const o = (y * outW + x) * 4;
        const checker = ((x >> 1) + (y >> 1)) & 1 ? 42 : 52;
        const r = buf[o + 3] > 0 ? buf[o] : checker;
        const g = buf[o + 3] > 0 ? buf[o + 1] : checker + 2;
        const b = buf[o + 3] > 0 ? buf[o + 2] : checker + 10;
        for (let sy = 0; sy < pvScale; sy++) {
          for (let sx = 0; sx < pvScale; sx++) {
            const po = ((cy0 + y * pvScale + sy) * imgW + (cx0 + x * pvScale + sx)) * 4;
            rgba[po] = r; rgba[po + 1] = g; rgba[po + 2] = b; rgba[po + 3] = 255;
          }
        }
      }
    }
  }
  fs.mkdirSync(path.dirname(path.resolve(previewPath)), { recursive: true });
  fs.writeFileSync(previewPath, encodePNG(rgba, imgW, imgH));
}

const totalCmds = outFrames.reduce((s, f) => s + f.layers.reduce((a, l) => a + l.commands.length, 0), 0);
const summary = {
  ok: true,
  input: path.basename(inputPath),
  output: outPath,
  ...(previewPath ? { preview: previewPath } : {}),
  grid: [gridW, gridH],
  canvas: [outW, outH],
  scale,
  pad,
  frames: outFrames.length,
  colors: usedTokens.size,
  commands: totalCmds,
  warnings,
};

if (jsonMode) console.log(JSON.stringify(summary));
else {
  console.log(`OK  ${summary.input} (${gridW}×${gridH} → ${outW}×${outH}, ${scale}×, ${outFrames.length} frame, ${usedTokens.size} màu, ${totalCmds} lệnh RLE)`);
  console.log(`JSON: ${outPath}`);
  if (previewPath) console.log(`PNG : ${previewPath}`);
}
