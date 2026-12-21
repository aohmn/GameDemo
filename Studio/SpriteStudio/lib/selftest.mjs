// lib/selftest.mjs — `node sprite-ai.mjs selftest`: chạy thử cả chuỗi xuất bằng dữ liệu tự sinh, in kết quả gọn.
// Dùng sau mỗi lần sửa tool (1 lệnh thay cho chạy tay từng phần). Không ghi gì vào thư mục tool.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { motionLint } from './motion.mjs';

const run = (root, script, args) => {
  const r = spawnSync(process.execPath, [path.join(root, script), ...args], { encoding: 'utf8', maxBuffer: 32 * 1024 * 1024 });
  const line = (r.stdout || '').trim().split('\n').reverse().find(l => l.startsWith('{'));
  let json = null;
  try { json = line ? JSON.parse(line) : null; } catch { /* không phải JSON */ }
  return { status: r.status, stdout: r.stdout || '', stderr: r.stderr || '', json };
};

// Mảnh thử: khối bo góc + đệm khớp tròn quanh pivot (đúng cách vẽ khuyên dùng để khớp không hở)
function solidBundle(bp) {
  const parts = {};
  for (const p of bp.parts) {
    const [w, h] = p.size, [px, py] = p.pivot || [w >> 1, 0];
    const rows = [];
    for (let y = 0; y < h; y++) {
      let row = '';
      for (let x = 0; x < w; x++) {
        const inside = x >= 1 && y >= 1 && x <= w - 2 && y <= h - 2;
        const edge = x === 1 || y === 1 || x === w - 2 || y === h - 2;
        const corner = (x <= 1 || x >= w - 2) && (y <= 1 || y >= h - 2);
        const cap = Math.hypot(x + 0.5 - px, y + 0.5 - py) <= 3 && inside;
        row += !inside || corner ? '.' : cap ? 'b' : edge ? 'o' : 'a';
      }
      rows.push(row);
    }
    parts[p.id] = rows;
  }
  return { palette: { o: '#1a1426', a: '#c98a5a', b: '#e8b890' }, parts };
}

function samplePixelArtSource() {
  const mkFrame = (name, dy) => {
    const rows = Array.from({ length: 16 }, () => '.'.repeat(16).split(''));
    for (let y = 4 + dy; y <= 13; y++) {
      for (let x = 5; x <= 10; x++) {
        const edge = x === 5 || x === 10 || y === 4 + dy || y === 13;
        rows[y][x] = edge ? 'o' : (y < 8 + dy ? 'h' : 'b');
      }
    }
    return { name, clip: 'idle', duration_ms: 150, rows: rows.map(r => r.join('')) };
  };
  return {
    version: 1,
    name: 'hero_test',
    canvas: [16, 16],
    pivot: [8, 14],
    palette: { o: '#1a1426', b: '#384e78', h: '#7ab8ff' },
    frames: [mkFrame('idle_1', 0), mkFrame('idle_2', 1)],
  };
}

export async function runSelfTest(root) {
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'sprite-selftest-'));
  const results = [];
  const check = (name, ok, detail) => results.push({ name, ok: !!ok, detail });
  try {
    // 1) rig 15 + 7 xương bằng bundle + anims preset
    for (const id of ['humanoid_15bone', 'humanoid_7bone']) {
      const bpPath = path.join(root, 'presets', 'rigs', `${id}.json`);
      const anPath = path.join(root, 'presets', 'rigs', `${id}.anims.json`);
      const bp = JSON.parse(fs.readFileSync(bpPath, 'utf8'));
      const pdir = path.join(tmp, `${id}_parts`);
      fs.mkdirSync(pdir, { recursive: true });
      fs.writeFileSync(path.join(pdir, 'bundle.parts.json'), JSON.stringify(solidBundle(bp)));
      const out = path.join(tmp, `${id}_out`);
      const r = run(root, 'rig-build.mjs', ['--blueprint', bpPath, '--parts', pdir, '--anims', anPath, '--out', out, '--godot', '--json']);
      const j = r.json;
      const files = j?.files || [];
      const need = ['atlas.png', 'rig.json', 'RigCharacter.gd'].filter(f => !files.includes(f));
      check(`rig ${id}`, j?.ok && !j.missingCount && !j.issueCount && !need.length,
        j ? `${j.parts} mảnh, ${Object.keys(j.clips).length} clip, ${j.issueCount} issue${need.length ? ', thiếu ' + need.join(',') : ''}${j.issues?.length ? ' | ' + j.issues[0].slice(0, 160) : ''}` : (r.stderr || r.stdout).slice(0, 200));
    }
    // 2) --init tạo khung bundle
    {
      const bpPath = path.join(root, 'presets', 'rigs', 'humanoid_7bone.json');
      const r = run(root, 'rig-build.mjs', ['--blueprint', bpPath, '--parts', path.join(tmp, 'init_parts'), '--init']);
      check('rig --init', r.status === 0 && fs.existsSync(path.join(tmp, 'init_parts', 'bundle.parts.json')), r.stdout.split('\n')[0].slice(0, 80));
    }
    // 3) pixel-art-studio source.json → pack Godot + GIF
    {
      const src = path.join(tmp, 'hero_source.json');
      fs.writeFileSync(src, JSON.stringify(samplePixelArtSource()));
      const out = path.join(tmp, 'hero');
      const r = run(root, 'sprite-ai.mjs', ['build', src, '--out', out]);
      const files = fs.existsSync(out) ? fs.readdirSync(out) : [];
      check('pixel-art-studio → Godot + GIF', r.json?.ok && files.some(f => f.endsWith('.tres')) && files.some(f => f.endsWith('.tscn')) && files.some(f => f.endsWith('.gif')),
        `${files.length} file, ${r.json?.motionCount ?? '?'} lỗi chuyển động`);
    }
    // 4) motion lint: phải bắt được khựng + chân nhấp nhô
    {
      const mk = (footRow, color) => { const b = new Uint8Array(16 * 16 * 4); for (let y = 2; y <= footRow; y++) for (let x = 6; x < 10; x++) { const o = (y * 16 + x) * 4; b[o] = color; b[o + 3] = 255; } return b; };
      const frozen = motionLint([mk(12, 10), mk(12, 10), mk(12, 20)], 16, 16, { clip: 'idle' }).issues.map(i => i.code);
      const drift = motionLint([mk(12, 1), mk(12, 2), mk(8, 3), mk(12, 4)], 16, 16, { clip: 'walk' }).issues.map(i => i.code);
      check('motion lint', frozen.includes('FRAME_FROZEN') && drift.includes('FOOT_DRIFT'), `bắt được: ${[...frozen, ...drift].join(',')}`);
    }
  } finally { fs.rmSync(tmp, { recursive: true, force: true }); }

  const bad = results.filter(r => !r.ok);
  for (const r of results) console.log(`${r.ok ? 'OK  ' : 'FAIL'} ${r.name}: ${r.detail}`);
  console.log(bad.length ? `SELFTEST FAIL ${bad.length}/${results.length}` : `SELFTEST OK ${results.length}/${results.length}`);
  return bad.length ? 1 : 0;
}
