#!/usr/bin/env node
// *.draw.json (hình khối) -> pixel 128px tự đổ bóng -> preview + Godot handoff + video dọc
import fs from 'node:fs';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { encodePNG } from './VideoStudio/lib/png.mjs';
import { pack } from './handoff.mjs';

const ROOT = path.dirname(fileURLToPath(import.meta.url));
const ABC = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
const fail = m => { console.log(JSON.stringify({ ok: false, error: m })); process.exit(1); };
const rgb = h => [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16));
const mix = (a, b, t) => '#' + a.map((v, i) => Math.round(v + (b[i] - v) * t).toString(16).padStart(2, '0')).join('');
const ramp = h => { const c = rgb(h); return [mix(c, [20, 10, 35], .65), mix(c, [45, 20, 90], .3), mix(c, c, 0), mix(c, [255, 244, 200], .32)]; };

function inside(t, a, x, y) {
  if (t === 'e') return ((x - a[0]) / a[2]) ** 2 + ((y - a[1]) / a[3]) ** 2 <= 1;
  if (t === 'r') {
    const [rx, ry, w, h, r = 0] = a;
    if (x < rx || y < ry || x > rx + w || y > ry + h) return false;
    return Math.hypot(x - Math.max(rx + r, Math.min(x, rx + w - r)), y - Math.max(ry + r, Math.min(y, ry + h - r))) <= r + 1e-6;
  }
  if (t === 'l') {
    const [x1, y1, x2, y2, w1, w2 = w1] = a, dx = x2 - x1, dy = y2 - y1;
    const k = Math.max(0, Math.min(1, ((x - x1) * dx + (y - y1) * dy) / (dx * dx + dy * dy || 1)));
    return Math.hypot(x - x1 - k * dx, y - y1 - k * dy) <= (w1 + (w2 - w1) * k) / 2;
  }
  let c = false;
  for (let i = 0, j = a.length - 2; i < a.length; j = i, i += 2)
    if ((a[i + 1] > y) !== (a[j + 1] > y) && x < (a[j] - a[i]) * (y - a[i + 1]) / (a[j + 1] - a[i + 1]) + a[i]) c = !c;
  return c;
}

