#!/usr/bin/env node
/**
 * video-ai.mjs — AI CLI-only video & gameplay builder styled after Sprite Studio 3.0.
 * Zero npm dependencies. Works on mobile (Termux/Node.js) and PC.
 * Supports EN-default bilingual captions (en/vi/both), tilemap/parallax/particles/HUD/rig/camera.follow,
 * per-shot dependency caching with pruning, single-pass MP4+GIF export, multi-track audio (no -shortest),
 * vo_script / TikTok vo-pack (cues + add_vo.py), and fast mux-vo.
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { readJson, normalizeSpec, listPresets } from './lib/schema.mjs';
import { loadAllAssets } from './lib/sprite-bridge.mjs';
import { lintSpec, fmtLint } from './lib/lint.mjs';
import { renderFrameAt } from './lib/compositor.mjs';
import { writeStoryboardPNG } from './lib/storyboard.mjs';
import { collectAudioTracks, writeVoScriptFiles, writeVoPackFiles } from './lib/audio.mjs';
import { ShotCache, computeShotHash } from './lib/cache.mjs';
import { detectFfmpeg, writeGifFromRenderer, writePngSequence, encodeWithFfmpeg, muxVoWithFfmpeg } from './lib/encoder.mjs';

const ROOT = path.dirname(fileURLToPath(import.meta.url));
const args = process.argv.slice(2);
const cmd = args[0];

const hasFlag = flag => args.includes(flag);
const getVal = (flag, fallback = null) => {
  const i = args.indexOf(flag);
  return i >= 0 && args[i + 1] && !args[i + 1].startsWith('--') ? args[i + 1] : fallback;
};

const help = () => console.log(`Usage:
  node video-ai.mjs review <file.video.json> [--lang en|vi|both] [--preset <fmt>] [--target tiktok|youtube] [--json] [--full]
  node video-ai.mjs storyboard <file.video.json> [--out board.png] [--lang en|vi|both] [--preset <fmt>] [--target tiktok|youtube] [--per-shot 2] [--json]
  node video-ai.mjs vo-script <file.video.json> [--out ./dir] [--lang en|vi|both] [--target tiktok|youtube] [--json]
  node video-ai.mjs vo-pack <file.video.json> [--out ./dir] [--lang en|vi|both] [--target tiktok|youtube] [--lufs -14] [--json]
  node video-ai.mjs build <file.video.json> [--out ./dir] [--format auto|gif|mp4|webm|png|all] [--preset <fmt>] [--target tiktok|youtube] [--no-gif] [--vo-pack] [--lang en|vi|both] [--cache] [--cache-dir .video-work/cache] [--cache-max-mb 256] [--lufs -14] [--no-vo-script] [--ffmpeg <path>] [--json]
  node video-ai.mjs mux-vo <video.mp4> <vo.wav|mp3> [--bgm bgm.wav] [--out out.mp4] [--lufs -14] [--vo-at 0] [--vo-gain 1.0] [--bgm-gain 0.55] [--json]
  node video-ai.mjs list-presets [--json]
  node video-ai.mjs selftest

Notes:
  - 0 npm dependencies; runs on mobile (Termux/Node.js) and PC.
  - Default subtitle/VO language is English ("en"). Use --lang vi or --lang both for Vietnamese / bilingual.
  - Formats: 9_16_short, 9_16_fast, 16_9_1080p, 16_9_720p, 16_9_360p_fast, 1_1_square, pixel_4x.
  - --cache caches rendered shot frames on disk per-shot (only hashes assets used by that shot) and auto-prunes.`);

if (!cmd || cmd === '--help' || cmd === '-h') { help(); process.exit(0); }

if (cmd === 'selftest') {
  try { process.exit(await (await import('./lib/selftest.mjs')).runSelfTest(ROOT)); }
  catch (e) { console.error(JSON.stringify({ ok: false, error: e.message })); process.exit(1); }
}

if (cmd === 'list-presets') {
  const p = listPresets(ROOT);
  const ff = detectFfmpeg(getVal('--ffmpeg'));
  if (hasFlag('--json')) console.log(JSON.stringify({ ok: true, ffmpeg: ff ? ff.version : null, presets: p }));
  else {
    console.log(`ffmpeg: ${ff ? ff.version : 'not found (GIF/PNG only)'}`);
    for (const [k, v] of Object.entries(p)) console.log(`${k}: ${v.join(', ') || '(empty)'}`);
  }
  process.exit(0);
}

if (cmd === 'mux-vo') {
  const positional = args.filter((x, i) => i > 0 && !x.startsWith('--') && !['--bgm', '--out', '--lufs', '--vo-at', '--vo-gain', '--bgm-gain', '--ffmpeg'].includes(args[i - 1]));
  const videoPath = positional[0];
  const voPath = positional[1];
  if (!videoPath || !voPath) {
    console.error(JSON.stringify({ ok: false, error: 'Usage: node video-ai.mjs mux-vo <video.mp4> <vo.wav|mp3> [--bgm bgm.wav] [--out out.mp4] [--lufs -14]' }));
    process.exit(2);
  }
  const outPath = path.resolve(getVal('--out', videoPath.replace(/(\.[^.]+)$/, '_vo$1')));
  try {
    const res = await muxVoWithFfmpeg({
      videoPath: path.resolve(videoPath),
      voPath: path.resolve(voPath),
      bgmPath: getVal('--bgm') ? path.resolve(getVal('--bgm')) : null,
      outPath,
      lufs: Number(getVal('--lufs', '-14')),
      voAt: Number(getVal('--vo-at', '0')),
      voGain: Number(getVal('--vo-gain', '1.0')),
      bgmGain: Number(getVal('--bgm-gain', '0.55')),
      ffmpegPath: getVal('--ffmpeg'),
      keepBaseAudio: !hasFlag('--replace-audio'),
    });
    if (hasFlag('--json')) console.log(JSON.stringify({ ok: true, ...res }));
    else console.log(`OK   ${res.outPath} (${(res.bytes / 1024).toFixed(1)} KB, ducking=${res.ducked}, lufs=${res.lufs})`);
    process.exit(0);
  } catch (e) {
    console.error(JSON.stringify({ ok: false, error: e.message }));
    process.exit(1);
  }
}

const VALUE_FLAGS = ['--out', '--format', '--preset', '--target', '--per-shot', '--ffmpeg', '--max-gif-frames', '--crf', '--lufs', '--lang', '--cache-dir', '--cache-max-mb', '--input'];
const input = getVal('--input', args.find((x, i) => i > 0 && !x.startsWith('--') && !VALUE_FLAGS.includes(args[i - 1])));
if (!input) { help(); process.exit(2); }
if (!fs.existsSync(input)) {
  console.error(JSON.stringify({ ok: false, error: `Input not found: ${input}` }));
  process.exit(1);
}

const raw = readJson(input);
const spec = normalizeSpec(raw, input, ROOT, {
  lang: getVal('--lang', null),
  format: getVal('--preset', null),
  target: getVal('--target', null),
});
const { assets, errors: assetErrors } = loadAllAssets(spec, ROOT);
const lint = lintSpec(spec, assets, assetErrors);
const hasErrors = lint.issues.some(i => i.severity === 'error');
const formatted = lint.issues.map(fmtLint);

if (cmd === 'vo-script') {
  const outDir = path.resolve(getVal('--out', '.'));
  const res = writeVoScriptFiles(spec, outDir, { targetLufs: Number(getVal('--lufs', '-14')) });
  if (hasFlag('--json')) {
    console.log(JSON.stringify({ ok: true, lang: spec.lang, json: res.jsonPath, md: res.mdPath, segments: res.data.segmentCount }));
  } else {
    console.log(`OK   VO script (${spec.lang}, ${res.data.segmentCount} lines):`);
    console.log(`     ${res.jsonPath}`);
    console.log(`     ${res.mdPath}`);
  }
  process.exit(0);
}

if (cmd === 'vo-pack') {
  const outDir = path.resolve(getVal('--out', '.'));
  const res = writeVoPackFiles(spec, outDir, {
    packLayout: true,
    targetLufs: Number(getVal('--lufs', '-14')),
  });
  if (hasFlag('--json')) {
    console.log(JSON.stringify({ ok: true, lang: spec.lang, json: res.jsonPath, md: res.mdPath, py: res.pyPath, cues: res.data.cues.length }));
  } else {
    console.log(`OK   VO pack (${spec.lang}, ${res.data.cues.length} cues):`);
    console.log(`     ${res.jsonPath}`);
    console.log(`     ${res.mdPath}`);
    console.log(`     ${res.pyPath}`);
  }
  process.exit(0);
}

if (cmd === 'review') {
  if (hasFlag('--json')) {
    const out = {
      ok: !hasErrors,
      file: input,
      name: spec.name,
      lang: spec.lang,
      size: `${spec.width}x${spec.height}@${spec.fps}fps`,
      duration: +spec.totalDuration.toFixed(2),
      shots: spec.shots.length,
      issueCount: lint.issues.length,
      issues: formatted,
    };
    if (hasFlag('--full')) {
      out.shotTable = spec.shots.map(s => ({ id: s.id, start: +s.startSec.toFixed(2), dur: +s.duration.toFixed(2), layers: s.layers.length, captions: s.captions.length, sfx: s.sfx.length }));
    }
    console.log(JSON.stringify(out));
  } else {
    console.log(`${spec.name} [${spec.lang}]: ${spec.width}x${spec.height}@${spec.fps}fps · ${spec.totalDuration.toFixed(1)}s · ${spec.shots.length} shots · ${lint.issues.length} hints`);
    for (const l of formatted) console.log(`  ${l}`);
  }
  process.exit(hasErrors ? 1 : 0);
}

if (cmd === 'storyboard') {
  const outPath = path.resolve(getVal('--out', `${spec.name}_storyboard.png`));
  fs.mkdirSync(path.dirname(outPath), { recursive: true });
  const perShot = Number(getVal('--per-shot', '2'));
  const sb = writeStoryboardPNG(spec, assets, outPath, { perShot });
  if (hasFlag('--json')) {
    console.log(JSON.stringify({ ok: !hasErrors, lang: spec.lang, out: outPath, width: sb.width, height: sb.height, cells: sb.cells, issueCount: lint.issues.length, issues: formatted.slice(0, 12) }));
  } else {
    console.log(`PNG  Storyboard saved: ${outPath} (${sb.width}x${sb.height}, ${sb.cells} cells, lang=${spec.lang})`);
    for (const l of formatted) console.log(`  ${l}`);
  }
  process.exit(hasErrors ? 1 : 0);
}

if (cmd === 'build') {
  if (hasErrors) {
    console.error(JSON.stringify({ ok: false, error: 'Fatal errors found before build', issues: formatted }));
    process.exit(1);
  }
  const outDir = path.resolve(getVal('--out', spec.name));
  fs.mkdirSync(outDir, { recursive: true });

  const requested = (getVal('--format', 'auto') || 'auto').toLowerCase();
  const ffPath = getVal('--ffmpeg');
  const ff = detectFfmpeg(ffPath);
  const noGif = hasFlag('--no-gif');
  const wantGif = !noGif && (requested === 'auto' || requested === 'gif' || requested === 'all');
  const wantMp4 = requested === 'mp4' || requested === 'all' || (requested === 'auto' && !!ff);
  const wantWebm = requested === 'webm';
  const wantPng = requested === 'png' || requested === 'all';
  const targetLufs = Number(getVal('--lufs', '-14'));

  const useCache = hasFlag('--cache') || raw.cache === true;
  const cacheDir = path.resolve(getVal('--cache-dir', '.video-work/cache'));
  const cacheMaxMb = Math.max(16, Number(getVal('--cache-max-mb', '256')));
  const cache = useCache ? new ShotCache(cacheDir) : null;
  const shotHashes = useCache ? new Map(spec.shots.map(sh => [sh.id, computeShotHash(spec, sh, assets)])) : null;
  const renderFn = f => renderFrameAt(spec, assets, f, cache, shotHashes);

  const files = [];
  const warnings = [];

  const sbPath = path.join(outDir, `${spec.name}_storyboard.png`);
  writeStoryboardPNG(spec, assets, sbPath, { perShot: 2 });
  files.push(path.basename(sbPath));

  const hasVoContent = spec.shots.some(s => s.vo || (s.captions || []).length > 0);
  if (hasVoContent && !hasFlag('--no-vo-script')) {
    if (hasFlag('--vo-pack')) {
      const vo = writeVoPackFiles(spec, outDir, { packLayout: true, targetLufs });
      files.push(path.basename(vo.jsonPath), path.basename(vo.mdPath), path.basename(vo.pyPath));
    } else {
      const vo = writeVoScriptFiles(spec, outDir, { targetLufs });
      files.push(path.basename(vo.jsonPath), path.basename(vo.mdPath));
    }
  }

  const audioTracks = collectAudioTracks(spec, assets);
  let gifDone = false;
  const gifPath = path.join(outDir, `${spec.name}_preview.gif`);
  const maxGifFrames = Number(getVal('--max-gif-frames', '180'));

  if (wantMp4) {
    if (!ff) {
      if (requested === 'mp4') {
        console.error(JSON.stringify({ ok: false, error: 'ffmpeg not found for MP4 export. Install ffmpeg or use --format gif.' }));
        process.exit(1);
      }
      warnings.push('ffmpeg not found; skipped MP4 and exported GIF + storyboard.');
    } else {
      const mp4Path = path.join(outDir, `${spec.name}.mp4`);
      await encodeWithFfmpeg(spec, renderFn, mp4Path, {
        ffmpegPath: ffPath,
        crf: Number(getVal('--crf', '22')),
        audioTracks,
        targetLufs,
        captureGif: wantGif ? { outPath: gifPath, maxFrames: maxGifFrames } : null,
      });
      files.push(path.basename(mp4Path));
      if (wantGif && fs.existsSync(gifPath)) {
        files.push(path.basename(gifPath));
        gifDone = true;
      }
    }
  }

  if (wantWebm) {
    if (!ff) {
      console.error(JSON.stringify({ ok: false, error: 'ffmpeg not found for WebM export.' }));
      process.exit(1);
    }
    const webmPath = path.join(outDir, `${spec.name}.webm`);
    await encodeWithFfmpeg(spec, renderFn, webmPath, {
      ffmpegPath: ffPath,
      crf: Number(getVal('--crf', '32')),
      audioTracks,
      targetLufs,
      captureGif: (wantGif && !gifDone) ? { outPath: gifPath, maxFrames: maxGifFrames } : null,
    });
    files.push(path.basename(webmPath));
    if (wantGif && !gifDone && fs.existsSync(gifPath)) {
      files.push(path.basename(gifPath));
      gifDone = true;
    }
  }

  if (wantGif && !gifDone) {
    writeGifFromRenderer(spec, renderFn, gifPath, { maxFrames: maxGifFrames });
    files.push(path.basename(gifPath));
  }

  if (wantPng) {
    const seqDir = path.join(outDir, 'frames');
    writePngSequence(spec, renderFn, seqDir);
    files.push('frames/');
  }

  const pruned = cache ? cache.prune(cacheMaxMb * 1024 * 1024) : null;

  const report = {
    ok: true,
    lang: spec.lang,
    out: outDir,
    size: `${spec.width}x${spec.height}@${spec.fps}fps`,
    duration: +spec.totalDuration.toFixed(2),
    frames: spec.totalFrames,
    audioTracks: audioTracks.length,
    ...(cache ? { cache: { hits: cache.hits, misses: cache.misses, pruned: pruned.removed } } : {}),
    ffmpeg: ff ? ff.version : null,
    files: files.sort(),
    warnings,
    issueCount: lint.issues.length,
    issues: formatted.slice(0, 12),
  };
  fs.writeFileSync(path.join(outDir, `${spec.name}.report.json`), JSON.stringify(report, null, 2));
  files.push(`${spec.name}.report.json`);
  report.files = files.sort();

  if (hasFlag('--json')) console.log(JSON.stringify(report));
  else {
    console.log(`OK   ${outDir} [${spec.lang}]`);
    console.log(`     ${spec.width}x${spec.height}@${spec.fps}fps · ${spec.totalDuration.toFixed(1)}s · ${audioTracks.length} audio${cache ? ` · cache ${cache.hits}/${cache.hits + cache.misses}` : ''}`);
    console.log(`     files: ${report.files.join(', ')}`);
    for (const w of warnings) console.log(`WARN ${w}`);
    for (const l of formatted) console.log(`     ${l}`);
  }
  process.exit(0);
}

help();
process.exit(2);
