// lib/selftest.mjs — `node sprite-ai.mjs selftest`: kiểm tra xuất Godot/GIF từ JSON legacy pixel-art-studio + motion lint.
// Không ghi gì vào thư mục tool.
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
    // 1) JSON legacy pixel-art-studio (source.json) → pack Godot + GIF
    {
      const src = path.join(tmp, 'hero_source.json');
      fs.writeFileSync(src, JSON.stringify(samplePixelArtSource()));
      const out = path.join(tmp, 'hero');
      const r = run(root, 'sprite-ai.mjs', ['build', src, '--out', out]);
      const files = fs.existsSync(out) ? fs.readdirSync(out) : [];
      check('legacy pixel-art-studio → Godot + GIF', r.json?.ok && files.some(f => f.endsWith('.tres')) && files.some(f => f.endsWith('.tscn')) && files.some(f => f.endsWith('.gif')),
        `${files.length} file, ${r.json?.motionCount ?? '?'} lỗi chuyển động`);
    }
    // 2) motion lint: phải bắt được khựng + chân nhấp nhô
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
