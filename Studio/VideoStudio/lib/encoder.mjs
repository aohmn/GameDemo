// lib/encoder.mjs — Hybrid encoder:
// - GIF & PNG sequence: 100% pure Node.js (works on mobile/Termux with zero binaries)
// - MP4 / WebM (+ multi-track audio via filter_complex, NO -shortest truncation!)
// - Single-pass optional GIF frame capture during MP4/WebM encoding
// - muxVoWithFfmpeg: fast -c:v copy voiceover mux with sidechain ducking + loudnorm=-14
import fs from 'node:fs';
import path from 'node:path';
import { spawnSync, spawn } from 'node:child_process';
import { encodeGif } from './gif.mjs';
import { encodePNG } from './png.mjs';
import { buildAudioFilterGraph } from './audio.mjs';

export function detectFfmpeg(customPath = null) {
  const bin = customPath || process.env.FFMPEG_PATH || 'ffmpeg';
  const r = spawnSync(bin, ['-version'], { encoding: 'utf8' });
  if (r.error || r.status !== 0) return null;
  const first = (r.stdout || '').split('\n')[0]?.trim() || 'ffmpeg';
  return { bin, version: first };
}

export function probeMediaDuration(filePath, customFfmpeg = null) {
  const ffprobeBin = customFfmpeg ? customFfmpeg.replace(/ffmpeg(\.exe)?$/i, 'ffprobe$1') : 'ffprobe';
  const r = spawnSync(ffprobeBin, ['-v', 'error', '-show_entries', 'format=duration', '-of', 'default=noprint_wrappers=1:nokey=1', filePath], { encoding: 'utf8' });
  if (!r.error && r.status === 0) {
    const d = parseFloat((r.stdout || '').trim());
    if (Number.isFinite(d) && d > 0) return d;
  }
  return null;
}

export function hasAudioStream(filePath, customFfmpeg = null) {
  const ffprobeBin = customFfmpeg ? customFfmpeg.replace(/ffmpeg(\.exe)?$/i, 'ffprobe$1') : 'ffprobe';
  const r = spawnSync(ffprobeBin, ['-v', 'error', '-select_streams', 'a:0', '-show_entries', 'stream=codec_type', '-of', 'csv=p=0', filePath], { encoding: 'utf8' });
  return !r.error && r.status === 0 && /audio/i.test(r.stdout || '');
}

export function writeGifFromRenderer(spec, renderFn, outPath, opts = {}) {
  const maxFrames = Number(opts.maxFrames ?? 240);
  const step = Math.max(1, Math.ceil(spec.totalFrames / maxFrames));
  const frames = [];
  const delays = [];
  const frameMs = 1000 / spec.fps;
  for (let f = 0; f < spec.totalFrames; f += step) {
    frames.push(renderFn(f));
    delays.push(frameMs * step);
  }
  const buf = encodeGif(frames, spec.width, spec.height, delays, spec.loop !== false);
  fs.writeFileSync(outPath, buf);
  return { outPath, frames: frames.length, bytes: buf.length, step };
}

export function writeGifFromCaptured(spec, frames, step, outPath) {
  const frameMs = 1000 / spec.fps;
  const delays = frames.map(() => frameMs * step);
  const buf = encodeGif(frames, spec.width, spec.height, delays, spec.loop !== false);
  fs.writeFileSync(outPath, buf);
  return { outPath, frames: frames.length, bytes: buf.length, step };
}

export function writePngSequence(spec, renderFn, outDir) {
  fs.mkdirSync(outDir, { recursive: true });
  for (let f = 0; f < spec.totalFrames; f++) {
    const px = renderFn(f);
    fs.writeFileSync(path.join(outDir, `frame_${String(f + 1).padStart(5, '0')}.png`), encodePNG(px, spec.width, spec.height, 3));
  }
  return { outDir, frames: spec.totalFrames };
}

/**
 * Streams raw RGBA frames straight into ffmpeg stdin (low memory, no temp PNG flood).
 * Supports N audio tracks (BGM + SFX + at + loop + trim + fades) with apad/atrim — NEVER truncates video with -shortest.
 * Optionally captures sampled GIF frames in the same single render pass (`opts.captureGif`).
 */
