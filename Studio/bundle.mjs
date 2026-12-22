#!/usr/bin/env node
/**
 * bundle.mjs — 3-in-1 AI CLI Orchestrator for Studio (0 npm dependencies).
 * Exports Godot 4 asset packs + TikTok (9:16 + VO pack) + YouTube (16:9 + VO pack)
 * sequentially from a single project.video.json spec.
 */
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { pack as handoffPack } from './handoff.mjs';
import { readJson, normalizeSpec, resolveAssetPath } from './VideoStudio/lib/schema.mjs';
import { loadAllAssets } from './VideoStudio/lib/sprite-bridge.mjs';
import { renderFrameAt } from './VideoStudio/lib/compositor.mjs';
import { encodePNG } from './VideoStudio/lib/png.mjs';

const ROOT = path.dirname(fileURLToPath(import.meta.url));
const SPRITE_CLI = path.join(ROOT, 'SpriteStudio', 'sprite-ai.mjs');
const RIG3D_CLI = path.join(ROOT, 'Rig3D', 'rig3d.mjs');
const VIDEO_CLI = path.join(ROOT, 'VideoStudio', 'video-ai.mjs');
const VIDEO_ROOT = path.join(ROOT, 'VideoStudio');


// ASCII (grid) JSON -> pixel-art-studio source.json (rows), since sprite-ai build only reads the latter.
function asciiToSource(spec, name) {
  const rawFrames = Array.isArray(spec.frames) && spec.frames.length ? spec.frames : [spec];
  const gridOf = f => {
    const layers = Array.isArray(f.layers) && f.layers.length ? f.layers.map(l => l?.grid).filter(Array.isArray) : [f.grid];
    return layers.filter(Array.isArray);
  };
  const all = rawFrames.map(gridOf);
  const h = Math.max(1, ...all.map(g => Math.max(0, ...g.map(x => x.length))));
  const w = Math.max(1, ...all.flatMap(g => g.flatMap(x => x.map(r => String(r).length))));
  const fps = Number(spec.fps) || 6;
  const frames = rawFrames.map((f, i) => {
    const rows = [];
    for (let y = 0; y < h; y++) {
      let row = '';
      for (let x = 0; x < w; x++) {
        let ch = '.';
        for (const g of all[i]) { const c = String(g[y] ?? '')[x] ?? '.'; if (c !== '.' && c !== ' ') ch = c; }
        row += ch;
      }
      rows.push(row);
    }
    return { name: `${String(f.clip || f.anim || 'idle')}-${String(i).padStart(2, '0')}`, duration_ms: Math.max(1, Math.round(1000 / fps)), rows };
  });
  const palette = {};
  for (const [k, v] of Object.entries(spec.palette || {})) if (k.length === 1 && k !== '.' && !/\s/.test(k)) palette[k] = v;
  return { version: 1, name, canvas: [w, h], pivot: [Math.floor(w / 2), h], palette, frames };
}

const args = process.argv.slice(2);
const hasFlag = f => args.includes(f);
const getVal = (f, fb = null) => {
  const i = args.indexOf(f);
  return i >= 0 && args[i + 1] && !args[i + 1].startsWith('--') ? args[i + 1] : fb;
};

const help = () => console.log(`Usage:
  node bundle.mjs <project.video.json> --out ./dist [options]

Options:
  --targets godot,tiktok,youtube   Comma-separated targets (default: godot,tiktok,youtube)
  --draft                          Fast mobile presets (9_16_fast, 16_9_360p_fast)
  --yt-720p                        Use 16_9_720p instead of 16_9_1080p for YouTube
  --lang en|vi|both                Override caption/VO language (default: en or spec.lang)
  --cache                          Enable per-shot frame cache
  --cache-dir <dir>                Cache directory (default: .video-work/cache)
  --no-gif                         Skip preview GIF generation for faster MP4 builds
  --lufs <num>                     Target loudness (default: -14)
  --scale <num>                    SpriteStudio build scale for Godot packs (default: 2)
  --json                           Single-line JSON report`);

const VALUE_FLAGS = ['--out', '--targets', '--lang', '--cache-dir', '--lufs', '--scale', '--ffmpeg'];
const input = args.find((x, i) => !x.startsWith('--') && (i === 0 || !VALUE_FLAGS.includes(args[i - 1])));

if (!input || hasFlag('--help') || hasFlag('-h')) {
  help();
  process.exit(input ? 0 : 2);
}
if (!fs.existsSync(input)) {
  console.error(JSON.stringify({ ok: false, error: `Input not found: ${input}` }));
  process.exit(1);
}

const outRoot = path.resolve(getVal('--out', './dist'));
fs.mkdirSync(outRoot, { recursive: true });

