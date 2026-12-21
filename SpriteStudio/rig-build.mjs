#!/usr/bin/env node
// rig-build.mjs — Trình đóng gói rig bộ phận rời v1.1 (part-atlas + auto-trim/dedupe + joint QA + pose preview + Godot 4 8-dir rig)
// Tương thích Node 18+, 0 dependency ngoài Node, chạy nhẹ RAM trên Android/Termux.
import fs from 'fs';
import path from 'path';
import crypto from 'crypto';
import { fileURLToPath } from 'url';
import { encodePNG, decodePNG, drawDigits } from './lib/png.mjs';
import { ANGLES8, validateBlueprint, boneOrder, expandClips, pickClip, composeFrame, pivotCanvas, floatingIslands, partAt } from './lib/rig.mjs';
import { motionLint, fmtMotion } from './lib/motion.mjs';
import { encodeGif } from './lib/gif.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const args = process.argv.slice(2);
const has = k => args.includes(k);
const arg = k => {
  const i = args.indexOf(k);
  return i >= 0 && i + 1 < args.length && !args[i + 1].startsWith('--') ? args[i + 1] : null;
};

if (has('--help') || has('-h') || !args.length) {
  console.log([
    'Dùng: node rig-build.mjs --blueprint <blueprint.json> --parts <dir> [--out <dir>] [tùy chọn]',
    '  --blueprint <file>   File blueprint.json định nghĩa palette, parts, pivot, angles',
    '  --parts <dir>        Thư mục chứa mảnh rời: <part>_<angle>.ascii.json, .json hoặc .png (đọc trực tiếp)',
    '                       (fallback <part>.json / <part>.png nếu dùng chung 1 góc)',
    '  --out <dir>          Thư mục xuất (mặc định: ./rig_out trong thư mục chạy lệnh)',
    '  --pad <N>            Khoảng đệm giữa các mảnh trong atlas (mặc định: 1)',
    '  --scale <N>          Phóng preview_assembly.png / preview_poses.png (mặc định: 3)',
    '  --no-trim            Tắt auto-trim vùng trong suốt khi xếp atlas',
    '  --no-dedupe          Tắt gộp các mảnh trùng pixel trong atlas',
    '  --preview-pose       Xuất thêm preview_poses.png (xoay thử khớp kiểm hở/rách viền)',
    '  --poses <file.json>  File pose tùy chỉnh cho --preview-pose',
    '  --godot              Xuất RigPartBillboard.gd (8 hướng + zByAngle + pivot offset) & RigAssembly.tscn',
    '  --anims <file.json>  File .anims.json xuất AnimationPlayer phân cấp vào RigAssembly.tscn (và nướng thành clip để preview/sheet)',
    '  --sheets             Xuất sheet_<clip>.png (hàng = 8 góc, cột = frame) + preview_<clip>.png (ghép XƯƠNG cha→con thật)',
    '  --fps <N>            fps khi nướng .anims.json thành frame (mặc định 12)',
    '  --anim-angles S,E    Góc dùng cho preview clip & kiểm khớp hở trong clip (mặc định S,E)',
  '  --pixel-size <N>     pixel_size cho Sprite3D trong RigAssembly.tscn (mặc định: 0.03125)',
    '  --no-gif             Không xuất preview_<clip>_<góc>.gif (mặc định có GIF khi có clip)',
    '  --init               Tạo bundle.parts.json (khung trống đúng size từng mảnh) trong --parts + in bảng size/pivot/palette 1 ký tự rồi thoát',
    '  --json               In kết quả JSON NÉN (issues[] là chuỗi ngắn "W CODE part góc: lỗi -> cách sửa"); --full = in đủ, không cắt'
  ].join('\n'));
  process.exit(has('--help') || has('-h') ? 0 : 2);
}

const bpPath = arg('--blueprint');
const partsDir = arg('--parts');
const outDir = path.resolve(arg('--out') || 'rig_out');
const pad = Math.max(0, Math.min(8, parseInt(arg('--pad') || '1', 10) || 1));
const previewScale = Math.max(1, Math.min(8, parseInt(arg('--scale') || '3', 10) || 3));
const pixelSize = Math.max(0.001, Math.min(1.0, parseFloat(arg('--pixel-size') || '0.03125') || 0.03125));
const doTrim = !has('--no-trim');
const doDedupe = !has('--no-dedupe');
const jsonMode = has('--json');
const emitGodot = has('--godot');
const posesPath = arg('--poses');
const emitPosePreview = has('--preview-pose') || Boolean(posesPath);
const animsPath = arg('--anims');
const emitSheets = has('--sheets');
const emitGif = !has('--no-gif');
const fullReport = has('--full');
const cap = fullReport ? Infinity : 12;

if (!bpPath || !fs.existsSync(bpPath)) {
  const msg = `Không tìm thấy file blueprint: ${bpPath || '(chưa truyền --blueprint)'}`;
  if (jsonMode) console.log(JSON.stringify({ ok: false, error: msg }));
  else console.error('ERR ', msg);
  process.exit(2);
}
if (!partsDir || (!fs.existsSync(partsDir) && !has('--init'))) {
  const msg = `Không tìm thấy thư mục parts: ${partsDir || '(chưa truyền --parts)'}`;
  if (jsonMode) console.log(JSON.stringify({ ok: false, error: msg }));
  else console.error('ERR ', msg);
  process.exit(2);
}

const bp = JSON.parse(fs.readFileSync(bpPath, 'utf8'));
const angles = Array.isArray(bp.angles) && bp.angles.length ? bp.angles : ['S'];
const mirrorAngles = bp.mirrorAngles || {};
const parts = Array.isArray(bp.parts) ? bp.parts : [];
const canvasW = bp.canvas?.width || 64;
const canvasH = bp.canvas?.height || 64;
const anchor = bp.canvas?.anchor || [Math.floor(canvasW / 2), canvasH - 6];

