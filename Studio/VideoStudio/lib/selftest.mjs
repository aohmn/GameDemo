// lib/selftest.mjs — `node video-ai.mjs selftest`: end-to-end verification in /tmp.
// Tests schema, lint, storyboard PNG, GIF, multi-track audio (no -shortest!), vo_script (EN default),
// mux-vo (ducking + loudnorm=-14), gameplay layers (parallax, tilemap, particles, damage_text, hud, camera.follow),
// bilingual captions (en/vi/both), shot cache hits, and real SpriteStudio rig.json rendering.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { detectFfmpeg, probeMediaDuration } from './encoder.mjs';

const run = (root, script, args) => {
  const r = spawnSync(process.execPath, [path.join(root, script), ...args], {
    encoding: 'utf8',
    maxBuffer: 32 * 1024 * 1024,
  });
  const line = (r.stdout || '').trim().split('\n').reverse().find(l => l.startsWith('{'));
  let json = null;
  try { json = line ? JSON.parse(line) : null; } catch { /* ignore */ }
  return { status: r.status, stdout: r.stdout || '', stderr: r.stderr || '', json };
};

function writeSineWav(filePath, durationSec, freqHz = 440, amp = 0.2) {
  const sr = 16000;
  const count = Math.floor(sr * durationSec);
  const dataBytes = count * 2;
  const buf = Buffer.alloc(44 + dataBytes);
  buf.write('RIFF', 0);
  buf.writeUInt32LE(36 + dataBytes, 4);
  buf.write('WAVE', 8);
  buf.write('fmt ', 12);
  buf.writeUInt32LE(16, 16);
  buf.writeUInt16LE(1, 20);
  buf.writeUInt16LE(1, 22);
  buf.writeUInt32LE(sr, 24);
  buf.writeUInt32LE(sr * 2, 28);
  buf.writeUInt16LE(2, 32);
  buf.writeUInt16LE(16, 34);
  buf.write('data', 36);
  buf.writeUInt32LE(dataBytes, 40);
  for (let i = 0; i < count; i++) {
    const t = i / sr;
    const env = Math.min(1, t / 0.02) * Math.min(1, (durationSec - t) / 0.04);
    const s = Math.round(Math.sin(2 * Math.PI * freqHz * t) * amp * env * 32767);
    buf.writeInt16LE(s, 44 + i * 2);
  }
  fs.writeFileSync(filePath, buf);
}

