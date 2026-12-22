#!/usr/bin/env node
// Bàn giao asset Godot 4: video agent `pack` -> game agent chép assets/ rồi `check`.
import fs from 'node:fs';
import path from 'node:path';
import { createHash } from 'node:crypto';

const BASE = 'assets/studio';
const TEXT = /\.(tscn|tres|gd)$/;
const sha = f => createHash('sha1').update(fs.readFileSync(f)).digest('hex').slice(0, 12);
const slug = s => String(s).toLowerCase().replace(/[^a-z0-9_-]+/g, '_').replace(/^_+|_+$/g, '') || 'asset';
const json = f => JSON.parse(fs.readFileSync(f, 'utf8'));
const files = d => fs.readdirSync(d).filter(n => fs.statSync(path.join(d, n)).isFile());

function describe(dir, id) {
  const all = files(dir), res = `res://${BASE}/${id}/`;
  const scene = all.find(n => n.endsWith('.tscn'));
  const frames = all.find(n => n.endsWith('.tres'));
  const meta = all.find(n => n.endsWith('.asset.json'));
  const animations = [];
  if (frames) {
    const t = fs.readFileSync(path.join(dir, frames), 'utf8');
    for (const m of t.matchAll(/"loop": (true|false), "name": &"([^"]+)", "speed": ([\d.]+)/g))
      animations.push({ name: m[2], fps: +m[3], loop: m[1] === 'true' });
  } else if (scene) {
    const t = fs.readFileSync(path.join(dir, scene), 'utf8');
    for (const m of t.matchAll(/^&"([^"]+)": SubResource/gm)) animations.push({ name: m[1] });
  }
  const p = meta ? json(path.join(dir, meta)) : null;
  return {
    id, type: frames ? 'sprite' : 'rig',
    scene: scene ? res + scene : null,
    spriteFrames: frames ? res + frames : null,
    player: frames ? 'AnimatedSprite3D' : 'AnimationPlayer',
    frameSize: p ? [p.sheet.frameWidth, p.sheet.frameHeight] : null,
    pivotPx: p?.anchor ?? null,
    animations,
    files: Object.fromEntries(all.filter(n => !n.endsWith('.import') && !n.endsWith('.uid')).map(n => [n, sha(path.join(dir, n))])),
  };
}

export function check(root) {
  const base = path.join(root, BASE), errors = [];
  const mf = path.join(base, 'manifest.json');
  if (!fs.existsSync(mf)) return { ok: false, errors: [`Thiếu ${BASE}/manifest.json`] };
  const m = json(mf);
  if (!m.assets.length) errors.push('Manifest không có asset nào');
  for (const a of m.assets) {
    if (!a.scene) errors.push(`${a.id}: thiếu .tscn (rig: build lại với --godot)`);
    if (!a.animations.length) errors.push(`${a.id}: không có animation`);
    for (const [n, h] of Object.entries(a.files)) {
      const f = path.join(base, a.id, n);
      if (!fs.existsSync(f)) { errors.push(`${a.id}: thiếu file ${n}`); continue; }
      // Godot có thể tự ghi lại file text nên chỉ so hash file nhị phân/dữ liệu
      if (!TEXT.test(n) && sha(f) !== h) errors.push(`${a.id}: ${n} khác bản bàn giao`);
      if (TEXT.test(n)) for (const r of fs.readFileSync(f, 'utf8').matchAll(/(?:path="|")(res:\/\/[^"]+|\.\/[^"]+)"/g)) {
        const t = r[1].startsWith('res://') ? path.join(root, r[1].slice(6)) : path.join(base, a.id, r[1]);
        if (!fs.existsSync(t)) errors.push(`${a.id}: ${n} trỏ tới file không có: ${r[1]}`);
      }
    }
  }
  return { ok: !errors.length, assets: m.assets.length, errors };
}

function guide(assets) {
  const rows = assets.map(a => `| ${a.id} | ${a.type} | \`${a.scene}\` | ${a.animations.map(x => x.name).join(', ')} |`);
  return `# Asset bàn giao cho agent làm game (Godot 4)

1. Chép nguyên thư mục \`assets/\` vào gốc project (cạnh \`project.godot\`). Giữ nguyên đường dẫn.
2. Chạy \`node handoff.mjs check <gốc project>\` (file handoff.mjs nằm cạnh tài liệu này). Lỗi thì trả lại bên giao, không tự sửa asset.
3. Mở project trong Godot một lần để import PNG.
4. Dùng đúng tên animation trong bảng, không đoán. \`manifest.json\` là nguồn chuẩn.

| id | loại | scene | animation |
|---|---|---|---|
${rows.join('\n')}

Scene là **3D** (gốc Node3D, kiểu HD-2D).
- sprite: \`var a = load(SCENE).instantiate(); add_child(a); a.get_node("AnimatedSprite3D").play(TEN)\`
- sprite trong game 2D: AnimatedSprite2D + \`sprite_frames = load(spriteFrames)\`, texture_filter = Nearest, offset = (frameSize/2 - pivotPx).
- rig: instantiate scene rồi gọi \`play(TEN)\` trên AnimationPlayer bên trong.
`;
}

export function pack(dirs, out) {
  const base = path.join(out, BASE), seen = new Set();
  fs.rmSync(base, { recursive: true, force: true });
  fs.mkdirSync(base, { recursive: true });
  for (const src of dirs) {
    const id = slug(path.basename(path.resolve(src)));
    if (seen.has(id)) throw new Error(`Trùng id: ${id}`);
    seen.add(id);
    const names = files(src).filter(n => !/\.(gif|import|uid)$|^preview/.test(n));
    const dst = path.join(base, id);
    fs.mkdirSync(dst);
    for (const n of names) {
      const s = path.join(src, n), d = path.join(dst, n);
      if (!TEXT.test(n)) fs.copyFileSync(s, d);
      else fs.writeFileSync(d, fs.readFileSync(s, 'utf8').replace(/res:\/\/([^"'\s/]+)(?=["'])/g,
        (all, f) => names.includes(f) ? `res://${BASE}/${id}/${f}` : all));
    }
  }
  const assets = [...seen].map(id => describe(path.join(base, id), id));
  fs.writeFileSync(path.join(base, 'manifest.json'), JSON.stringify({ format: 'studio-handoff', version: 1, engine: 'godot-4', root: `res://${BASE}`, assets }, null, 2));
  fs.writeFileSync(path.join(out, 'GAME_AGENT.md'), guide(assets));
  fs.copyFileSync(new URL(import.meta.url), path.join(out, 'handoff.mjs'));
  return check(out);
}

if (process.argv[1] && path.basename(process.argv[1]) === 'handoff.mjs') {
  const [cmd, ...a] = process.argv.slice(2);
  const i = a.indexOf('--out');
  const out = i >= 0 ? a.splice(i, 2)[1] : './godot_handoff';
  if (!['pack', 'check'].includes(cmd) || !a.length) {
    console.log('node handoff.mjs pack <thư_mục_pack...> --out ./godot_handoff\nnode handoff.mjs check <gốc_project_godot>');
    process.exit(2);
  }
  const r = cmd === 'pack' ? pack(a, out) : check(a[0]);
  console.log(JSON.stringify(r));
  process.exit(r.ok ? 0 : 1);
}