// --init: khung bundle trống đúng size + bảng tóm tắt (AI không phải tự tính size/pivot)
if (has('--init')) {
  fs.mkdirSync(partsDir, { recursive: true });
  const used = new Set(['.', ' ']), tok = {}, legend = [];
  const pool = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ';
  const digits = '0123456789';
  for (const [name, hex] of Object.entries(bp.palette || {})) {
    if (typeof hex !== 'string' || !/^#/.test(hex)) continue;
    const m = /^(.*?)_(sh|hi)$/.exec(name), base = (m ? m[1] : name).replace(/[^A-Za-z0-9]/g, '') || 'x';
    const cands = m && m[2] === 'sh' ? [base[0].toUpperCase()] : m && m[2] === 'hi' ? [...digits] : [base[0].toLowerCase()];
    const c = [...cands, ...base.toLowerCase(), ...base.toUpperCase(), ...pool].find(ch => !used.has(ch));
    if (!c) break;
    used.add(c); tok[c] = hex; legend.push(`${c}=${name}`);
  }
  const scaffold = { palette: tok, ...(bp.palette?.ink ? { autoOutline: bp.palette.ink } : {}), parts: {} };
  const table = [];
  for (const part of parts) {
    const [w, h] = part.size || [16, 16];
    scaffold.parts[part.id] = Array.from({ length: h }, () => '.'.repeat(w));
    table.push(`${part.id} ${w}x${h} piv[${(part.pivot || [])}] ${part.parent ? 'cha=' + part.parent : 'gốc'}${part.drawHint ? ' | ' + part.drawHint : ''}`);
  }
  const bpath = path.join(partsDir, 'bundle.parts.json');
  if (fs.existsSync(bpath) && !has('--force')) {
    console.error(`ERR  ${bpath} đã có (thêm --force để ghi đè).`);
    process.exit(1);
  }
  fs.writeFileSync(bpath, JSON.stringify(scaffold, null, 1));
  console.log(`INIT ${bpath}: ${parts.length} mảnh, góc ${angles.join('/')}. Vẽ rows bằng ký tự palette ('.'=trong). Khóa "<id>" dùng chung mọi góc; thêm "<id>_<góc>" (vd head_E) để vẽ riêng góc đó.`);
  console.log('PALETTE ' + legend.join(' '));
  table.forEach(t => console.log(t));
  process.exit(0);
}

// Bundle: nhiều mảnh trong 1 file *.parts.json (1 lần ghi thay vì 15–75 file)
const bundleParts = new Map();
let bundlePalette = {}, bundleOutline = null;
if (fs.existsSync(partsDir)) {
  for (const f of fs.readdirSync(partsDir).filter(x => /\.parts\.json$/i.test(x)).sort()) {
    const j = JSON.parse(fs.readFileSync(path.join(partsDir, f), 'utf8').replace(/^\uFEFF/, ''));
    Object.assign(bundlePalette, j.palette || {});
    if (typeof j.autoOutline === 'string') bundleOutline = j.autoOutline;
    for (const [k, v] of Object.entries(j.parts || {})) bundleParts.set(k, v);
  }
}

// Nạp renderer dùng chung từ lib/renderer.js (hỗ trợ render trực tiếp file part .json của Sprite Studio)
let __renderer = null;
function getRenderer() {
  if (__renderer) return __renderer;
  const rendererPath = path.join(here, 'lib', 'renderer.js');
  const src = fs.readFileSync(rendererPath, 'utf8');
  const blk = src.slice(src.indexOf('/*RS*/'), src.indexOf('/*RE*/'));
  __renderer = new Function(blk + ';return{ht,__comp,__compLayers,__post,__xfMat}')();
  return __renderer;
}

function renderPartJson(partSpec, targetW, targetH, sharedPalette) {
  const { ht, __compLayers, __post } = getRenderer();
  const w = partSpec.width || targetW;
  const h = partSpec.height || targetH;
  const pal = Object.assign({}, sharedPalette || {}, partSpec.palette || {});
  const dfs = partSpec.defs || {};
  const pp = partSpec.pixelPerfect !== undefined ? !!partSpec.pixelPerfect : true;
  const frameObj = (partSpec.frames && partSpec.frames[0]) || {};
  const rawLayers = Array.isArray(partSpec.layers) && partSpec.layers.length
    ? partSpec.layers
    : (Array.isArray(frameObj.layers) && frameObj.layers.length
      ? frameObj.layers
      : [{ name: 'base', commands: partSpec.commands || frameObj.commands || partSpec.draw || [] }]);

  const rendered = rawLayers.map(ly => {
    const wr = [];
    const px = ht(ly.commands || ly.draw || [], w, h, dfs, 0, wr, pal, pp, false, void 0, null, { frameIndex: 0, frameCount: 1, phase: ly.wavePhase });
    if (wr.length && !jsonMode) wr.forEach(m => console.log('WARN', m));
    return { pixels: px, opacity: ly.opacity ?? 1, blend: ly.blend || 'normal', visible: ly.visible !== false };
  });
  let buf = __compLayers(rendered, w, h);

  let ao = partSpec.autoOutline !== undefined ? partSpec.autoOutline : (pal.ink || false);
  if (typeof ao === 'string' && ao.startsWith('$') && pal[ao.slice(1)]) ao = pal[ao.slice(1)];
  if (typeof __post === 'function' && ao) {
    const out = __post(buf, w, h, {
      autoOutline: ao,
      innerOutline: partSpec.innerOutline ?? false,
      celShade: partSpec.celShade,
      rimLight: partSpec.rimLight,
      palette: pal
    }, false);
    if (out) buf = out;
  }
  return { rgba: new Uint8Array(buf.buffer, buf.byteOffset, buf.byteLength), width: w, height: h };
}

function renderAsciiPart(spec, fallbackW, fallbackH, bpPalette) {
  const pal = Object.assign({}, bpPalette || {}, spec.palette || {});
  const grid = spec.grid || [];
  const gh = grid.length || fallbackH;
  const gw = grid.reduce((m, r) => Math.max(m, String(r).length), 0) || fallbackW;
  const scale = Math.max(1, Math.min(8, Math.round(Number(spec.scale ?? 1))));
  const pad = Math.max(0, Math.round(Number(spec.pad ?? 0)));
  const w = Number(spec.width) || (gw + pad * 2) * scale;
  const h = Number(spec.height) || (gh + pad * 2) * scale;
  const buf = new Uint8Array(w * h * 4);
  const parseHex = hex => {
    if (typeof hex !== 'string') return null;
    const m = /^#([0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})$/i.exec(hex.trim());
    if (!m) return null;
    let s = m[1];
    if (s.length === 3) s = s.split('').map(c => c + c).join('');
    if (s.length === 6) s += 'ff';
    return [parseInt(s.slice(0, 2), 16), parseInt(s.slice(2, 4), 16), parseInt(s.slice(4, 6), 16), parseInt(s.slice(6, 8), 16)];
  };
  for (let y = 0; y < grid.length; y++) {
    const row = String(grid[y]);
    for (let x = 0; x < row.length; x++) {
      const ch = row[x];
      if (ch === '.' || ch === ' ') continue;
      const col = parseHex(pal[ch]);
      if (!col) continue;
      for (let sy = 0; sy < scale; sy++) {
        for (let sx = 0; sx < scale; sx++) {
          const px = (x + pad) * scale + sx;
          const py = (y + pad) * scale + sy;
          if (px < 0 || py < 0 || px >= w || py >= h) continue;
          const o = (py * w + px) * 4;
          buf[o] = col[0]; buf[o + 1] = col[1]; buf[o + 2] = col[2]; buf[o + 3] = col[3];
        }
      }
    }
  }
  const aoCol = typeof spec.autoOutline === 'string' ? parseHex(spec.autoOutline) : null;
  if (aoCol) {
    const base = new Uint8Array(buf);
    for (let y = 0; y < h; y++) {
      for (let x = 0; x < w; x++) {
        const o = (y * w + x) * 4;
        if (base[o + 3] > 0) continue;
        const adj =
          (x > 0 && base[(y * w + x - 1) * 4 + 3] > 0) ||
          (x + 1 < w && base[(y * w + x + 1) * 4 + 3] > 0) ||
          (y > 0 && base[((y - 1) * w + x) * 4 + 3] > 0) ||
          (y + 1 < h && base[((y + 1) * w + x) * 4 + 3] > 0);
        if (adj) {
          buf[o] = aoCol[0]; buf[o + 1] = aoCol[1]; buf[o + 2] = aoCol[2]; buf[o + 3] = 255;
        }
      }
    }
  }
  return { rgba: buf, width: w, height: h };
}

function tryFiles(part, angle, candidates) {
  for (const name of candidates) {
    const p = path.join(partsDir, name);
    if (!fs.existsSync(p)) continue;
    if (name.endsWith('.png')) {
      const raw = decodePNG(fs.readFileSync(p));
      return {
        source: name,
        fallback: !name.includes(`_${angle}.`),
        width: raw.width,
        height: raw.height,
        rgba: raw.data instanceof Uint8Array ? raw.data : new Uint8Array(raw.data)
      };
    }
    const spec = JSON.parse(fs.readFileSync(p, 'utf8'));
    const rendered = Array.isArray(spec.grid) ? renderAsciiPart(spec, part.size?.[0] || 32, part.size?.[1] || 32, bp.palette) : renderPartJson(spec, part.size?.[0] || 32, part.size?.[1] || 32, bp.palette);
    return { source: name, fallback: !name.includes(`_${angle}.`), width: rendered.width, height: rendered.height, rgba: rendered.rgba };
  }
  return null;
}

function tryBundle(part, angle, key) {
  if (!bundleParts.has(key)) return null;
  const v = bundleParts.get(key);
  const spec = Array.isArray(v) ? { grid: v } : { ...v };
  if (spec.autoOutline === undefined && bundleOutline) spec.autoOutline = bundleOutline;
  const rendered = renderAsciiPart(spec, part.size?.[0] || 32, part.size?.[1] || 32, Object.assign({}, bp.palette, bundlePalette));
  return { source: `bundle:${key}`, fallback: key !== `${part.id}_${angle}`, width: rendered.width, height: rendered.height, rgba: rendered.rgba };
}

// Ưu tiên: file riêng góc > bundle riêng góc > file chung > bundle chung
function loadPartAsset(part, angle) {
  return tryFiles(part, angle, [`${part.id}_${angle}.png`, `${part.id}_${angle}.ascii.json`, `${part.id}_${angle}.json`])
    || tryBundle(part, angle, `${part.id}_${angle}`)
    || tryFiles(part, angle, [`${part.id}.png`, `${part.id}.ascii.json`, `${part.id}.json`])
    || tryBundle(part, angle, part.id);
}

function computeBBox(rgba, w, h) {
  let minX = w, minY = h, maxX = -1, maxY = -1, count = 0;
  for (let y = 0; y < h; y++) {
    for (let x = 0; x < w; x++) {
      if (rgba[(y * w + x) * 4 + 3] > 0) {
        count++;
        if (x < minX) minX = x;
        if (y < minY) minY = y;
        if (x > maxX) maxX = x;
        if (y > maxY) maxY = y;
      }
    }
  }
  return count ? { minX, minY, maxX, maxY, count } : null;
}

function cropRGBA(src, sw, sh, minX, minY, tw, th) {
  const out = new Uint8Array(tw * th * 4);
  for (let y = 0; y < th; y++) {
    const sStart = ((minY + y) * sw + minX) * 4;
    out.set(src.subarray(sStart, sStart + tw * 4), y * tw * 4);
  }
  return out;
}

function findNearestOpaque(rgba, w, h, px, py) {
  let best = null;
  let bestDist2 = Infinity;
  for (let y = 0; y < h; y++) {
    for (let x = 0; x < w; x++) {
      if (rgba[(y * w + x) * 4 + 3] > 0) {
        const dx = x - px, dy = y - py;
        const d2 = dx * dx + dy * dy;
        if (d2 < bestDist2) {
          bestDist2 = d2;
          best = [x, y];
        }
      }
    }
  }
  return best ? { point: best, dist: Math.sqrt(bestDist2) } : null;
}

function blit(dst, dw, dh, src, sw, sh, dx, dy, flipX = false) {
  for (let sy = 0; sy < sh; sy++) {
    const ty = dy + sy;
    if (ty < 0 || ty >= dh) continue;
    for (let sx = 0; sx < sw; sx++) {
      const sxi = flipX ? (sw - 1 - sx) : sx;
      const si = (sy * sw + sxi) * 4;
      const sa = src[si + 3];
      if (sa === 0) continue;
      const tx = dx + sx;
      if (tx < 0 || tx >= dw) continue;
      const di = (ty * dw + tx) * 4;
      const da = dst[di + 3];
      if (sa === 255 || da === 0) {
        dst[di] = src[si];
        dst[di + 1] = src[si + 1];
        dst[di + 2] = src[si + 2];
        dst[di + 3] = sa;
      } else {
        const a = sa / 255;
        const ia = 1 - a;
        dst[di] = Math.round(src[si] * a + dst[di] * ia);
        dst[di + 1] = Math.round(src[si + 1] * a + dst[di + 1] * ia);
        dst[di + 2] = Math.round(src[si + 2] * a + dst[di + 2] * ia);
        dst[di + 3] = Math.min(255, Math.round(sa + da * ia));
      }
    }
  }
}

function drawCrosshair(rgba, w, h, cx, cy, col) {
  for (let d = -2; d <= 2; d++) {
    for (const [px, py] of [[cx + d, cy], [cx, cy + d]]) {
      if (px >= 0 && px < w && py >= 0 && py < h) {
        const i = (py * w + px) * 4;
        rgba[i] = col[0]; rgba[i + 1] = col[1]; rgba[i + 2] = col[2]; rgba[i + 3] = 255;
      }
    }
  }
}

// Font 3x5 tối thiểu cho nhãn hướng (N/S/E/W)
const DIR_FONT = {
  N: ['101', '111', '111', '101', '101'],
  S: ['111', '100', '111', '001', '111'],
  E: ['111', '100', '110', '100', '111'],
  W: ['101', '101', '111', '111', '101']
};
function drawLabel(rgba, w, h, text, ox, oy, col) {
  let x = ox;
  for (const ch of text.toUpperCase()) {
    const g = DIR_FONT[ch];
    if (g) {
      for (let r = 0; r < 5; r++) {
        for (let c = 0; c < 3; c++) {
          if (g[r][c] === '1') {
            const px = x + c, py = oy + r;
            if (px >= 0 && px < w && py >= 0 && py < h) {
              const i = (py * w + px) * 4;
              rgba[i] = col[0]; rgba[i + 1] = col[1]; rgba[i + 2] = col[2]; rgba[i + 3] = 255;
            }
          }
        }
      }
      x += 4;
    } else if (ch >= '0' && ch <= '9') {
      drawDigits(rgba, w, h, ch, x, oy, col);
      x += 4;
    } else {
      x += 3;
    }
  }
}

// 1. Nạp & kiểm tra từng mảnh theo từng góc
const entries = [];
const warnings = [];
const issues = [];
const missing = [];

function addIssue(severity, code, partId, angle, message, suggestion = null) {
  issues.push({ severity, code, part: partId, angle, message, ...(suggestion ? { suggestion } : {}) });
  if (severity === 'warn' || severity === 'error') warnings.push(`[${code}] ${message}`);
}

{
  const bpCheck = validateBlueprint(bp);
  if (bpCheck.errors.length) {
    const msg = 'Blueprint lỗi: ' + bpCheck.errors.join('; ');
    if (jsonMode) console.log(JSON.stringify({ ok: false, error: msg, errors: bpCheck.errors }));
    else console.error('ERR ', msg);
    process.exit(1);
  }
  bpCheck.warnings.forEach(w => addIssue('warn', 'BLUEPRINT', null, null, w));
}

for (const part of parts) {
  for (const angle of angles) {
    const asset = loadPartAsset(part, angle);
    if (!asset) {
      missing.push(`${part.id}_${angle}`);
      continue;
    }
    const bbox = computeBBox(asset.rgba, asset.width, asset.height);
    if (!bbox) {
      addIssue('error', 'EMPTY_PART', part.id, angle, `Mảnh trống (0 pixel): ${part.id}_${angle} (${asset.source})`);
    }
    const expectedW = part.size?.[0];
    const expectedH = part.size?.[1];
    if (expectedW && expectedH && (asset.width !== expectedW || asset.height !== expectedH)) {
      addIssue('warn', 'SIZE_MISMATCH', part.id, angle,
        `Lệch kích thước ${part.id}_${angle}: thực tế ${asset.width}x${asset.height}, blueprint ${expectedW}x${expectedH}`,
        `Cập nhật size: [${asset.width}, ${asset.height}] hoặc sửa canvas mảnh`);
    }

    // Kiểm tra pivot
    const pivX = part.pivot?.[0] ?? Math.floor(asset.width / 2);
    const pivY = part.pivot?.[1] ?? 0;
    if (pivX < 0 || pivX >= asset.width || pivY < 0 || pivY >= asset.height) {
      addIssue('error', 'PIVOT_OUT_OF_BOUNDS', part.id, angle,
        `Pivot [${pivX}, ${pivY}] nằm ngoài khung ${asset.width}x${asset.height} của ${part.id}_${angle}`,
        `Đưa pivot vào khoảng [0..${asset.width - 1}, 0..${asset.height - 1}]`);
    } else if (bbox) {
      const nearest = findNearestOpaque(asset.rgba, asset.width, asset.height, pivX, pivY);
      if (nearest && nearest.dist > 2.5) {
        addIssue('warn', 'PIVOT_OFF_PIXEL', part.id, angle,
          `Pivot [${pivX}, ${pivY}] của ${part.id}_${angle} cách pixel gần nhất ${nearest.dist.toFixed(1)}px`,
          `Thử pivot: [${nearest.point[0]}, ${nearest.point[1]}]`);
      }
    }

    // Kiểm tra chạm mép (dễ bị cắt khi xoay)
    if (bbox && (bbox.minX === 0 || bbox.minY === 0 || bbox.maxX === asset.width - 1 || bbox.maxY === asset.height - 1)) {
      addIssue('warn', 'EDGE_CLIP', part.id, angle,
        `Mảnh ${part.id}_${angle} có pixel chạm sát mép canvas (min=[${bbox.minX},${bbox.minY}], max=[${bbox.maxX},${bbox.maxY}])`,
        `Chừa lề tối thiểu 1px trong mảnh để tránh bị cắt khi xoay khớp`);
    }

    // Auto-trim để xếp atlas gọn
    let packRgba = asset.rgba;
    let packW = asset.width;
    let packH = asset.height;
    let trimOffset = [0, 0];
    if (doTrim && bbox) {
      const tw = bbox.maxX - bbox.minX + 1;
      const th = bbox.maxY - bbox.minY + 1;
      if (tw < asset.width || th < asset.height) {
        packRgba = cropRGBA(asset.rgba, asset.width, asset.height, bbox.minX, bbox.minY, tw, th);
        packW = tw;
        packH = th;
        trimOffset = [bbox.minX, bbox.minY];
      }
    }
    const hash = crypto.createHash('sha1').update(packRgba).digest('hex').slice(0, 12);

    entries.push({
      part, angle, ...asset, bbox,
      packRgba, packW, packH, trimOffset, hash,
      origBytes: asset.width * asset.height * 4,
      packBytes: packW * packH * 4
    });
  }
}

if (!entries.length) {
  const msg = `Không tìm thấy mảnh ảnh/JSON nào trong ${partsDir} khớp với blueprint.`;
  if (jsonMode) console.log(JSON.stringify({ ok: false, error: msg, missing }));
  else console.error('ERR ', msg);
  process.exit(1);
}

// 1b. Kiểm tra khớp nối cha-con (JOINT_GAP) trên các góc gốc
const entryMap = new Map(entries.map(e => [`${e.part.id}:${e.angle}`, e]));
for (const angle of angles) {
  for (const part of parts) {
    if (!part.parent) continue;
    const child = entryMap.get(`${part.id}:${angle}`);
    const parent = entryMap.get(`${part.parent}:${angle}`);
    if (!child || !parent || !parent.bbox) continue;
    const cp = partAt(part, angle);
    const cOffX = cp.offset?.[0] ?? 0;
    const cOffY = cp.offset?.[1] ?? 0;
    const cPivX = cp.pivot?.[0] ?? Math.floor(child.width / 2);
    const cPivY = cp.pivot?.[1] ?? 0;
    const wpx = cOffX + cPivX;
    const wpy = cOffY + cPivY;
    const pp = partAt(parent.part, angle);
    const pOffX = pp.offset?.[0] ?? 0;
    const pOffY = pp.offset?.[1] ?? 0;
    const localX = wpx - pOffX;
    const localY = wpy - pOffY;
    const nearest = findNearestOpaque(parent.rgba, parent.width, parent.height, localX, localY);
    if (nearest && nearest.dist > 3.5) {
      const fixOffX = cOffX + (nearest.point[0] - localX);
      const fixOffY = cOffY + (nearest.point[1] - localY);
      addIssue('warn', 'JOINT_GAP', part.id, angle,
        `Khớp ${part.id} -> ${part.parent} (${angle}) hở ${nearest.dist.toFixed(1)}px`,
        `Gợi ý chỉnh offset của ${part.id}: [${fixOffX}, ${fixOffY}]`);
    }
  }
}

// 2. Xếp atlas gọn (auto-trim + dedupe + shelf-packing luỹ thừa 2)
const uniqueByHash = new Map();
const uniqueToPack = [];
let dedupeSaved = 0;

for (const e of entries) {
  const key = `${e.packW}x${e.packH}:${e.hash}`;
  if (doDedupe && uniqueByHash.has(key)) {
    e.dedupedFrom = `${uniqueByHash.get(key).part.id}_${uniqueByHash.get(key).angle}`;
    e.packRef = uniqueByHash.get(key);
    dedupeSaved++;
  } else {
    uniqueByHash.set(key, e);
    uniqueToPack.push(e);
  }
}

uniqueToPack.sort((a, b) => b.packH - a.packH || a.part.id.localeCompare(b.part.id));
const totalArea = uniqueToPack.reduce((s, e) => s + (e.packW + pad) * (e.packH + pad), 0);
let atlasW = Math.max(64, Math.ceil(Math.sqrt(totalArea * 1.25)));
atlasW = Math.max(atlasW, ...uniqueToPack.map(e => e.packW + pad * 2));
atlasW = 1 << Math.ceil(Math.log2(atlasW));

let curX = pad, curY = pad, rowH = 0;
for (const e of uniqueToPack) {
  if (curX + e.packW + pad > atlasW) {
    curX = pad;
    curY += rowH + pad;
    rowH = 0;
  }
  e.ax = curX;
  e.ay = curY;
  curX += e.packW + pad;
  rowH = Math.max(rowH, e.packH);
}
const rawH = curY + rowH + pad;
const atlasH = Math.max(32, 1 << Math.ceil(Math.log2(rawH)));
const atlasBuf = new Uint8Array(atlasW * atlasH * 4);
for (const e of uniqueToPack) {
  blit(atlasBuf, atlasW, atlasH, e.packRgba, e.packW, e.packH, e.ax, e.ay, false);
}
for (const e of entries) {
  if (e.packRef) {
    e.ax = e.packRef.ax;
    e.ay = e.packRef.ay;
  }
}

const origTotalBytes = entries.reduce((s, e) => s + e.origBytes, 0);
const packedTotalBytes = uniqueToPack.reduce((s, e) => s + e.packBytes, 0);

fs.mkdirSync(outDir, { recursive: true });
const atlasPath = path.join(outDir, 'atlas.png');
fs.writeFileSync(atlasPath, encodePNG(atlasBuf, atlasW, atlasH));

// 3. Xuất rig.json v1.1 (metadata chuẩn cho Godot 4 & Sprite Studio)
const angleMap = {};
for (const a of angles) angleMap[a] = { source: a, flipX: false };
for (const [mir, src] of Object.entries(mirrorAngles)) {
  if (angles.includes(src)) angleMap[mir] = { source: src, flipX: true };
}

const regionGeom = e => {
  const pa = partAt(e.part, e.angle);
  const offset = pa.offset || [0, 0], pivot = pa.pivot || [Math.floor(e.width / 2), 0];
  return { offset, pivot, joint: pivotCanvas({ offset, pivot }) };
};
const partRegions = {};
for (const e of entries) {
  if (!partRegions[e.part.id]) {
    partRegions[e.part.id] = {
      parent: e.part.parent || null,
      slot: e.part.slot || e.part.id,
      size: [e.width, e.height],
      pivot: e.part.pivot || [Math.floor(e.width / 2), 0],
      offset: e.part.offset || [0, 0],
      joint: pivotCanvas({ offset: e.part.offset || [0, 0], pivot: e.part.pivot || [Math.floor(e.width / 2), 0] }),
      z: e.part.z ?? 0,
      zByAngle: e.part.zByAngle || {},
      regions: {}
    };
  }
  partRegions[e.part.id].regions[e.angle] = {
    rect: [e.ax, e.ay, e.packW, e.packH],
    origSize: [e.width, e.height],
    trimOffset: e.trimOffset,
    fallback: e.fallback,
    source: e.source,
    pixels: e.bbox?.count || 0,
    ...regionGeom(e),
    ...(e.dedupedFrom ? { dedupedFrom: e.dedupedFrom } : {})
  };
}


// 3b. Clip: nướng animation (--anims .anims.json hoặc blueprint.clips) thành pose từng frame.
// Ghép XƯƠNG cha→con thật (con đi theo cha, xoay quanh khớp) — dùng cho preview/sheet & RigCharacter.gd.
const assetsMap = new Map(entries.map(e => [`${e.part.id}:${e.angle}`, e]));
const allAnglesOrdered = ANGLES8.filter(a => angleMap[a]).concat(Object.keys(angleMap).filter(a => !ANGLES8.includes(a)));

function evalAnimFn(spec, phase, lag) {
  if (typeof spec === 'number') return spec;
  if (!spec || typeof spec !== 'object') return 0;
  const base = Number(spec.base ?? (spec.baseSide ? spec.baseSide * 0.5 : 0));
  const amp = Number(spec.amp ?? 0);
  switch (spec.fn) {
    case 'sin': return base + amp * Math.sin(phase);
    case 'cos': return base + amp * Math.cos(phase);
    case 'sinLag': return base + amp * Math.sin(phase - 0.7 * lag);
    case 'sinLag2': return base + amp * Math.sin(phase - 1.4 * lag);
    case 'negAbsSin': return base - amp * Math.abs(Math.sin(phase));
    case 'posSin': return base + amp * Math.max(0, Math.sin(phase));
    case 'posNegSin': return base + amp * Math.max(0, -Math.sin(phase));
    case 'posCos': return base + amp * Math.max(0, Math.cos(phase));
    case 'posNegCos': return base + amp * Math.max(0, -Math.cos(phase));
    default: return base;
  }
}
function interpKeys(keys, u, pick) {
  if (!keys.length) return 0;
  if (u <= keys[0].t) return pick(keys[0]);
  for (let i = 1; i < keys.length; i++) {
    if (u <= keys[i].t) {
      const a = keys[i - 1], b = keys[i], k = b.t > a.t ? (u - a.t) / (b.t - a.t) : 0;
      return pick(a) + (pick(b) - pick(a)) * k;
    }
  }
  return pick(keys[keys.length - 1]);
}
// Nướng định dạng .anims.json (keyframes | tracks) → {tên: {fps, loop, frames:[{xương:{rotate,translate}}]}}
function bakeAnims(animData, fps, ids) {
  const out = {};
  for (const [name, clip] of Object.entries(animData.clips || {})) {
    const loop = Boolean(clip.loop);
    let length, sampler;
    if (Array.isArray(clip.keyframes) && clip.keyframes.length) {
      length = Math.max(0.1, Number(clip.duration || 0.65));
      const rot = new Map(), pos = new Map();
      for (const kf of clip.keyframes) {
        const t = Math.max(0, Math.min(1, Number(kf.t || 0)));
        for (const [pid, val] of Object.entries(kf)) {
          if (pid === 't' || !ids.has(pid)) continue;
          if (typeof val === 'number') { if (!rot.has(pid)) rot.set(pid, []); rot.get(pid).push({ t, v: val }); }
          else if (val && typeof val === 'object') {
            if (val.rot !== undefined) { if (!rot.has(pid)) rot.set(pid, []); rot.get(pid).push({ t, v: Number(val.rot) || 0 }); }
            if (val.dx !== undefined || val.dy !== undefined) { if (!pos.has(pid)) pos.set(pid, []); pos.get(pid).push({ t, dx: Number(val.dx) || 0, dy: Number(val.dy) || 0 }); }
          }
        }
      }
      for (const arr of [...rot.values(), ...pos.values()]) arr.sort((a, b) => a.t - b.t);
      sampler = u => {
        const pose = {};
        for (const [pid, keys] of rot) (pose[pid] ||= {}).rotate = interpKeys(keys, u, k => k.v);
        for (const [pid, keys] of pos) (pose[pid] ||= {}).translate = [interpKeys(keys, u, k => k.dx), interpKeys(keys, u, k => k.dy)];
        return pose;
      };
    } else if (clip.tracks && typeof clip.tracks === 'object') {
      const speed = Math.max(0.2, Number(clip.speed || 4.0));
      const lag = Number(clip.secondaryLag ?? 0.8);
      length = (Math.PI * 2) / speed;
      sampler = u => {
        const pose = {}, phase = u * Math.PI * 2;
        for (const [pid, tr] of Object.entries(clip.tracks)) {
          if (!ids.has(pid)) continue;
          if (tr.rot) (pose[pid] ||= {}).rotate = evalAnimFn(tr.rot, phase, lag);
          if (tr.dx || tr.dy) (pose[pid] ||= {}).translate = [tr.dx ? evalAnimFn(tr.dx, phase, lag) : 0, tr.dy ? evalAnimFn(tr.dy, phase, lag) : 0];
        }
        return pose;
      };
    } else continue;
    const n = Math.max(2, Math.round(length * fps));
    const frames = [];
    const r3 = v => Math.round(v * 1000) / 1000;
    const roundPose = pose => { for (const v of Object.values(pose)) { if (v.rotate !== undefined) v.rotate = r3(v.rotate); if (v.translate) v.translate = v.translate.map(r3); } return pose; };
    for (let i = 0; i < n; i++) frames.push(roundPose(sampler(loop ? i / n : i / (n - 1))));
    out[name] = { fps, loop, frames };
  }
  return out;
}

const clipsOut = {};
for (const [k, v] of Object.entries(expandClips(bp))) clipsOut[k] = { fps: v.fps, loop: v.loop, frames: v.frames };
if (animsPath && fs.existsSync(animsPath)) {
  const bakeFps = Math.max(2, Math.min(60, parseInt(arg('--fps') || '12', 10) || 12));
  Object.assign(clipsOut, bakeAnims(JSON.parse(fs.readFileSync(animsPath, 'utf8')), bakeFps, new Set(parts.map(p => p.id))));
}
const baseClipNames = Object.keys(clipsOut).filter(n => !n.includes('@'));
let animAngles = (arg('--anim-angles') || '').split(',').map(x => x.trim()).filter(a => a && angleMap[a]);
if (!animAngles.length) animAngles = ['S', 'E'].filter(a => angleMap[a]);
if (!animAngles.length) animAngles = [angles[0]];

const clipFrames = {}; // clip -> angle -> [{comp,pivots}]
for (const cn of baseClipNames) {
  clipFrames[cn] = {};
  for (const a of (emitSheets ? allAnglesOrdered : animAngles)) {
    const c = pickClip(clipsOut, cn, angleMap[a].source) || clipsOut[cn];
    clipFrames[cn][a] = c.frames.map(pm => renderAssemblyCell(a, pm));
    if (animAngles.includes(a)) {
      const bad = [];
      clipFrames[cn][a].forEach((f, i) => {
        const isl = floatingIslands(f.comp, canvasW, canvasH);
        if (isl.length) bad.push([i + 1, isl[0].size]);
      });
      for (const it of motionLint(clipFrames[cn][a].map(f => f.comp), canvasW, canvasH, { clip: cn, anchorY: anchor[1], loop: c.loop, skip: ['FRAME_POP', 'LOOP_SEAM'] }).issues) {
        addIssue('warn', it.code, null, a, `clip ${cn} góc ${a}${it.frames.length ? ' f' + it.frames.join(',') : ''}: ${it.msg}`, it.fix);
      }
      if (bad.length) {
        addIssue('warn', 'CLIP_FLOATING', null, a,
          `clip ${cn} góc ${a}: frame ${bad.slice(0, 8).map(b => b[0]).join(',')}${bad.length > 8 ? '…' : ''} có mảnh tách rời (tối đa ${Math.max(...bad.map(b => b[1]))}px) — khớp bị hở khi xoay`,
          'Thêm đệm khớp tròn quanh pivot của mảnh con (ellipse), hoặc chồng mảnh lên nhau 2-3px');
      }
    }
  }
}

const rigJson = {
  format: 'sprite-studio-rig',
  version: '1.2',
  name: bp.name || 'rig_character',
  atlas: 'atlas.png',
  atlasSize: [atlasW, atlasH],
  pixelSize,
  canvas: { width: canvasW, height: canvasH, anchor },
  angles,
  angleMap,
  dedupeSaved,
  trimSavedBytes: Math.max(0, origTotalBytes - packedTotalBytes),
  order: boneOrder(parts).filter(id => partRegions[id]),
  parts: partRegions,
  clips: clipsOut
};
const rigJsonPath = path.join(outDir, 'rig.json');
fs.writeFileSync(rigJsonPath, JSON.stringify(rigJson));

// Render 1 khung cho 1 góc: ghép XƯƠNG cha→con thật (pose của cha kéo theo con, xoay quanh khớp; pose = số độ hoặc {rotate,translate,scale,...})
function renderAssemblyCell(ang, poseMap = null) {
  const mapInfo = angleMap[ang] || { source: ang, flipX: false };
  const fr = composeFrame({ parts, assets: assetsMap, poseMap: poseMap || {}, angleName: ang, mapInfo, W: canvasW, H: canvasH, anchor, xfMat: getRenderer().__xfMat });
  return { comp: fr.buf, pivots: fr.pivots };
}

function writeScaledCell(dst, pW, pH, comp, pivots, ox, oy) {
  const cellW = canvasW * previewScale;
  const cellH = canvasH * previewScale;
  const chk = Math.max(4, previewScale * 4);
  for (let y = 0; y < cellH; y++) {
    for (let x = 0; x < cellW; x++) {
      const dark = ((Math.floor(x / chk) + Math.floor(y / chk)) % 2) === 0;
      const i = ((oy + y) * pW + (ox + x)) * 4;
      dst[i] = dark ? 29 : 39; dst[i + 1] = dark ? 38 : 49; dst[i + 2] = dark ? 52 : 66; dst[i + 3] = 255;
    }
  }
  for (let y = 0; y < canvasH; y++) {
    for (let x = 0; x < canvasW; x++) {
      const si = (y * canvasW + x) * 4;
      if (comp[si + 3] === 0) continue;
      for (let sy = 0; sy < previewScale; sy++) {
        for (let sx = 0; sx < previewScale; sx++) {
          const di = ((oy + y * previewScale + sy) * pW + (ox + x * previewScale + sx)) * 4;
          dst[di] = comp[si]; dst[di + 1] = comp[si + 1]; dst[di + 2] = comp[si + 2]; dst[di + 3] = 255;
        }
      }
    }
  }
  drawCrosshair(dst, pW, pH, ox + anchor[0] * previewScale, oy + anchor[1] * previewScale, [80, 235, 220]);
  for (const [px, py] of pivots) {
    drawCrosshair(dst, pW, pH, ox + px * previewScale, oy + py * previewScale, [255, 85, 85]);
  }
}

// 4. Xuất preview_assembly.png (đủ 8 hướng + nhãn hướng + pivot đỏ + anchor xanh)
const allPreviewAngles = [...angles, ...Object.keys(mirrorAngles).filter(m => angles.includes(mirrorAngles[m]))];
const cellW = canvasW * previewScale;
const cellH = canvasH * previewScale;
const gap = 8;
const headerH = 14;
const pW = allPreviewAngles.length * (cellW + gap) + gap;
const pH = cellH + headerH + gap * 2;
const pBuf = new Uint8Array(pW * pH * 4);
for (let i = 0; i < pW * pH; i++) {
  pBuf[i * 4] = 16; pBuf[i * 4 + 1] = 22; pBuf[i * 4 + 2] = 32; pBuf[i * 4 + 3] = 255;
}

allPreviewAngles.forEach((ang, idx) => {
  const ox = gap + idx * (cellW + gap);
  const oy = gap + headerH;
  drawLabel(pBuf, pW, pH, ang, ox + 2, gap + 2, [120, 220, 220]);
  const { comp, pivots } = renderAssemblyCell(ang, null);
  writeScaledCell(pBuf, pW, pH, comp, pivots, ox, oy);
});

const previewPath = path.join(outDir, 'preview_assembly.png');
fs.writeFileSync(previewPath, encodePNG(pBuf, pW, pH));

// 4b. Tùy chọn --preview-pose: test xoay khớp kiểm hở/rách viền trước khi giao
let posePreviewPath = null;
if (emitPosePreview) {
  let poses = bp.poses || null;
  if (posesPath && fs.existsSync(posesPath)) {
    poses = JSON.parse(fs.readFileSync(posesPath, 'utf8'));
  }
  if (!poses || !Object.keys(poses).length) {
    poses = {
      idle: { armL: 6, armR: -6, cloak: 4 },
      step: { armL: -24, armR: 24, legL: 22, legR: -22, head: 3, cloak: 10 },
      swing: { armL: -18, armR: -58, legL: 16, legR: -14, head: -4, cloak: 16 }
    };
  }
  const poseNames = Object.keys(poses);
  const testAngles = ['S', 'SE', 'E'].filter(a => angles.includes(a));
  if (!testAngles.length) testAngles.push(angles[0]);

  const ppW = poseNames.length * (cellW + gap) + gap;
  const ppH = testAngles.length * (cellH + headerH + gap) + gap;
  const ppBuf = new Uint8Array(ppW * ppH * 4);
  for (let i = 0; i < ppW * ppH; i++) {
    ppBuf[i * 4] = 16; ppBuf[i * 4 + 1] = 22; ppBuf[i * 4 + 2] = 32; ppBuf[i * 4 + 3] = 255;
  }
  testAngles.forEach((ang, rIdx) => {
    const oy = gap + rIdx * (cellH + headerH + gap) + headerH;
    poseNames.forEach((pName, cIdx) => {
      const ox = gap + cIdx * (cellW + gap);
      drawLabel(ppBuf, ppW, ppH, `${ang} ${cIdx + 1}`, ox + 2, oy - headerH + 2, [255, 210, 110]);
      const { comp, pivots } = renderAssemblyCell(ang, poses[pName]);
      writeScaledCell(ppBuf, ppW, ppH, comp, pivots, ox, oy);
    });
  });
  posePreviewPath = path.join(outDir, 'preview_poses.png');
  fs.writeFileSync(posePreviewPath, encodePNG(ppBuf, ppW, ppH));
}

// 4c. Preview clip / sheet (ghép xương thật)
const clipPreviews = [], sheetFiles = [], sheetsMeta = {}, gifFiles = [];
{
  const darkFill = (buf, w, h, r, g, b) => { for (let i = 0; i < w * h; i++) { buf[i * 4] = r; buf[i * 4 + 1] = g; buf[i * 4 + 2] = b; buf[i * 4 + 3] = 255; } };
  const drawScaled = (dst, dw, src, sw, sh, ox, oy, sc) => {
    for (let y = 0; y < sh; y++) for (let x = 0; x < sw; x++) {
      const si = (y * sw + x) * 4;
      if (src[si + 3] === 0) continue;
      for (let sy = 0; sy < sc; sy++) for (let sx = 0; sx < sc; sx++) {
        const di = ((oy + y * sc + sy) * dw + (ox + x * sc + sx)) * 4;
        dst[di] = src[si]; dst[di + 1] = src[si + 1]; dst[di + 2] = src[si + 2]; dst[di + 3] = 255;
      }
    }
  };
  for (const cn of baseClipNames) {
    const c = clipsOut[cn], n = c.frames.length;
    const sc = Math.max(1, Math.min(previewScale, Math.floor(1600 / (n * canvasW)) || 1));
    const g = 4, cw = canvasW * sc, ch = canvasH * sc;
    const pW = n * (cw + g) + g, pH = animAngles.length * (ch + g) + g;
    const pb = new Uint8Array(pW * pH * 4);
    darkFill(pb, pW, pH, 29, 38, 56);
    animAngles.forEach((a, row) => (clipFrames[cn][a] || []).forEach((f, col) => {
      const ox = g + col * (cw + g), oy = g + row * (ch + g);
      drawScaled(pb, pW, f.comp, canvasW, canvasH, ox, oy, sc);
      drawDigits(pb, pW, pH, String(col + 1), ox + 1, oy + 1, [120, 220, 220, 255]);
    }));
    const fp = path.join(outDir, `preview_${cn.replace(/[^\w-]/g, '_')}.png`);
    fs.writeFileSync(fp, encodePNG(pb, pW, pH));
    clipPreviews.push(fp);
    if (emitGif) {
      for (const a of animAngles) {
        const fr = clipFrames[cn][a];
        if (!fr || fr.length < 2) continue;
        const sg = Math.max(1, previewScale), gw = canvasW * sg, gh = canvasH * sg;
        const big = fr.map(f => {
          const o = new Uint8Array(gw * gh * 4);
          for (let y = 0; y < canvasH; y++) for (let x = 0; x < canvasW; x++) {
            const si = (y * canvasW + x) * 4;
            if (f.comp[si + 3] === 0) continue;
            for (let dy = 0; dy < sg; dy++) for (let dx = 0; dx < sg; dx++) o.set(f.comp.subarray(si, si + 4), ((y * sg + dy) * gw + x * sg + dx) * 4);
          }
          return o;
        });
        const gp = path.join(outDir, `preview_${cn.replace(/[^\w-]/g, '_')}_${a}.gif`);
        fs.writeFileSync(gp, encodeGif(big, gw, gh, big.map(() => Math.max(20, Math.round(1000 / (c.fps || 12))))));
        gifFiles.push(gp);
      }
    }
    if (emitSheets) {
      const sW = n * canvasW, sH = allAnglesOrdered.length * canvasH, sb = new Uint8Array(sW * sH * 4);
      allAnglesOrdered.forEach((a, row) => (clipFrames[cn][a] || []).forEach((f, col) => {
        for (let y = 0; y < canvasH; y++) sb.set(f.comp.subarray(y * canvasW * 4, (y + 1) * canvasW * 4), ((row * canvasH + y) * sW + col * canvasW) * 4);
      }));
      const sp = path.join(outDir, `sheet_${cn.replace(/[^\w-]/g, '_')}.png`);
      fs.writeFileSync(sp, encodePNG(sb, sW, sH));
      sheetFiles.push(sp);
      sheetsMeta[cn] = { file: path.basename(sp), cell: [canvasW, canvasH], frames: n, fps: c.fps, loop: c.loop, rows: allAnglesOrdered };
    }
  }
  if (Object.keys(sheetsMeta).length) {
    rigJson.sheets = sheetsMeta;
    fs.writeFileSync(rigJsonPath, JSON.stringify(rigJson));
  }
}

// 5. Tùy chọn --godot: xuất RigPartBillboard.gd v1.1 + RigAssembly.tscn chuẩn 8 hướng kiểu HD-2D / 3D
let godotPath = null;
let tscnPath = null;
if (emitGodot) {
  godotPath = path.join(outDir, 'RigPartBillboard.gd');
  const gd = `extends Sprite3D
class_name RigPartBillboard
## RigPartBillboard v1.1 — Tự động tráo 8 hướng (S, SE, E, NE, N, NW, W, SW)
## Cập nhật region_rect, flip_h, pivot/trim offset và sorting_offset (zByAngle)
## để bộ phận trước/sau tự đổi chiều sâu theo camera như mô hình 3D thật.

@export var rig_json_path: String = "res://rig.json"
@export var part_id: String = "head"
@export var character_root: Node3D
@export var z_step: float = 0.01

const ANGLE_ORDER: Array[String] = ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]

var _rig_data: Dictionary = {}
var _last_angle: String = ""

func _ready() -> void:
\tbillboard = BaseMaterial3D.BILLBOARD_FIXED_Y
\tregion_enabled = true
\tcentered = false
\ttexture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
\t_load_rig()
\t_apply_angle("S")

func _load_rig() -> void:
\tif not FileAccess.file_exists(rig_json_path):
\t\tpush_warning("RigPartBillboard: Không tìm thấy %s" % rig_json_path)
\t\treturn
\tvar txt := FileAccess.get_file_as_string(rig_json_path)
\tvar parsed = JSON.parse_string(txt)
\tif typeof(parsed) == TYPE_DICTIONARY:
\t\t_rig_data = parsed

func _process(_delta: float) -> void:
\tif _rig_data.is_empty():
\t\treturn
\tvar cam := get_viewport().get_camera_3d()
\tif cam == null:
\t\treturn
\tvar root: Node3D = character_root if character_root != null else self
\tvar to_cam := cam.global_position - root.global_position
\tto_cam.y = 0.0
\tif to_cam.length_squared() < 0.0001:
\t\treturn
\tto_cam = to_cam.normalized()
\tvar fwd := -root.global_basis.z
\tfwd.y = 0.0
\tfwd = fwd.normalized()
\tvar angle_rad := fwd.signed_angle_to(to_cam, Vector3.UP)
\tvar idx := int(round(angle_rad / (PI * 0.25))) & 7
\tvar ang_name := ANGLE_ORDER[idx]
\tif ang_name == _last_angle:
\t\treturn
\t_last_angle = ang_name
\t_apply_angle(ang_name)

func _apply_angle(ang_name: String) -> void:
\tvar angle_map: Dictionary = _rig_data.get("angleMap", {})
\tvar info: Dictionary = angle_map.get(ang_name, {"source": "S", "flipX": false})
\tvar src_ang: String = info.get("source", "S")
\tvar is_flip := bool(info.get("flipX", false))
\tvar parts: Dictionary = _rig_data.get("parts", {})
\tif not parts.has(part_id):
\t\treturn
\tvar pdata: Dictionary = parts[part_id]
\tvar regions: Dictionary = pdata.get("regions", {})
\tif not regions.has(src_ang):
\t\treturn
\tvar reg: Dictionary = regions[src_ang]
\tvar r: Array = reg.get("rect", [0, 0, 16, 16])
\tvar orig: Array = reg.get("origSize", pdata.get("size", [r[2], r[3]]))
\tvar trim: Array = reg.get("trimOffset", [0, 0])
\tvar piv: Array = pdata.get("pivot", [orig[0] * 0.5, 0])

\tregion_rect = Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3]))
\tflip_h = is_flip

\t# Giữ khớp luôn xoay quanh pivot kể cả khi auto-trim & flip ngang
\tvar local_px := float(piv[0]) - float(trim[0])
\tvar local_py := float(piv[1]) - float(trim[1])
\tif is_flip:
\t\tlocal_px = float(r[2]) - local_px
\toffset = Vector2(-local_px, local_py - float(r[3]))

\t# Cập nhật chiều sâu động theo góc camera (zByAngle)
\tvar z_by_ang: Dictionary = pdata.get("zByAngle", {})
\tvar z_val := float(z_by_ang.get(ang_name, z_by_ang.get(src_ang, pdata.get("z", 0))))
\tsorting_offset = z_val * z_step
`;
  fs.writeFileSync(godotPath, gd, 'utf8');

  // Xuất thêm RigAssembly.tscn phân cấp cha-con (parent→child) gắn RigPartBillboard.gd + AnimationPlayer (--anims)
  tscnPath = path.join(outDir, 'RigAssembly.tscn');
  const partMap = new Map(parts.map(p => [p.id, p]));
  const worldPos = new Map();
  for (const part of parts) {
    const offX = part.offset?.[0] ?? 0;
    const offY = part.offset?.[1] ?? 0;
    const pivX = part.pivot?.[0] ?? Math.floor((part.size?.[0] || 16) / 2);
    const pivY = part.pivot?.[1] ?? 0;
    worldPos.set(part.id, [
      (offX + pivX - anchor[0]) * pixelSize,
      (anchor[1] - (offY + pivY)) * pixelSize
    ]);
  }
  // Topological sort để mọi node cha được khai báo trước node con
  const ordered = [];
  const visited = new Set();
  const visiting = new Set();
  const visit = (p) => {
    if (visited.has(p.id) || visiting.has(p.id)) return;
    visiting.add(p.id);
    if (p.parent && partMap.has(p.parent)) visit(partMap.get(p.parent));
    visiting.delete(p.id);
    visited.add(p.id);
    ordered.push(p);
  };
  for (const p of [...parts].sort((a, b) => (a.z ?? 0) - (b.z ?? 0))) visit(p);

  const nodePathMap = new Map();
  const depthMap = new Map();
  for (const p of ordered) {
    const hasPar = p.parent && partMap.has(p.parent) && nodePathMap.has(p.parent);
    nodePathMap.set(p.id, hasPar ? `${nodePathMap.get(p.parent)}/${p.id}` : p.id);
    depthMap.set(p.id, hasPar ? depthMap.get(p.parent) + 1 : 1);
  }

  // Đọc & biên dịch AnimationLibrary nếu có --anims
  const animSubResources = [];
  const animEntries = [];
  if (animsPath && fs.existsSync(animsPath)) {
    const animData = JSON.parse(fs.readFileSync(animsPath, 'utf8'));
    const clips = animData.clips || {};
    const evalFn = (spec, phase, lag) => {
      if (typeof spec === 'number') return spec;
      if (!spec || typeof spec !== 'object') return 0;
      const base = Number(spec.base ?? (spec.baseSide ? spec.baseSide * 0.5 : 0));
      const amp = Number(spec.amp ?? 0);
      switch (spec.fn) {
        case 'sin': return base + amp * Math.sin(phase);
        case 'cos': return base + amp * Math.cos(phase);
        case 'sinLag': return base + amp * Math.sin(phase - 0.7 * lag);
        case 'sinLag2': return base + amp * Math.sin(phase - 1.4 * lag);
        case 'negAbsSin': return base - amp * Math.abs(Math.sin(phase));
        case 'posSin': return base + amp * Math.max(0, Math.sin(phase));
        case 'posNegSin': return base + amp * Math.max(0, -Math.sin(phase));
        case 'posCos': return base + amp * Math.max(0, Math.cos(phase));
        case 'posNegCos': return base + amp * Math.max(0, -Math.cos(phase));
        default: return base;
      }
    };
    const degToRad = d => -(d * Math.PI / 180);
    const fmtArr = arr => arr.map(v => Number(v.toFixed(4))).join(', ');

    for (const [clipName, clip] of Object.entries(clips)) {
      const safeId = `Anim_${clipName.replace(/[^a-zA-Z0-9_]/g, '_')}`;
      const isLoop = Boolean(clip.loop);
      let length = 1.0;
      const rotTracks = new Map(); // partId -> [{t, rad}]
      const posTracks = new Map(); // partId -> [{t, dx, dy}]

      if (Array.isArray(clip.keyframes) && clip.keyframes.length) {
        length = Math.max(0.1, Number(clip.duration || 0.65));
        for (const kf of clip.keyframes) {
          const timeSec = Math.max(0, Math.min(length, Number(kf.t || 0) * length));
          for (const [pid, val] of Object.entries(kf)) {
            if (pid === 't' || !nodePathMap.has(pid)) continue;
            if (typeof val === 'number') {
              if (!rotTracks.has(pid)) rotTracks.set(pid, []);
              rotTracks.get(pid).push({ t: timeSec, rad: degToRad(val) });
            } else if (val && typeof val === 'object') {
              if (val.rot !== undefined) {
                if (!rotTracks.has(pid)) rotTracks.set(pid, []);
                rotTracks.get(pid).push({ t: timeSec, rad: degToRad(Number(val.rot) || 0) });
              }
              if (val.dx !== undefined || val.dy !== undefined) {
                if (!posTracks.has(pid)) posTracks.set(pid, []);
                posTracks.get(pid).push({ t: timeSec, dx: Number(val.dx) || 0, dy: Number(val.dy) || 0 });
              }
            }
          }
        }
      } else if (clip.tracks && typeof clip.tracks === 'object') {
        const speed = Math.max(0.2, Number(clip.speed || 4.0));
        const lag = Number(clip.secondaryLag ?? 0.8);
        length = Number(((Math.PI * 2) / speed).toFixed(4));
        const steps = 8;
        for (const [pid, tr] of Object.entries(clip.tracks)) {
          if (!nodePathMap.has(pid)) continue;
          if (tr.rot) {
            const arr = [];
            for (let s = 0; s <= steps; s++) {
              const frac = s / steps;
              const phase = frac * Math.PI * 2;
              arr.push({ t: frac * length, rad: degToRad(evalFn(tr.rot, phase, lag)) });
            }
            rotTracks.set(pid, arr);
          }
          if (tr.dx || tr.dy) {
            const arr = [];
            for (let s = 0; s <= steps; s++) {
              const frac = s / steps;
              const phase = frac * Math.PI * 2;
              arr.push({
                t: frac * length,
                dx: tr.dx ? evalFn(tr.dx, phase, lag) : 0,
                dy: tr.dy ? evalFn(tr.dy, phase, lag) : 0
              });
            }
            posTracks.set(pid, arr);
          }
        }
      } else {
        continue;
      }

      const aLines = [
        `[sub_resource type="Animation" id="${safeId}"]`,
        `resource_name = "${clipName}"`,
        `length = ${length.toFixed(4)}`,
        `loop_mode = ${isLoop ? 1 : 0}`
      ];
      let ti = 0;
      for (const [pid, keys] of rotTracks.entries()) {
        const np = nodePathMap.get(pid);
        aLines.push(`tracks/${ti}/type = "value"`);
        aLines.push(`tracks/${ti}/imported = false`);
        aLines.push(`tracks/${ti}/enabled = true`);
        aLines.push(`tracks/${ti}/path = NodePath("${np}:rotation")`);
        aLines.push(`tracks/${ti}/interp = 1`);
        aLines.push(`tracks/${ti}/loop_wrap = true`);
        aLines.push(`tracks/${ti}/keys = {`);
        aLines.push(`"times": PackedFloat32Array(${fmtArr(keys.map(k => k.t))}),`);
        aLines.push(`"transitions": PackedFloat32Array(${keys.map(() => '1').join(', ')}),`);
        aLines.push(`"update": 0,`);
        aLines.push(`"values": [${keys.map(k => `Vector3(0, 0, ${k.rad.toFixed(4)})`).join(', ')}]`);
        aLines.push(`}`);
        ti++;
      }
      for (const [pid, keys] of posTracks.entries()) {
        const pObj = partMap.get(pid);
        const wp = worldPos.get(pid);
        const hasPar = pObj.parent && partMap.has(pObj.parent) && worldPos.has(pObj.parent);
        const pp = hasPar ? worldPos.get(pObj.parent) : [0, 0];
        const baseX = wp[0] - pp[0];
        const baseY = wp[1] - pp[1];
        const np = nodePathMap.get(pid);
        aLines.push(`tracks/${ti}/type = "value"`);
        aLines.push(`tracks/${ti}/imported = false`);
        aLines.push(`tracks/${ti}/enabled = true`);
        aLines.push(`tracks/${ti}/path = NodePath("${np}:position")`);
        aLines.push(`tracks/${ti}/interp = 1`);
        aLines.push(`tracks/${ti}/loop_wrap = true`);
        aLines.push(`tracks/${ti}/keys = {`);
        aLines.push(`"times": PackedFloat32Array(${fmtArr(keys.map(k => k.t))}),`);
        aLines.push(`"transitions": PackedFloat32Array(${keys.map(() => '1').join(', ')}),`);
        aLines.push(`"update": 0,`);
        aLines.push(`"values": [${keys.map(k => `Vector3(${(baseX + k.dx * pixelSize).toFixed(4)}, ${(baseY - k.dy * pixelSize).toFixed(4)}, 0)`).join(', ')}]`);
        aLines.push(`}`);
        ti++;
      }
      animSubResources.push(aLines.join('\n'));
      animEntries.push([clipName, safeId]);
    }
  }

  const hasAnims = animEntries.length > 0;
  const loadSteps = 3 + (hasAnims ? animSubResources.length + 1 : 0);
  const lines = [
    `[gd_scene load_steps=${loadSteps} format=3]`,
    ``,
    `[ext_resource type="Texture2D" path="res://atlas.png" id="1_atlas"]`,
    `[ext_resource type="Script" path="res://RigPartBillboard.gd" id="2_rig"]`,
    ``
  ];
  if (hasAnims) {
    for (const sr of animSubResources) {
      lines.push(sr);
      lines.push(``);
    }
    lines.push(`[sub_resource type="AnimationLibrary" id="AnimLib_main"]`);
    lines.push(`_data = {`);
    animEntries.forEach(([nm, sid], idx) => {
      const comma = idx < animEntries.length - 1 ? ',' : '';
      lines.push(`&"${nm}": SubResource("${sid}")${comma}`);
    });
    lines.push(`}`);
    lines.push(``);
  }
  lines.push(`[node name="${rigJson.name}" type="Node3D"]`);
  lines.push(``);

  for (const part of ordered) {
    const wp = worldPos.get(part.id);
    const hasPar = part.parent && partMap.has(part.parent) && nodePathMap.has(part.parent);
    const pp = hasPar ? worldPos.get(part.parent) : [0, 0];
    const lx = wp[0] - pp[0];
    const ly = wp[1] - pp[1];
    const parentPath = hasPar ? nodePathMap.get(part.parent) : '.';
    const rootRel = '../'.repeat(depthMap.get(part.id)).slice(0, -1) || '..';
    lines.push(`[node name="${part.id}" type="Sprite3D" parent="${parentPath}"]`);
    lines.push(`transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, ${lx.toFixed(4)}, ${ly.toFixed(4)}, 0)`);
    lines.push(`pixel_size = ${pixelSize}`);
    lines.push(`billboard = 2`);
    lines.push(`texture_filter = 0`);
    lines.push(`texture = ExtResource("1_atlas")`);
    lines.push(`region_enabled = true`);
    lines.push(`script = ExtResource("2_rig")`);
    lines.push(`part_id = "${part.id}"`);
    lines.push(`character_root = NodePath("${rootRel}")`);
    lines.push(``);
  }

  if (hasAnims) {
    lines.push(`[node name="AnimationPlayer" type="AnimationPlayer" parent="."]`);
    lines.push(`libraries = {`);
    lines.push(`&"": SubResource("AnimLib_main")`);
    lines.push(`}`);
    if (animEntries.some(([nm]) => nm === 'idle')) {
      lines.push(`autoplay = "idle"`);
    }
    lines.push(``);
  }
  fs.writeFileSync(tscnPath, lines.join('\n'), 'utf8');
}

let godotCharPath = null;
if (emitGodot) {
  godotCharPath = path.join(outDir, 'RigCharacter.gd');
  fs.copyFileSync(path.join(here, 'lib', 'RigCharacter.gd'), godotCharPath);
}

const issueLine = i => `${i.severity === 'error' ? 'E' : 'W'} ${i.code}${i.part ? ' ' + i.part : ''}${i.angle ? ' ' + i.angle : ''}: ${i.message}${i.suggestion ? ' -> ' + i.suggestion : ''}`;
const report = {
  ok: issues.every(i => i.severity !== 'error'),
  name: rigJson.name,
  out: outDir,
  parts: parts.length,
  angles: [...angles, ...Object.keys(mirrorAngles).map(m => `${m}(lật)`)],
  atlas: [atlasW, atlasH],
  dedupeSaved,
  clips: Object.fromEntries(Object.entries(clipsOut).filter(([k]) => !k.includes('@')).map(([k, v]) => [k, `${v.frames.length}f@${v.fps}`])),
  files: fs.readdirSync(outDir).sort(),
  missingCount: missing.length,
  ...(missing.length ? { missing: missing.slice(0, cap) } : {}),
  issueCount: issues.length,
  issues: issues.slice(0, cap).map(issueLine),
  ...(issues.length > cap ? { issuesMore: issues.length - cap } : {})
};

if (jsonMode) {
  console.log(JSON.stringify(report));
} else {
  console.log(`RIG  v1.1: ${uniqueToPack.length}/${entries.length} mảnh (${parts.length} bộ phận, dedupe -${dedupeSaved}) -> ${atlasPath} (${atlasW}×${atlasH})`);
  console.log(`META ${rigJsonPath}`);
  console.log(`VIEW ${previewPath} (${allPreviewAngles.length} góc: ${allPreviewAngles.join(', ')})`);
  if (posePreviewPath) console.log(`POSE ${posePreviewPath}`);
  if (godotPath) console.log(`GODOT ${godotPath}`);
  if (tscnPath) console.log(`TSCN ${tscnPath}`);
  if (godotCharPath) console.log(`GODOT ${godotCharPath} (khuyên dùng: dựng xương Node3D từ rig.json, hỗ trợ clip + lật gương đúng)`);
  if (Object.keys(clipsOut).length) console.log(`CLIPS ${Object.entries(clipsOut).map(([k, v]) => `${k}(${v.frames.length}f@${v.fps})`).join(', ')}`);
  for (const p of clipPreviews) console.log(`CLIP ${p}`);
  for (const p of sheetFiles) console.log(`SHEET ${p}`);
  for (const p of gifFiles) console.log(`GIF  ${p}`);
  if (missing.length) console.log(`THIẾU ${missing.length} file riêng: ${missing.join(', ')}`);
  for (const iss of issues) {
    console.log(`${iss.severity.toUpperCase().padEnd(4)} [${iss.code}] ${iss.message}${iss.suggestion ? ` -> ${iss.suggestion}` : ''}`);
  }
}