export function compile(d, res) {
  const S = d.size || 128, R = res || S, f = R / S, z = d.zoom || 1, mats = Object.keys(d.colors || {}), warn = new Set(), used = new Map();
  if (!d.name || !/^[a-z0-9_-]+$/.test(d.name)) fail('name: chỉ a-z 0-9 _ -');
  if (mats.length > 15) fail('Tối đa 15 màu');
  if (!Object.keys(d.parts || {}).length) fail('Thiếu parts');
  const views = d.views ? { s: {}, ...d.views } : { '': {} };
  if (d.views) for (const [w, e] of [['w', 'e'], ['sw', 'se'], ['nw', 'ne']]) if (views[e] && !views[w]) views[w] = { ...views[e], flip: true };
  const ramps = mats.map(m => ramp(d.colors[m]));
  const frame = (pose, label, V) => {
    const { parts, order } = V;
    for (const k in pose) if (k !== '*' && !parts[k]) fail(`${label}: không có part "${k}"`);
    const out = Array(R * R).fill('.');
    const J = V.joints, rigged = Object.keys(J).length;
    let low = -1;
    for (const entry of order) {
      const group = [].concat(entry), id = group.join('+');
      const m = new Int8Array(R * R).fill(-1), flat = new Uint8Array(R * R);
      for (const pid of group) {
        const ops = parts[pid] || fail(`order: không có part "${pid}"`);
        const chain = [pid];
        while (J[chain[0]]?.[0] && chain.length < 8) chain.unshift(J[chain[0]][0]);
        const steps = (rigged && pose['*'] ? ['*', ...chain] : chain).map(n => {
          let p = pose[n] ?? (rigged ? null : pose['*']);
          if (p == null) return null;
          if (typeof p === 'number') p = [0, 0, p];
          const [dx = 0, dy = 0, deg = 0, px = J[n]?.[1] ?? S / 2, py = J[n]?.[2] ?? S / 2] = p;
          return [dx, dy, px, py, Math.cos(deg * Math.PI / 180), Math.sin(deg * Math.PI / 180)];
        }).filter(Boolean);
        for (let op of ops) {
          const mirror = op[0] === 'm';
          if (mirror) op = op.slice(1);
          const [t, name, ...a] = op;
          if (!'erlp'.includes(t)) fail(`${pid}: lệnh lạ "${t}"`);
          const isFlat = name[0] === '!', mi = name === '-' ? -1 : mats.indexOf(name.replace('!', ''));
          if (name !== '-' && mi < 0) fail(`${pid}: không có màu "${name}"`);
          if (isFlat && t === 'r' && a[2] * f * z < 2) continue;
          for (let y = 0; y < R; y++) for (let x = 0; x < R; x++) {
            let u = (x + .5) / f;
            if (V.flip) u = S - u;
            u = (u - S / 2) / z + S / 2;
            let v = ((y + .5) / f - S * .94) / z + S * .94;
            for (const [dx, dy, px, py, c, s] of steps) {
              const qx = u - dx - px, qy = v - dy - py;
              u = qx * c + qy * s + px; v = -qx * s + qy * c + py;
            }
            if (inside(t, a, u, v) || (mirror && inside(t, a, S - u, v))) {
              m[y * R + x] = mi; flat[y * R + x] = isFlat;
              if (d.feet?.includes(pid)) low = Math.max(low, y);
            }
          }
        }
      }
      const has = (x, y) => x >= 0 && y >= 0 && x < R && y < R && m[y * R + x] >= 0;
      const k = d.shade || Math.max(1, Math.round(R * z / 32));
      let n = 0;
      for (let y = 0; y < R; y++) for (let x = 0; x < R; x++) {
        if (!has(x, y)) continue;
        n++;
        if (!x || !y || x === R - 1 || y === R - 1) warn.add(`${label}: "${id}" chạm mép`);
        const i = y * R + x;
        const tone = flat[i] ? 2 : !(has(x - 1, y) && has(x + 1, y) && has(x, y - 1) && has(x, y + 1)) ? 0
          : !has(x + k, y + k) ? 1 : !has(x - k + 1, y - k + 1) ? 3 : 2;
        const key = m[i] * 4 + tone;
        if (!used.has(key)) used.set(key, ABC[used.size]);
        out[i] = used.get(key);
      }
      if (!n) warn.add(`${label}: "${id}" trống`);
    }
    const rows = Array.from({ length: R }, (_, y) => out.slice(y * R, y * R + R).join(''));
    if (!d.floor || low < 0) return rows;
    const lift = Math.round(((d.floor - S * .94) * z + S * .94) * f) - 1 - low; // ghim chân xuống đất
    return rows.map((_, y) => rows[y - lift] || '.'.repeat(R));
  };
  const frames = Object.entries(views).flatMap(([dir, v]) => {
    const V = { flip: v.flip, parts: { ...d.parts, ...v.parts }, order: v.order || d.order || Object.keys(d.parts), joints: { ...d.joints, ...v.joints } };
    return Object.entries({ idle: [{}], ...d.clips, ...v.clips }).flatMap(([clip, poses]) =>
      poses.map((p, i) => ({ clip, ...(dir && { direction: dir }), grid: frame(p, `${clip}_${dir}#${i + 1}`, V) })));
  });
  const palette = { '.': null };
  for (const [key, ch] of used) palette[ch] = ramps[key >> 2][key & 3];
  let floor = R - 1;
  while (floor && !/[^.]/.test(frames[0].grid[floor])) floor--;
  return { warn: [...warn], spec: { name: d.name, kind: d.kind || 'character', style: 'pixel-art', pad: 0, fps: d.fps || 6,
    ppu: (d.ppu || 64) * f, anchor: { x: R / 2, y: floor + 1 }, palette, frames } };
}

function preview(spec, file) {
  const S = spec.frames[0].grid.length, key = f => `${f.clip}_${f.direction || ''}`, keys = [...new Set(spec.frames.map(key))];
  const rows = keys.map(c => spec.frames.filter(f => key(f) === c)), z = Math.max(1, Math.floor((keys.length > 4 ? 192 : 384) / S));
  const W = Math.max(...rows.map(r => r.length)) * S * z, H = rows.length * S * z, buf = new Uint8Array(W * H * 4);
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
    const f = rows[Math.floor(y / (S * z))][Math.floor(x / (S * z))];
    const hex = f && spec.palette[f.grid[Math.floor(y / z) % S][Math.floor(x / z) % S]];
    const bg = ((x / 24 | 0) + (y / 24 | 0)) % 2 ? 70 : 85;
    buf.set([...(hex ? rgb(hex) : [bg, bg, bg]), 255], (y * W + x) * 4);
  }
  fs.writeFileSync(file, encodePNG(buf, W, H));
}