export async function runSelfTest(root) {
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'video-selftest-'));
  const results = [];
  const check = (name, ok, detail) => results.push({ name, ok: !!ok, detail });

  try {
    const heroPath = path.join(tmp, 'hero.ascii.json');
    fs.writeFileSync(heroPath, JSON.stringify({
      name: 'hero',
      fps: 6,
      pad: 1,
      autoOutline: '#1a1426',
      palette: { '.': null, 'h': '#f5c6a3', 'r': '#c93c44', 'b': '#3f6e9c' },
      frames: [
        { clip: 'idle', grid: ['..hh..', '..hh..', '.rrrr.', '..bb..', '.b..b.'] },
        { clip: 'idle', grid: ['......', '..hh..', '..hh..', '.rrrr.', '.b..b.'] },
      ],
    }));
    const shortBgm = path.join(tmp, 'short_bgm.wav');
    const sfxPop = path.join(tmp, 'pop.wav');
    const voClip = path.join(tmp, 'vo.wav');
    writeSineWav(shortBgm, 0.45, 220, 0.18);
    writeSineWav(sfxPop, 0.18, 880, 0.35);
    writeSineWav(voClip, 0.8, 330, 0.3);

    // 1) Intentional bad spec to verify lint catches errors
    const badPath = path.join(tmp, 'bad.video.json');
    fs.writeFileSync(badPath, JSON.stringify({
      name: 'bad',
      format: 'pixel_4x',
      assets: { ghost: 'nope.png', hero: heroPath },
      shots: [{
        id: 's01',
        duration: 4.5,
        camera: { follow: 'missing_hero' },
        layers: [
          { type: 'sprite', asset: 'hero', scale: 2.5, frame: 0 },
          { type: 'text', text: 'Too wide text to fit inside the canvas without maxWidth set', x: 10, y: 10, scale: 3 },
        ],
      }],
    }));
    const badRv = run(root, 'video-ai.mjs', ['review', badPath, '--json']);
    const codes = (badRv.json?.issues || []).map(i => (/^\[([A-Z_]+)\]/.exec(i) || [])[1] || '');
    check(
      'lint catches errors',
      codes.includes('MISSING_ASSET') && codes.includes('SPRITE_BLUR') && codes.includes('TEXT_OVERFLOW') && codes.includes('MISSING_TARGET'),
      `caught: ${[...new Set(codes)].join(', ')}`,
    );

    // 2) Gameplay 2-shot spec with parallax, tilemap, particles, damage_text, hud, camera.follow, bilingual EN/VI
    const goodPath = path.join(tmp, 'demo.video.json');
    fs.writeFileSync(goodPath, JSON.stringify({
      name: 'demo',
      width: 320,
      height: 180,
      fps: 10,
      assets: { hero: heroPath, bgm: shortBgm, pop: sfxPop },
      audio: [{ asset: 'bgm', at: 0.2, gain: 0.4, loop: false }],
      shots: [
        {
          id: 's01',
          duration: 1.0,
          transitionOut: { type: 'wipe_px', duration: 0.3 },
          camera: { follow: 'hero', offsetY: -10, minX: 0, maxX: 120, minY: 0, maxY: 0 },
          layers: [
            { type: 'parallax', speedX: 0.4 },
            { type: 'tilemap', tileSize: 16, scale: 1, y: 132, grid: ['GGGGGGGGGGGGGGGGGGGGGGGGGG', 'DDDDDDDDDDDDDDDDDDDDDDDDDD'] },
            { id: 'hero', type: 'sprite', asset: 'hero', x: [{ t: 0, v: 90 }, { t: 1, v: 210 }], y: 134, anchor: 'bottom', scale: 4, shadow: true },
            { type: 'hud', label: 'HERO', hp: 90, maxHp: 100, stage: '1-1', score: 100 },
          ],
          captions: [{ at: 0.1, dur: 0.8, en: 'Stage 1-1', vi: 'Màn 1-1' }],
          sfx: [{ asset: 'pop', at: 0.2, gain: 0.7 }],
          vo: { en: 'Welcome to Stage 1-1.', vi: 'Chào mừng đến màn 1-1.' },
        },
        {
          id: 's02',
          duration: 1.0,
          layers: [
            { type: 'parallax', scrollX: 80, speedX: 0.3 },
            { type: 'particles', preset: 'burst', x: 190, y: 100, burstAt: 0.2, dur: 0.6, count: 16 },
            { type: 'sprite', asset: 'hero', x: 190, y: 120, anchor: 'bottom', scale: 4, flash: [{ t: 0, v: 0 }, { t: 0.2, v: 1 }, { t: 0.4, v: 0 }] },
            { type: 'damage_text', text: '-42!', x: 190, y: 78, at: 0.2, dur: 0.7, crit: true, scale: 2 },
          ],
          captions: [{ at: 0.1, dur: 0.8, en: 'Critical hit!', vi: 'Đòn chí mạng!' }],
          sfx: [{ asset: 'pop', at: 0.1, gain: 0.6 }],
        },
      ],
    }));

    const goodRv = run(root, 'video-ai.mjs', ['review', goodPath, '--json']);
    check('review gameplay spec (EN default)', goodRv.json?.ok === true && goodRv.json?.lang === 'en', `lang=${goodRv.json?.lang}, issues=${goodRv.json?.issueCount}`);

    // 3) Bilingual check (--lang both & --lang vi)
    const voEn = run(root, 'video-ai.mjs', ['vo-script', goodPath, '--out', path.join(tmp, 'vo_en'), '--json']);
    const voBothPath = path.join(tmp, 'vo_both');
    run(root, 'video-ai.mjs', ['vo-script', goodPath, '--lang', 'both', '--out', voBothPath, '--json']);
    const voJson = JSON.parse(fs.readFileSync(path.join(voBothPath, 'demo_vo_script.json'), 'utf8'));
    check('EN default + bilingual VO script', voEn.json?.lang === 'en' && voJson.segments[0]?.text_en === 'Welcome to Stage 1-1.' && voJson.segments[0]?.text_vi.includes('Chào mừng'), `default=${voEn.json?.lang}`);

    // 4) Build with --cache (cold then warm!)
    const cacheDir = path.join(tmp, 'cache');
    const buildOut = path.join(tmp, 'out');
    const ff = detectFfmpeg();
    const fmt = ff ? 'mp4' : 'gif';
    const b1 = run(root, 'video-ai.mjs', ['build', goodPath, '--out', buildOut, '--format', fmt, '--cache', '--cache-dir', cacheDir, '--json']);
    const b2 = run(root, 'video-ai.mjs', ['build', goodPath, '--out', buildOut, '--format', fmt, '--lang', 'en', '--cache', '--cache-dir', cacheDir, '--json']);
    check(
      `build (${fmt}) + shot cache`,
      b1.status === 0 && b2.status === 0 && b2.json?.cache?.hits > 0 && fs.existsSync(path.join(buildOut, 'demo_vo_script.json')),
      `warm cache hits=${b2.json?.cache?.hits}/${(b2.json?.cache?.hits || 0) + (b2.json?.cache?.misses || 0)}`,
    );

    if (ff) {
      const mp4Path = path.join(buildOut, 'demo.mp4');
      const dur = probeMediaDuration(mp4Path, ff.bin);
      check('no -shortest truncation', dur !== null && dur >= 1.9, `dur=${dur?.toFixed(2)}s (BGM=0.45s, video=2.0s)`);
      const muxOut = path.join(tmp, 'demo_vo.mp4');
      const mx = run(root, 'video-ai.mjs', ['mux-vo', mp4Path, voClip, '--out', muxOut, '--lufs', '-14', '--json']);
      const muxDur = probeMediaDuration(muxOut, ff.bin);
      check('mux-vo ducking + loudnorm', mx.status === 0 && mx.json?.ok && mx.json?.ducked && muxDur >= 1.9, `dur=${muxDur?.toFixed(2)}s, lufs=${mx.json?.lufs}`);
    }

    // 5) Real SpriteStudio rig.json test (if sibling SpriteStudio exists)
    const bpPath = path.resolve(root, '..', 'SpriteStudio', 'presets', 'rigs', 'humanoid_7bone.json');
    const anPath = path.resolve(root, '..', 'SpriteStudio', 'presets', 'rigs', 'humanoid_7bone.anims.json');
    const rigBuild = path.resolve(root, '..', 'SpriteStudio', 'rig-build.mjs');
    if (fs.existsSync(bpPath) && fs.existsSync(rigBuild)) {
      const bp = JSON.parse(fs.readFileSync(bpPath, 'utf8'));
      const partsDir = path.join(tmp, 'rig_parts');
      const rigOut = path.join(tmp, 'rig_out');
      fs.mkdirSync(partsDir, { recursive: true });
      const parts = {};
      for (const p of bp.parts) {
        const [w, h] = p.size;
        parts[p.id] = Array.from({ length: h }, (_, y) => Array.from({ length: w }, (_, x) => (x > 1 && y > 1 && x < w - 2 && y < h - 2 ? 'a' : '.')).join(''));
      }
      fs.writeFileSync(path.join(partsDir, 'bundle.parts.json'), JSON.stringify({ palette: { a: '#648eb5' }, parts }));
      const rb = spawnSync(process.execPath, [rigBuild, '--blueprint', bpPath, '--parts', partsDir, '--anims', anPath, '--out', rigOut], { encoding: 'utf8' });
      const rigJson = path.join(rigOut, 'rig.json');
      if (rb.status === 0 && fs.existsSync(rigJson)) {
        const rigSpec = path.join(tmp, 'rig_test.video.json');
        fs.writeFileSync(rigSpec, JSON.stringify({
          name: 'rig_test', width: 256, height: 180, fps: 10,
          assets: { knight: rigJson },
          shots: [{ id: 'r1', duration: 0.6, layers: [{ type: 'rig', asset: 'knight', clip: 'walk', angle: 'W', x: 128, y: 150, anchor: 'bottom', scale: 2, shadow: true }] }],
        }));
        const rr = run(root, 'shot-render.mjs', [rigSpec, '--shot', 'r1', '--out', path.join(tmp, 'rig_w.png'), '--json']);
        check('SpriteStudio rig.json render (mirror W)', rr.status === 0 && fs.existsSync(path.join(tmp, 'rig_w.png')), 'rendered walk @ angle W');
      } else {
        check('SpriteStudio rig.json render (mirror W)', false, 'rig-build failed');
      }
    }

    // 6) Bilingual storyboard check (--lang both)
    const sbBoth = path.join(tmp, 'board_both.png');
    const sb = run(root, 'video-ai.mjs', ['storyboard', goodPath, '--lang', 'both', '--out', sbBoth, '--json']);
    check('storyboard bilingual PNG', sb.status === 0 && fs.existsSync(sbBoth), `${sb.json?.width}x${sb.json?.height}, lang=${sb.json?.lang}`);
  } finally {
    fs.rmSync(tmp, { recursive: true, force: true });
  }

  const bad = results.filter(r => !r.ok);
  for (const r of results) console.log(`${r.ok ? 'OK  ' : 'FAIL'} ${r.name}: ${r.detail}`);
  console.log(bad.length ? `SELFTEST FAIL ${bad.length}/${results.length}` : `SELFTEST OK ${results.length}/${results.length}`);
  return bad.length ? 1 : 0;
}