const targets = String(getVal('--targets', 'godot,tiktok,youtube'))
  .split(',')
  .map(s => s.trim().toLowerCase())
  .filter(Boolean);
const draft = hasFlag('--draft');
const yt720p = hasFlag('--yt-720p');
const lang = getVal('--lang', null);
const useCache = hasFlag('--cache');
const cacheDir = path.resolve(getVal('--cache-dir', '.video-work/cache'));
const noGif = hasFlag('--no-gif');
const lufs = Number(getVal('--lufs', '-14'));
const scale = String(getVal('--scale', '2'));
const ffPath = getVal('--ffmpeg', null);
const jsonOut = hasFlag('--json');

const raw = readJson(input);
const baseSpec = normalizeSpec(raw, input, VIDEO_ROOT, { lang });

function runNode(script, scriptArgs) {
  const r = spawnSync(process.execPath, [script, ...scriptArgs], { encoding: 'utf8' });
  if (r.status !== 0) {
    throw new Error(`${path.basename(script)} failed (${r.status}): ${(r.stderr || r.stdout || '').trim().slice(0, 600)}`);
  }
  const line = (r.stdout || '').trim().split('\n').pop() || '{}';
  try { return JSON.parse(line); } catch { return { ok: true, raw: line }; }
}

function writeCoverPng(spec, outPath) {
  const { assets } = loadAllAssets(spec, VIDEO_ROOT);
  const coverFrame = Math.min(Math.max(0, spec.totalFrames - 1), Math.floor(spec.fps * 0.4));
  const buf = renderFrameAt(spec, assets, coverFrame);
  fs.writeFileSync(outPath, encodePNG(buf, spec.width, spec.height, 3));
}

function writeCaptionTxt(spec, target, outPath) {
  const variant = raw.variants?.[target] || {};
  const lines = [];
  if (variant.caption) lines.push(variant.caption);
  else lines.push(spec.title);
  if (Array.isArray(variant.hashtags) && variant.hashtags.length) {
    lines.push('', variant.hashtags.join(' '));
  }
  fs.writeFileSync(outPath, lines.join('\n') + '\n');
}

const report = {
  ok: true,
  project: baseSpec.name,
  lang: baseSpec.lang,
  draft,
  out: outRoot,
  targets: {},
  errors: [],
};

// 1. Godot 4 asset packs (from SpriteStudio sources referenced in assets{})
if (targets.includes('godot')) {
  const godotDir = path.join(outRoot, 'godot');
  fs.mkdirSync(godotDir, { recursive: true });
  const built = [];
  const skipped = [];

  for (const [id, def] of Object.entries(raw.assets || {})) {
    const defObj = typeof def === 'string' ? { src: def } : def;
    if (!defObj?.src) continue;
    const ext = path.extname(defObj.src).toLowerCase();
    if (ext !== '.json') continue;
    const full = resolveAssetPath(defObj.src, baseSpec.baseDir, VIDEO_ROOT);
    if (!full || !fs.existsSync(full)) {
      skipped.push({ id, reason: `not found: ${defObj.src}` });
      continue;
    }
    const assetJson = readJson(full);
    // Rig3D spec (.rig3d.json): render Godot 4 pack via Rig3D
    if (assetJson.format === 'studio-rig3d' && Array.isArray(assetJson.bones) && Array.isArray(assetJson.shapes)) {
      const dstDir = path.join(godotDir, id);
      try {
        runNode(RIG3D_CLI, ['render', full, '--out', dstDir, '--godot', '--no-gif', '--json']);
        built.push({ id, type: 'rig3d', out: dstDir });
      } catch (e) {
        report.ok = false;
        report.errors.push(`godot:${id}: ${e.message}`);
      }
      continue;
    }
    // Pre-built Rig3D output directory (rig3d.json + atlas.png + .tres/.tscn)
    if (assetJson.format === 'studio-rig3d' && assetJson.atlas && assetJson.clips) {
      const dstDir = path.join(godotDir, id);
      fs.mkdirSync(dstDir, { recursive: true });
      const srcDir = path.dirname(full);
      for (const name of fs.readdirSync(srcDir)) {
        const s = path.join(srcDir, name);
        if (fs.statSync(s).isFile()) fs.copyFileSync(s, path.join(dstDir, name));
      }
      built.push({ id, type: 'rig3d', out: dstDir });
      continue;
    }
    // ASCII source: build Godot 4 pack via SpriteStudio
    const isAscii = Array.isArray(assetJson.grid)
      || (Array.isArray(assetJson.layers) && assetJson.layers.some(l => Array.isArray(l?.grid)))
      || (Array.isArray(assetJson.frames) && assetJson.frames.some(f => Array.isArray(f?.grid) || (Array.isArray(f?.layers) && f.layers.some(l => Array.isArray(l?.grid)))));
    if (isAscii) {
      const dstDir = path.join(godotDir, id);
      try {
        const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'bundle-ascii-'));
        try {
          const safeName = String(id).replace(/[^a-zA-Z0-9_-]/g, '_') || 'asset';
          const srcFile = path.join(tmp, `${safeName}.source.json`);
          fs.writeFileSync(srcFile, JSON.stringify(asciiToSource(assetJson, safeName)));
          runNode(SPRITE_CLI, ['build', srcFile, '--out', dstDir, '--scale', scale, '--json']);
        } finally { fs.rmSync(tmp, { recursive: true, force: true }); }
        built.push({ id, type: 'ascii', out: dstDir });
      } catch (e) {
        report.ok = false;
        report.errors.push(`godot:${id}: ${e.message}`);
      }
    } else {
      if (assetJson.format === 'sprite-asset-pack') {
        const dstDir = path.join(godotDir, id);
        fs.mkdirSync(dstDir, { recursive: true });
        const stem = path.basename(full).replace(/\.asset\.json$/i, '');
        for (const n of fs.readdirSync(path.dirname(full))) {
          if (n.startsWith(stem + '.') || n.startsWith(stem + '_')) fs.copyFileSync(path.join(path.dirname(full), n), path.join(dstDir, n));
        }
        built.push({ id, type: 'pack', out: dstDir });
      } else skipped.push({ id, reason: 'not a sprite/rig json' });
    }
  }
  if (built.length) {
    const h = handoffPack(built.map(b => b.out), path.join(outRoot, 'godot_handoff'));
    if (!h.ok) { report.ok = false; report.errors.push(...h.errors.map(e => `handoff: ${e}`)); }
  }
  report.targets.godot = { ok: report.errors.length === 0, dir: godotDir, built, skipped };
}