function run(script, args) {
  const r = spawnSync(process.execPath, [path.join(ROOT, script), ...args], { encoding: 'utf8', maxBuffer: 1 << 24 });
  if (r.status) fail(`${script}: ${(r.stdout || r.stderr).trim().slice(-500)}`);
}

function video(items, out, draft) {
  const u = draft ? .5 : 1, W = 1080 * u;
  const text = (t, y, scale) => ({ type: 'text', text: t, x: W / 2, y: y * u, scale: Math.max(1, Math.round(scale * u)), align: 'center', color: '#ffcb6b' });
  const shots = items.flatMap(({ d, spec }) => [...new Set(spec.frames.map(f => f.clip))].map(clip => {
    const dirs = [...new Set(spec.frames.map(f => f.direction || ''))], n = dirs.length;
    const cols = n === 1 ? 1 : n <= 4 ? 2 : 3, cell = (W - 200 * u) / cols; // chừa vùng nút TikTok bên phải
    const scale = Math.max(1, Math.floor((n === 1 ? 800 * u : cell) / spec.frames[0].grid.length));
    return { id: `${spec.name}_${clip}`, duration: 3, layers: [text((d.title || d.name).toUpperCase(), 260, 8), text(clip.toUpperCase(), 400, 5),
      ...dirs.map((dir, i) => ({ type: 'sprite', asset: spec.name, clip: dir ? `${clip}_${dir}` : clip, anchor: 'center', scale,
        x: 60 * u + cell * (i % cols + .5), y: n === 1 ? 960 * u : 660 * u + Math.floor(i / cols) * Math.min(cell, 360 * u) }))] };
  }));
  const file = path.join(out, 'project.video.json'), dir = path.join(out, 'video');
  fs.writeFileSync(file, JSON.stringify({ name: items[0].spec.name, format: draft ? '9_16_fast' : '9_16_short', style: 'pixel_showcase',
    assets: Object.fromEntries(items.map(i => [i.spec.name, path.resolve(i.ascii)])), shots }));
  run('VideoStudio/video-ai.mjs', ['build', file, '--out', dir, '--format', 'auto', '--no-gif', '--cache', '--json']);
  fs.writeFileSync(path.join(dir, 'caption.txt'), items.map(i => i.d.caption || i.d.title || i.d.name).join('\n') + '\n');
}

const args = process.argv.slice(2);
const flag = f => { const i = args.indexOf(f); if (i >= 0) args.splice(i, 1); return i >= 0; };
const oi = args.indexOf('--out');
const out = oi >= 0 ? args.splice(oi, 2)[1] : './dist';
const si = args.indexOf('--sizes');
const sizes = si >= 0 ? String(args.splice(si, 2)[1]).split(',').map(Number) : [0];
if (sizes.some(n => n && !(n >= 16 && n <= 256))) fail('--sizes: 16..256, ví dụ 64,128');
const [only, vid, draft] = ['--preview', '--video', '--draft'].map(flag);
if (!args.length || args.some(a => a.startsWith('--'))) fail('node make.mjs <a.draw.json...> [--out dist] [--preview] [--sizes 64,128] [--video] [--draft]');
fs.mkdirSync(path.join(out, 'art'), { recursive: true });
const items = args.flatMap(f => sizes.map(size => {
  let d;
  try { d = JSON.parse(fs.readFileSync(f, 'utf8')); } catch (e) { fail(`${f}: ${e.message}`); }
  const { spec, warn } = compile(d, size);
  if (sizes.length > 1) spec.name += `_${size}`;
  const ascii = path.join(out, 'art', `${spec.name}.ascii.json`), png = path.join(out, 'art', `${spec.name}.png`);
  fs.writeFileSync(ascii, JSON.stringify(spec));
  preview(spec, png);
  return { d, spec, warn, ascii, png, size };
}));
const res = { ok: true, preview: items.map(i => i.png), warn: items.flatMap(i => i.warn).slice(0, 8) };
if (!only) {
  const gd = path.join(out, 'godot');
  for (const i of items) run('SpriteStudio/sprite-ai.mjs', ['build', i.ascii, '--out', path.join(gd, i.spec.name), '--scale', '1', '--json']);
  const h = pack(fs.readdirSync(gd).map(n => path.join(gd, n)), path.join(out, 'godot_handoff'));
  if (!h.ok) fail(h.errors.join('; '));
  res.handoff = path.join(out, 'godot_handoff');
  if (vid) { video(items.filter(i => i.size === Math.max(...sizes)), out, draft); res.video = path.join(out, 'video'); }
}
console.log(JSON.stringify(res));
