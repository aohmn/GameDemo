#!/usr/bin/env node
/**
 * video-check.mjs — Detailed QA checker & storyboard writer for VideoStudio specs.
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { readJson, normalizeSpec } from './lib/schema.mjs';
import { loadAllAssets } from './lib/sprite-bridge.mjs';
import { lintSpec, fmtLint } from './lib/lint.mjs';
import { writeStoryboardPNG } from './lib/storyboard.mjs';
import { detectFfmpeg } from './lib/encoder.mjs';

const ROOT = path.dirname(fileURLToPath(import.meta.url));
const args = process.argv.slice(2);
const hasFlag = f => args.includes(f);
const getVal = (f, fb = null) => {
  const i = args.indexOf(f);
  return i >= 0 && args[i + 1] && !args[i + 1].startsWith('--') ? args[i + 1] : fb;
};

if (!args.length || hasFlag('--help') || hasFlag('-h')) {
  console.log(`Dùng:
  node video-check.mjs <file.video.json> [--png board.png] [--per-shot 2] [--json]`);
  process.exit(0);
}

const input = args.find((x, i) => !x.startsWith('--') && !['--png', '--per-shot'].includes(args[i - 1]));
if (!input || !fs.existsSync(input)) {
  console.error(JSON.stringify({ ok: false, error: `Không tìm thấy file: ${input}` }));
  process.exit(1);
}

const spec = normalizeSpec(readJson(input), input, ROOT);
const { assets, errors: assetErrors } = loadAllAssets(spec, ROOT);
const lint = lintSpec(spec, assets, assetErrors);
const errorCount = lint.issues.filter(i => i.severity === 'error').length;
const warningCount = lint.issues.filter(i => i.severity !== 'error').length;
const ff = detectFfmpeg();

const pngOut = getVal('--png');
let board = null;
if (pngOut) {
  const outPath = path.resolve(pngOut);
  fs.mkdirSync(path.dirname(outPath), { recursive: true });
  board = writeStoryboardPNG(spec, assets, outPath, { perShot: Number(getVal('--per-shot', '2')) });
}

const report = {
  ok: errorCount === 0,
  name: spec.name,
  size: `${spec.width}x${spec.height}@${spec.fps}fps`,
  duration: +spec.totalDuration.toFixed(2),
  totalFrames: spec.totalFrames,
  shots: spec.shots.length,
  assetsLoaded: assets.size,
  ffmpeg: ff ? ff.version : null,
  errorCount,
  warningCount,
  issues: lint.issues.map(fmtLint),
  ...(board ? { storyboard: board.outPath } : {}),
};

if (hasFlag('--json')) {
  console.log(JSON.stringify(report));
} else {
  console.log(`${spec.name}: ${report.size} · ${report.duration}s · ${errorCount} lỗi, ${warningCount} cảnh báo`);
  console.log(`ffmpeg: ${report.ffmpeg || 'chưa có (chế độ thuần GIF/PNG)'}`);
  for (const l of report.issues) console.log(`  ${l}`);
  if (board) console.log(`PNG  Đã xuất storyboard: ${board.outPath}`);
}
process.exit(errorCount === 0 ? 0 : 1);