// 2 & 3. Video targets (sequential for low RAM on Android/Termux)
for (const target of ['tiktok', 'youtube']) {
  if (!targets.includes(target)) continue;
  const preset = target === 'tiktok'
    ? (draft ? '9_16_fast' : '9_16_short')
    : (draft ? '16_9_360p_fast' : (yt720p ? '16_9_720p' : '16_9_1080p'));
  const tDir = path.join(outRoot, target);
  fs.mkdirSync(tDir, { recursive: true });

  const cliArgs = [
    'build', input,
    '--out', tDir,
    '--preset', preset,
    '--target', target,
    '--format', 'auto',
    '--vo-pack',
    '--lufs', String(lufs),
    '--json',
  ];
  if (lang) cliArgs.push('--lang', lang);
  if (useCache) cliArgs.push('--cache', '--cache-dir', cacheDir);
  if (noGif) cliArgs.push('--no-gif');
  if (ffPath) cliArgs.push('--ffmpeg', ffPath);

  try {
    const res = runNode(VIDEO_CLI, cliArgs);
    const tSpec = normalizeSpec(raw, input, VIDEO_ROOT, { lang, format: preset, target });
    writeCoverPng(tSpec, path.join(tDir, 'cover.png'));
    writeCaptionTxt(tSpec, target, path.join(tDir, 'caption.txt'));
    report.targets[target] = {
      ok: !!res.ok,
      preset,
      dir: tDir,
      size: res.size,
      duration: res.duration,
      files: [...new Set([...(res.files || []), 'cover.png', 'caption.txt'])].sort(),
      cache: res.cache || null,
      issueCount: res.issueCount ?? 0,
    };
  } catch (e) {
    report.ok = false;
    report.errors.push(`${target}: ${e.message}`);
    report.targets[target] = { ok: false, preset, dir: tDir, error: e.message };
  }
}

const reportPath = path.join(outRoot, 'bundle.report.json');
fs.writeFileSync(reportPath, JSON.stringify(report, null, 2));

if (jsonOut) {
  console.log(JSON.stringify(report));
} else {
  console.log(`${report.ok ? 'OK  ' : 'FAIL'} Bundle -> ${outRoot} [${baseSpec.lang}]${draft ? ' (draft)' : ''}`);
  for (const [k, v] of Object.entries(report.targets)) {
    if (k === 'godot') console.log(`  godot   : ${v.built.length} built, ${v.skipped.length} skipped`);
    else console.log(`  ${k.padEnd(8)}: ${v.ok ? `${v.size} · ${v.duration}s · ${v.preset}` : `ERROR ${v.error}`}`);
  }
  console.log(`  report  : ${reportPath}`);
}
process.exit(report.ok ? 0 : 1);
