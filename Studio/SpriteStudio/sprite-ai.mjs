#!/usr/bin/env node
/**
 * sprite-ai.mjs — AI-only review and Godot delivery pipeline, no dependencies.
 * Không chấm điểm nghệ thuật; đưa số đo để AI CLI tự sửa đúng vùng.
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { motionLint, fmtMotion } from './lib/motion.mjs';

const args = process.argv.slice(2);
const help = () => console.log(`Dùng:
  node sprite-ai.mjs build <asset.json> [--out <Godot asset dir>] [--scale N]
  node sprite-ai.mjs review <file.ascii.json> [--json] [--full]
  node sprite-ai.mjs selftest

build: checker + Godot 4 runtime pack + GIF preview theo clip/góc.
  Mặc định xuất vào ./<tên-asset>/ trong thư mục chạy lệnh.
  Input: JSON format "sprite-agent", hoặc source.json/atlas.json legacy pixel-art-studio (không nhận *.ascii.json).
review: gợi ý silhouette/palette/pixel rời + KIỂM CHUYỂN ĐỘNG (frame khựng, giật, chỗ nối vòng, chân trượt) kèm cách sửa bằng số.
  Mặc định in JSON nén chỉ gồm issues[]; --full thêm số đo từng frame.
selftest: chạy thử cả chuỗi (source.json legacy → check → pack+GIF → motion) sau khi sửa tool; in 1 dòng kết quả.`);
if (args[0] === 'build') {
  try { await (await import('./lib/ai-build.mjs')).runBuild(args.slice(1), path.dirname(fileURLToPath(import.meta.url))); }
  catch (e) { console.error(JSON.stringify({ok:false,error:e.message})); process.exit(1); }
  process.exit(0);
}
if (args[0] === 'selftest') {
  try { process.exit(await (await import('./lib/selftest.mjs')).runSelfTest(path.dirname(fileURLToPath(import.meta.url)))); }
  catch (e) { console.error(JSON.stringify({ ok: false, error: e.message })); process.exit(1); }
}
if (args.includes('--help') || args.includes('-h')) { help(); process.exit(0); }
const input = args.find(x => !x.startsWith('--') && x !== 'review');
if (!input || args[0] !== 'review') { help(); process.exit(2); }

let spec;
try { spec = JSON.parse(fs.readFileSync(input, 'utf8').replace(/^\uFEFF/, '')); }
catch (e) { console.error(JSON.stringify({ ok: false, error: `Không đọc được JSON: ${e.message}` })); process.exit(1); }

const frames = Array.isArray(spec.frames) && spec.frames.length ? spec.frames : [spec];
const palette = spec.palette || {};
const getGrid = fr => {
  const layers = Array.isArray(fr.layers) && fr.layers.length ? fr.layers : [{ grid: fr.grid }];
  const grids = layers.map(l => l?.grid).filter(Array.isArray);
  if (!grids.length) return null;
  const h = Math.max(...grids.map(g => g.length));
  const w = Math.max(...grids.flatMap(g => g.map(r => String(r).length)));
  const rows = Array.from({ length: h }, (_, y) => Array.from({ length: w }, (_, x) => {
    for (let li = grids.length - 1; li >= 0; li--) {
      const c = String(grids[li][y] ?? '')[x] ?? '.';
      if (c !== '.' && c !== ' ') return c;
    }
    return '.';
  }).join(''));
  return { rows, w, h };
};
const analyze = (fr, index) => {
  const g = getGrid(fr);
  if (!g) return { frame: index + 1, error: 'Không tìm thấy grid trong frame/layer.' };
  const pts = [], tokens = new Set();
  for (let y = 0; y < g.h; y++) for (let x = 0; x < g.w; x++) {
    const c = g.rows[y][x];
    if (c !== '.' && c !== ' ') { pts.push([x, y]); tokens.add(c); }
  }
  if (!pts.length) return { frame: index + 1, width: g.w, height: g.h, occupied: 0, density: 0, hints: ['Frame trống.'] , rows: g.rows };
  const xs = pts.map(p => p[0]), ys = pts.map(p => p[1]);
  const box = { x: Math.min(...xs), y: Math.min(...ys), width: Math.max(...xs) - Math.min(...xs) + 1, height: Math.max(...ys) - Math.min(...ys) + 1 };
  const seen = new Set(), occupied = new Set(pts.map(([x,y]) => y * g.w + x));
  let components = 0, largest = 0;
  for (const id of occupied) if (!seen.has(id)) {
    components++; let size = 0, stack = [id]; seen.add(id);
    while (stack.length) { const n = stack.pop(); size++; const x=n%g.w, y=(n-x)/g.w;
      for (const q of [x ? n-1 : -1, x+1<g.w ? n+1 : -1, y ? n-g.w : -1, y+1<g.h ? n+g.w : -1])
        if (q >= 0 && occupied.has(q) && !seen.has(q)) { seen.add(q); stack.push(q); }
    }
    largest = Math.max(largest, size);
  }
  const margins = { left: box.x, top: box.y, right: g.w - box.x - box.width, bottom: g.h - box.y - box.height };
  const centroid = { x: +(xs.reduce((a,b)=>a+b,0)/xs.length).toFixed(2), y: +(ys.reduce((a,b)=>a+b,0)/ys.length).toFixed(2) };
  let isolatedSameColor = 0, singletonRuns = 0;
  for (let y=0; y<g.h; y++) for (let x=0; x<g.w; x++) {
    const c=g.rows[y][x]; if (c==='.' || c===' ') continue;
    const neighbors=[[x-1,y],[x+1,y],[x,y-1],[x,y+1]].map(([nx,ny])=>nx>=0&&ny>=0&&nx<g.w&&ny<g.h?g.rows[ny][nx]:'.');
    if (!neighbors.includes(c)) isolatedSameColor++;
    const horizontal=(x===0||g.rows[y][x-1]!==c)&&(x+1>=g.w||g.rows[y][x+1]!==c);
    const vertical=(y===0||g.rows[y-1][x]!==c)&&(y+1>=g.h||g.rows[y+1][x]!==c);
    if (horizontal && vertical) singletonRuns++;
  }
  const density = +(pts.length / (g.w * g.h)).toFixed(3), hints = [];
  if (['character','tree','foliage','rock','prop','animal'].includes(spec.kind) && Math.min(...Object.values(margins)) < 4)
    hints.push(`Silhouette sát mép: lề ${JSON.stringify(margins)}; cân nhắc chừa ≥4px.`);
  if (components > 1) hints.push(`${components} vùng 4-neighbor tách rời; kiểm tra ${components - 1} vùng nhỏ có phải pixel rác/phụ kiện bị hở không.`);
  if (components > 1 && pts.length - largest <= 2) hints.push('Các vùng phụ chỉ có tối đa 2 pixel; xem xét bỏ nếu không mang ý nghĩa hình ảnh.');
  if (density > 0.72) hints.push(`Độ phủ ${density}; silhouette có thể thành khối đặc, kiểm tra khe giữa tay/chân và vùng âm.`);
  if (density < 0.08) hints.push(`Độ phủ ${density}; hình có thể quá mảnh hoặc chi tiết rời, kiểm tra khi xem ở kích thước gốc.`);
  if (isolatedSameColor > Math.max(3, Math.floor(pts.length * 0.04))) hints.push(`${isolatedSameColor} pixel không nối với pixel cùng màu; kiểm tra highlight/texture xem có bị lấm tấm.`);
  const maxByKind = { character:24, tree:32, foliage:32, rock:32, prop:32, animal:32, ui:40, fishing_rod:12, fishing_line:12 };
  const colorLimit = maxByKind[spec.kind];
  if (spec.style !== 'semi-hd' && colorLimit && tokens.size > colorLimit) hints.push(`${tokens.size} màu vượt ngưỡng ${colorLimit} cho ${spec.kind}; gộp các sắc gần nhau để mảng màu rõ hơn.`);
  const unused = Object.keys(palette).filter(k => k !== '.' && !tokens.has(k));
  return { frame: index + 1, clip: fr.clip || null, direction: fr.direction || null, width: g.w, height: g.h, occupied: pts.length, density, bounds: box, margins, connectedRegions: components, largestRegionPixels: largest, centroid, isolatedSameColorPixels: isolatedSameColor, colorCount: tokens.size, usedColorTokens: [...tokens], unusedPaletteTokens: unused, hints, rows: g.rows };
};
const reports = frames.map(analyze);
const diffs = [];
for (let i = 1; i < reports.length; i++) {
  const a = reports[i-1], b = reports[i];
  if (!a.rows || !b.rows) continue;
  const w = Math.max(a.width, b.width), h = Math.max(a.height, b.height); let changed = 0;
  for (let y=0; y<h; y++) for (let x=0; x<w; x++) if ((a.rows[y]?.[x] || '.') !== (b.rows[y]?.[x] || '.')) changed++;
  const ratio = +(changed / Math.max(1, w*h)).toFixed(3);
  const hints = [];
  const drift = a.centroid && b.centroid ? +Math.hypot(b.centroid.x-a.centroid.x,b.centroid.y-a.centroid.y).toFixed(2) : 0;
  if (a.clip === b.clip && ratio === 0) hints.push('Frame liền kề giống hệt nhau.');
  if (a.clip === b.clip && ratio > 0.45) hints.push('Thay đổi lớn giữa frame liền kề; kiểm tra nhấp nháy silhouette/anchor.');
  if (a.clip === b.clip && drift > Math.max(2, Math.min(a.width,a.height)*0.08)) hints.push(`Tâm khối dịch ${drift}px; kiểm tra có chủ ý theo nhịp chuyển động hay là frame bị rung.`);
  diffs.push({ from: i, to: i+1, clip: b.clip, changedCells: changed, changedRatio: ratio, centroidDrift: drift, hints });
}
// Kiểm chuyển động theo từng clip/hướng (màu = ký tự token, so sánh theo token)
const motionIssues = [];
{
  const groups = new Map();
  reports.forEach((r, i) => { if (r.rows) { const k = `${r.clip || 'clip'}${r.direction ? '_' + r.direction : ''}`; (groups.get(k) || groups.set(k, []).get(k)).push(r); } });
  for (const [clip, rs] of groups) {
    if (rs.length < 2) continue;
    const w = Math.max(...rs.map(r => r.width)), h = Math.max(...rs.map(r => r.height));
    const px = rs.map(r => {
      const b = new Uint8Array(w * h * 4);
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
        const c = r.rows[y]?.[x] || '.';
        if (c === '.' || c === ' ') continue;
        const o = (y * w + x) * 4, code = c.charCodeAt(0);
        b[o] = code & 255; b[o + 1] = code >> 8; b[o + 3] = 255;
      }
      return b;
    });
    motionIssues.push(...motionLint(px, w, h, { clip, loop: spec.loop !== false }).issues);
  }
}
// Gộp gợi ý lặp ở nhiều frame thành 1 dòng "F1,2,3: ..." (tiết kiệm token); bỏ gợi ý trùng với kiểm chuyển động
const issues = [], byKind = new Map();
for (const r of reports) {
  if (r.error) issues.push(`F${r.frame}: ${r.error}`);
  for (const h of r.hints || []) {
    const k = h.slice(0, 22);
    if (!byKind.has(k)) byKind.set(k, { text: h, frames: [] });
    byKind.get(k).frames.push(r.frame);
  }
}
for (const { text, frames } of byKind.values()) issues.push(`F${frames.join(',')}: ${text}`);
for (const t of diffs) for (const h of t.hints) if (!/giống hệt|Thay đổi lớn/.test(h)) issues.push(`F${t.from}→${t.to}: ${h}`);
for (const m of motionIssues) issues.push(fmtMotion(m));
const ok = reports.every(r => !r.error);
if (args.includes('--json')) {
  const out = { ok, file: input, kind: spec.kind || null, frames: reports.length, issueCount: issues.length, issues };
  if (args.includes('--full')) { out.frameInfo = reports.map(({ rows, ...r }) => r); out.transitions = diffs; }
  console.log(JSON.stringify(out));
} else {
  console.log(`${input}: ${reports.length} frame, ${issues.length} gợi ý`);
  for (const l of issues) console.log(`  ${l}`);
}
process.exit(ok ? 0 : 1);
