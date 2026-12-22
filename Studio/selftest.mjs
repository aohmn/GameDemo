#!/usr/bin/env node
/**
 * selftest.mjs — one-command health check for the whole Studio (0 npm dependencies).
 * Runs: PixelArtStudio + SpriteStudio + Rig3D + VideoStudio selftests, reviews every VideoStudio template,
 * and smoke-tests bundle.mjs (Godot + YouTube) on a template. Prints "SELFTEST OK n/n" on success.
 *
 *   node selftest.mjs
 */
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const ROOT = path.dirname(fileURLToPath(import.meta.url));
const run = (cmd, args, opts = {}) => spawnSync(cmd, args, { encoding: 'utf8', timeout: 280000, ...opts });
const results = [];
const check = (name, ok, detail = '') => {
  results.push(!!ok);
  console.log(`${ok ? 'OK  ' : 'FAIL'} ${name}${detail ? `: ${String(detail).split('\n')[0].slice(0, 160)}` : ''}`);
};
const tail = r => (r.stdout || r.stderr || '').trim().split('\n').filter(Boolean).pop() || '';
const work = fs.mkdtempSync(path.join(os.tmpdir(), 'studio-selftest-'));

try {
  // 1. Per-tool selftests
  const py = ['python3', 'python'].find(c => run(c, ['--version']).status === 0);
  if (py) {
    const r = run(py, [path.join(ROOT, 'PixelArtStudio/scripts/selftest.py')]);
    check('PixelArtStudio selftest', r.status === 0, tail(r));
  } else check('PixelArtStudio selftest', false, 'python3 not found (needs Python 3.10+ and Pillow)');
  for (const tool of ['SpriteStudio/sprite-ai.mjs', 'Rig3D/rig3d.mjs', 'VideoStudio/video-ai.mjs']) {
    const r = run('node', [path.join(ROOT, tool), 'selftest'], { cwd: work });
    check(`${tool.split('/')[0]} selftest`, r.status === 0 && /SELFTEST OK/.test(r.stdout || ''), tail(r));
  }

  // 2. Every shipped template must review clean in every caption language
  const tplDir = path.join(ROOT, 'VideoStudio/presets/templates');
  const templates = fs.readdirSync(tplDir).filter(f => f.endsWith('.video.json'));
  for (const f of templates) {
    const bad = [];
    for (const lang of ['en', 'vi', 'both']) {
      const r = run('node', [path.join(ROOT, 'VideoStudio/video-ai.mjs'), 'review', path.join(tplDir, f), '--lang', lang, '--json'], { cwd: work });
      let d = null;
      try { d = JSON.parse(r.stdout); } catch { /* handled below */ }
      if (!d || !d.ok || d.issueCount) bad.push(`${lang}: ${d ? d.issues.join(' | ') : 'no JSON output'}`);
    }
    check(`template ${f}`, !bad.length, bad.join(' ; ') || 'review clean (en/vi/both)');
  }

  // 3. bundle smoke test (ASCII sample -> Godot pack + YouTube mp4)
  const out = path.join(work, 'dist');
  const r = run('node', [path.join(ROOT, 'bundle.mjs'), path.join(tplDir, 'sprite_demo.video.json'), '--out', out, '--targets', 'godot,youtube', '--draft', '--no-gif', '--json'], { cwd: work });
  let b = null;
  try { b = JSON.parse(r.stdout); } catch { /* handled below */ }
  const handoff = fs.existsSync(path.join(out, 'godot_handoff', 'GAME_AGENT.md'));
  check('bundle godot+youtube', b && b.ok && b.targets.godot?.ok && b.targets.youtube?.ok && handoff, b ? (b.errors || []).join(' | ') || 'ok' : tail(r));
} finally {
  fs.rmSync(work, { recursive: true, force: true });
}

const passed = results.filter(Boolean).length;
console.log(`SELFTEST ${passed === results.length ? 'OK' : 'FAILED'} ${passed}/${results.length}`);
process.exit(passed === results.length ? 0 : 1);
