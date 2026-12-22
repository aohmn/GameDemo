#!/usr/bin/env node
/**
 * shot-render.mjs — Debug helper to render a single shot (PNG frame or short GIF)
 * without re-rendering the entire video timeline.
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { readJson, normalizeSpec } from './lib/schema.mjs';
import { loadAllAssets } from './lib/sprite-bridge.mjs';
import { renderShotFrame } from './lib/compositor.mjs';
import { encodePNG } from './lib/png.mjs';
import { encodeGif } from './lib/gif.mjs';

const ROOT = path.dirname(fileURLToPath(import.meta.url));
const args = process.argv.slice(2);
const hasFlag = f => args.includes(f);
const getVal = (f, fb = null) => {
  const i = args.indexOf(f);
  return i >= 0 && args[i + 1] && !args[i + 1].startsWith('--') ? args[i + 1] : fb;
};

if (!args.length || hasFlag('--help') || hasFlag('-h')) {
  console.log(`Usage:
  node shot-render.mjs <file.video.json> --shot <id> [--frame N] [--lang en|vi|both] [--out shot.png|shot.gif] [--json]`);
  process.exit(0);
}

const input = args.find((x, i) => !x.startsWith('--') && !['--shot', '--frame', '--out', '--lang'].includes(args[i - 1]));
const shotId = getVal('--shot');
const lang = getVal('--lang');
if (!input || !fs.existsSync(input) || !shotId) {
  console.error(JSON.stringify({ ok: false, error: 'Requires <file.video.json> and --shot <id>' }));
  process.exit(1);
}

const spec = normalizeSpec(readJson(input), input, ROOT, lang ? { lang } : {});
const shot = spec.shots.find(s => s.id === shotId);
if (!shot) {
  console.error(JSON.stringify({ ok: false, error: `Không thấy shot "${shotId}" (có: ${spec.shots.map(s => s.id).join(', ')})` }));
  process.exit(1);
}

const { assets } = loadAllAssets(spec, ROOT);
const outPath = path.resolve(getVal('--out', `${spec.name}_${shot.id}.png`));
fs.mkdirSync(path.dirname(outPath), { recursive: true });

if (outPath.toLowerCase().endsWith('.gif')) {
  const frames = [];
  const delays = [];
  const ms = 1000 / spec.fps;
  for (let f = 0; f < shot.frameCount; f++) {
    frames.push(renderShotFrame(spec, assets, shot, f));
    delays.push(ms);
  }
  fs.writeFileSync(outPath, encodeGif(frames, spec.width, spec.height, delays, true));
} else {
  const frameIdx = Math.max(0, Math.min(shot.frameCount - 1, Number(getVal('--frame', Math.floor(shot.frameCount / 2)))));
  const px = renderShotFrame(spec, assets, shot, frameIdx);
  fs.writeFileSync(outPath, encodePNG(px, spec.width, spec.height));
}

if (hasFlag('--json')) {
  console.log(JSON.stringify({ ok: true, shot: shot.id, out: outPath, size: `${spec.width}x${spec.height}` }));
} else {
  console.log(`OK   Đã xuất shot ${shot.id}: ${outPath}`);
}