export async function encodeWithFfmpeg(spec, renderFn, outPath, opts = {}) {
  const ff = detectFfmpeg(opts.ffmpegPath);
  if (!ff) {
    throw new Error('Không tìm thấy ffmpeg. Trên Termux/Android: `pkg install ffmpeg`; trên PC cài ffmpeg hoặc dùng --format gif.');
  }
  const format = path.extname(outPath).toLowerCase() === '.webm' ? 'webm' : 'mp4';
  const args = [
    '-y',
    '-hide_banner',
    '-loglevel', 'error',
    '-f', 'rawvideo',
    '-pix_fmt', 'rgba',
    '-s', `${spec.width}x${spec.height}`,
    '-r', String(spec.fps),
    '-i', '-',
  ];

  // Probe durations for non-looping audio tracks that need fadeOut without explicit duration
  const tracks = Array.isArray(opts.audioTracks) ? opts.audioTracks.map(t => {
    if (!t.loop && t.fadeOut > 0 && t.duration == null && !t.probedDuration) {
      return { ...t, probedDuration: probeMediaDuration(t.src, ff.bin) };
    }
    return t;
  }) : [];

  const audioGraph = buildAudioFilterGraph(tracks, spec.totalDuration, 1, {
    loudnorm: opts.loudnorm !== false,
    targetLufs: opts.targetLufs ?? -14,
  });

  if (audioGraph) {
    args.push(...audioGraph.inputArgs);
    args.push('-filter_complex', audioGraph.filterComplex);
    args.push('-map', '0:v:0', '-map', audioGraph.outputLabel);
  } else {
    args.push('-map', '0:v:0');
  }

  // Ensure even dimensions for yuv420p
  const padEven = (spec.width % 2 !== 0 || spec.height % 2 !== 0);
  if (padEven) args.push('-vf', 'pad=ceil(iw/2)*2:ceil(ih/2)*2');

  if (format === 'webm') {
    args.push('-c:v', 'libvpx-vp9', '-crf', String(opts.crf ?? 32), '-b:v', '0', '-pix_fmt', 'yuv420p');
    if (audioGraph) args.push('-c:a', 'libopus', '-b:a', '96k');
  } else {
    args.push('-c:v', 'libx264', '-preset', opts.preset || 'veryfast', '-crf', String(opts.crf ?? 22), '-pix_fmt', 'yuv420p', '-movflags', '+faststart');
    if (audioGraph) args.push('-c:a', 'aac', '-b:a', '128k');
  }
  // Explicitly lock exact duration instead of -shortest so short audio never cuts off video
  args.push('-t', spec.totalDuration.toFixed(3));
  args.push(outPath);

  const gifOutPath = opts.captureGif?.outPath || null;
  const gifMaxFrames = Number(opts.captureGif?.maxFrames ?? 180);
  const gifStep = Math.max(1, Math.ceil(spec.totalFrames / gifMaxFrames));
  const capturedGifFrames = gifOutPath ? [] : null;

  await new Promise((resolve, reject) => {
    const proc = spawn(ff.bin, args, { stdio: ['pipe', 'ignore', 'pipe'] });
    let stderr = '';
    proc.stderr.on('data', d => { stderr += d.toString(); });
    proc.on('error', reject);
    proc.on('close', code => {
      if (code === 0) resolve();
      else reject(new Error(`ffmpeg lỗi (${code}): ${stderr.trim()}`));
    });

    let f = 0;
    const writeNext = () => {
      let ok = true;
      while (f < spec.totalFrames && ok) {
        const idx = f++;
        const frameBuf = renderFn(idx);
        if (capturedGifFrames && idx % gifStep === 0) {
          capturedGifFrames.push(new Uint8Array(frameBuf));
        }
        ok = proc.stdin.write(Buffer.from(frameBuf.buffer, frameBuf.byteOffset, frameBuf.byteLength));
      }
      if (f < spec.totalFrames) proc.stdin.once('drain', writeNext);
      else proc.stdin.end();
    };
    writeNext();
  });

  let gifInfo = null;
  if (capturedGifFrames && capturedGifFrames.length) {
    gifInfo = writeGifFromCaptured(spec, capturedGifFrames, gifStep, gifOutPath);
  }

  const stat = fs.statSync(outPath);
  return { outPath, format, frames: spec.totalFrames, bytes: stat.size, audioTracks: tracks.length, ffmpeg: ff.version, ...(gifInfo ? { gif: gifInfo } : {}) };
}

/**
 * Muxes a voiceover track onto an already-rendered MP4 using -c:v copy (no video re-encode!),
 * with optional sidechain ducking against BGM (or existing video audio) + loudnorm=-14 LUFS.
 */
export async function muxVoWithFfmpeg(opts = {}) {
  const { videoPath, voPath, outPath } = opts;
  const ff = detectFfmpeg(opts.ffmpegPath);
  if (!ff) throw new Error('Không tìm thấy ffmpeg để ghép VO.');
  if (!fs.existsSync(videoPath)) throw new Error(`Không thấy video: ${videoPath}`);
  if (!fs.existsSync(voPath)) throw new Error(`Không thấy file VO: ${voPath}`);

  const lufs = Number(opts.lufs ?? -14);
  const voGain = Number(opts.voGain ?? 1.0);
  const bgmGain = Number(opts.bgmGain ?? 0.55);
  const voDelayMs = Math.max(0, Math.round(Number(opts.voAt ?? 0) * 1000));
  const videoDur = probeMediaDuration(videoPath, ff.bin);
  const bgmPath = opts.bgmPath && fs.existsSync(opts.bgmPath) ? opts.bgmPath : null;
  const useExistingAudio = !bgmPath && opts.keepBaseAudio !== false && hasAudioStream(videoPath, ff.bin);
  const hasBed = !!bgmPath || useExistingAudio;

  const args = ['-y', '-hide_banner', '-loglevel', 'error', '-i', videoPath];
  if (bgmPath) {
    if (opts.loopBgm !== false) args.push('-stream_loop', '-1');
    args.push('-i', bgmPath);
  }
  const voIdx = bgmPath ? 2 : 1;
  args.push('-i', voPath);

  const voChain = [
    'aformat=sample_rates=48000:channel_layouts=stereo',
    ...(Math.abs(voGain - 1) > 0.005 ? [`volume=${voGain.toFixed(3)}`] : []),
    ...(voDelayMs > 0 ? [`adelay=${voDelayMs}|${voDelayMs}`] : []),
    ...(videoDur ? [`apad=whole_dur=${videoDur.toFixed(3)}`, `atrim=0:${videoDur.toFixed(3)}`] : []),
  ].join(',');

  let filterComplex = '';
  if (hasBed) {
    const bedInput = bgmPath ? '[1:a]' : '[0:a]';
    const durClamp = videoDur ? `apad=whole_dur=${videoDur.toFixed(3)},atrim=0:${videoDur.toFixed(3)}` : 'anull';
    filterComplex = [
      `[${voIdx}:a]${voChain},asplit=2[vo_sc][vo_mix]`,
      `${bedInput}aformat=sample_rates=48000:channel_layouts=stereo,volume=${bgmGain.toFixed(3)},${durClamp}[bed_raw]`,
      `[bed_raw][vo_sc]sidechaincompress=threshold=0.03:ratio=6:attack=25:release=250[bed_duck]`,
      `[bed_duck][vo_mix]amix=inputs=2:duration=longest:dropout_transition=0:normalize=0,${durClamp},loudnorm=I=${lufs}:TP=-1.5:LRA=11[aout]`,
    ].join(';');
  } else {
    filterComplex = `[${voIdx}:a]${voChain},loudnorm=I=${lufs}:TP=-1.5:LRA=11[aout]`;
  }

  args.push(
    '-filter_complex', filterComplex,
    '-map', '0:v:0',
    '-map', '[aout]',
    '-c:v', 'copy',
    '-c:a', 'aac',
    '-b:a', '128k',
    '-movflags', '+faststart',
  );
  if (videoDur) args.push('-t', videoDur.toFixed(3));
  args.push(outPath);

  await new Promise((resolve, reject) => {
    const proc = spawn(ff.bin, args, { stdio: ['ignore', 'ignore', 'pipe'] });
    let stderr = '';
    proc.stderr.on('data', d => { stderr += d.toString(); });
    proc.on('error', reject);
    proc.on('close', code => {
      if (code === 0) resolve();
      else reject(new Error(`ffmpeg mux-vo lỗi (${code}): ${stderr.trim()}`));
    });
  });

  const stat = fs.statSync(outPath);
  return { outPath, bytes: stat.size, videoDuration: videoDur, ducked: hasBed, lufs, ffmpeg: ff.version };
}
