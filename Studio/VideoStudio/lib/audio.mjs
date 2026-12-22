// lib/audio.mjs — Multi-track audio collector, ffmpeg filter_complex builder (no -shortest!),
// and VO script / TikTok VO pack generator (vo_script.json with cues, vo_script.md, add_vo.py).
import fs from 'node:fs';
import path from 'node:path';
import { resolveLocalizedText } from './schema.mjs';

/**
 * Collects all global spec.audio[] tracks and all shot.sfx[] events with absolute timeline offsets.
 */
export function collectAudioTracks(spec, assets) {
  const tracks = [];

  for (const entry of spec.audio || []) {
    if (!entry?.asset) continue;
    const resolved = assets.get(entry.asset);
    if (!resolved || resolved.kind !== 'audio' || !fs.existsSync(resolved.src)) continue;
    tracks.push({
      role: entry.role || (entry.loop ? 'bgm' : 'bgm'),
      id: entry.asset,
      src: resolved.src,
      at: Math.max(0, Number(entry.at ?? 0)),
      gain: Number(entry.gain ?? resolved.gain ?? 0.6),
      loop: entry.loop === true,
      trim: entry.trim !== undefined ? Number(entry.trim) : null,
      duration: entry.duration !== undefined ? Number(entry.duration) : null,
      probedDuration: null,
      fadeIn: Math.max(0, Number(entry.fadeIn ?? 0)),
      fadeOut: Math.max(0, Number(entry.fadeOut ?? 0)),
    });
  }

  for (const sh of spec.shots || []) {
    for (const sfx of sh.sfx || []) {
      if (!sfx?.asset) continue;
      const resolved = assets.get(sfx.asset);
      if (!resolved || resolved.kind !== 'audio' || !fs.existsSync(resolved.src)) continue;
      tracks.push({
        role: 'sfx',
        id: `${sh.id}:${sfx.asset}`,
        shotId: sh.id,
        src: resolved.src,
        at: Math.max(0, sh.startSec + Number(sfx.at ?? 0)),
        gain: Number(sfx.gain ?? resolved.gain ?? 0.85),
        loop: false,
        trim: sfx.trim !== undefined ? Number(sfx.trim) : null,
        duration: sfx.duration !== undefined ? Number(sfx.duration) : null,
        probedDuration: null,
        fadeIn: Math.max(0, Number(sfx.fadeIn ?? 0)),
        fadeOut: Math.max(0, Number(sfx.fadeOut ?? 0)),
      });
    }
  }

  return tracks;
}

/**
 * Builds ffmpeg input args + filter_complex graph for N tracks (BGM + SFX + VO).
 * Guarantees exact video duration via apad=whole_dur + atrim — NEVER uses -shortest.
 */
export function buildAudioFilterGraph(tracks, totalDuration, firstInputIndex = 1, opts = {}) {
  if (!tracks.length) return null;
  const dur = Math.max(0.1, Number(totalDuration));
  const inputArgs = [];
  const chains = [];
  const mixLabels = [];

  tracks.forEach((tr, i) => {
    const idx = firstInputIndex + i;
    if (tr.loop) inputArgs.push('-stream_loop', '-1');
    inputArgs.push('-i', tr.src);

    const filters = [];
    // Normalize sample rate & channel layout so amix stays clean across mixed WAV/MP3/OGG
    filters.push('aformat=sample_rates=48000:channel_layouts=stereo');

    if (tr.trim !== null && Number.isFinite(tr.trim) && tr.trim >= 0) {
      if (tr.duration !== null && Number.isFinite(tr.duration) && tr.duration > 0) {
        filters.push(`atrim=start=${tr.trim.toFixed(3)}:duration=${tr.duration.toFixed(3)}`);
      } else {
        filters.push(`atrim=start=${tr.trim.toFixed(3)}`);
      }
      filters.push('asetpts=PTS-STARTPTS');
    } else if (tr.duration !== null && Number.isFinite(tr.duration) && tr.duration > 0) {
      filters.push(`atrim=0:${tr.duration.toFixed(3)}`, 'asetpts=PTS-STARTPTS');
    } else if (tr.loop) {
      const avail = Math.max(0.1, dur - tr.at);
      filters.push(`atrim=0:${avail.toFixed(3)}`, 'asetpts=PTS-STARTPTS');
    }

    if (tr.fadeIn > 0) {
      filters.push(`afade=t=in:st=0:d=${tr.fadeIn.toFixed(3)}`);
    }
    if (tr.fadeOut > 0) {
      // Fix: resolve fade-out endpoint for non-looping audio using probedDuration when duration isn't explicitly set
      const rawEnd = tr.loop
        ? Math.max(0.1, dur - tr.at)
        : (tr.duration ?? (tr.probedDuration ? Math.max(0.1, tr.probedDuration - (tr.trim || 0)) : null));
      const endDur = rawEnd !== null ? Math.min(rawEnd, Math.max(0.1, dur - tr.at)) : null;
      if (endDur && endDur > tr.fadeOut) {
        filters.push(`afade=t=out:st=${(endDur - tr.fadeOut).toFixed(3)}:d=${tr.fadeOut.toFixed(3)}`);
      } else if (endDur && endDur > 0.05) {
        const clamped = Math.min(tr.fadeOut, endDur * 0.8);
        filters.push(`afade=t=out:st=${(endDur - clamped).toFixed(3)}:d=${clamped.toFixed(3)}`);
      }
    }

    if (Math.abs(tr.gain - 1) > 0.005) {
      filters.push(`volume=${Math.max(0, tr.gain).toFixed(3)}`);
    }

    const delayMs = Math.max(0, Math.round(tr.at * 1000));
    if (delayMs > 0) {
      filters.push(`adelay=${delayMs}|${delayMs}`);
    }

    const lbl = `a${i}`;
    chains.push(`[${idx}:a]${filters.join(',')}[${lbl}]`);
    mixLabels.push(`[${lbl}]`);
  });

  const outSteps = [];
  if (mixLabels.length === 1) {
    chains.push(`${mixLabels[0]}apad=whole_dur=${dur.toFixed(3)},atrim=0:${dur.toFixed(3)}[amix_raw]`);
  } else {
    // normalize=0 preserves configured gains instead of silently dividing by N
    chains.push(`${mixLabels.join('')}amix=inputs=${mixLabels.length}:duration=longest:dropout_transition=0:normalize=0,apad=whole_dur=${dur.toFixed(3)},atrim=0:${dur.toFixed(3)}[amix_raw]`);
  }

  if (opts.loudnorm !== false && opts.targetLufs !== null && opts.targetLufs !== undefined) {
    const lufs = Number(opts.targetLufs ?? -14);
    outSteps.push(`loudnorm=I=${lufs}:TP=-1.5:LRA=11`);
  }
  const finalChain = outSteps.length ? `[amix_raw]${outSteps.join(',')}[aout]` : `[amix_raw]anull[aout]`;
  chains.push(finalChain);

  return {
    inputArgs,
    filterComplex: chains.join(';'),
    outputLabel: '[aout]',
  };
}

/**
 * Generates vo_script.json (with both `segments` and TikTok-standard `cues`) and vo_script.md.
 * Defaults to English ("en"); supports "en", "vi", and "both".
 */
export function buildVoScriptData(spec, opts = {}) {
  const lang = spec.lang || 'en';
  const defaultVoice = opts.voice || (lang === 'vi' ? 'vi-VN-NamMinhNeural' : 'en-US-AndrewNeural');
  const defaultRate = opts.rate || '+8%';
  const targetLufs = Number(opts.targetLufs ?? -14);
  const videoFile = opts.videoFile || `${spec.name}.mp4`;
  const outputFile = opts.outputFile || `${spec.name}_vo.mp4`;

  const segments = [];
  for (const sh of spec.shots || []) {
    if (sh.vo) {
      const voObj = typeof sh.vo === 'string' ? { text: sh.vo } : sh.vo;
      const start = +(sh.startSec + Number(voObj.at ?? 0.1)).toFixed(2);
      const maxDur = +(Math.max(0.2, sh.duration - Number(voObj.at ?? 0.1))).toFixed(2);
      const enTxt = resolveLocalizedText(voObj, 'en').primary;
      const viTxt = resolveLocalizedText(voObj, 'vi').primary;
      const curTxt = resolveLocalizedText(voObj, lang).primary;
      segments.push({
        id: `${sh.id}_vo`,
        shotId: sh.id,
        startSec: start,
        endSec: +(sh.endSec).toFixed(2),
        maxDuration: maxDur,
        text: curTxt,
        text_en: enTxt,
        text_vi: viTxt,
        voice: voObj.voice || defaultVoice,
      });
      continue;
    }
    for (let ci = 0; ci < (sh.captions || []).length; ci++) {
      const cap = sh.captions[ci];
      const enTxt = resolveLocalizedText(cap, 'en').primary.trim();
      const viTxt = resolveLocalizedText(cap, 'vi').primary.trim();
      const curTxt = resolveLocalizedText(cap, lang).primary.trim();
      if (!curTxt && !enTxt && !viTxt) continue;
      const at = Number(cap.at ?? 0);
      const dur = Number(cap.duration ?? cap.dur ?? Math.max(0.2, sh.duration - at));
      segments.push({
        id: `${sh.id}_c${ci + 1}`,
        shotId: sh.id,
        startSec: +(sh.startSec + at).toFixed(2),
        endSec: +(sh.startSec + at + dur).toFixed(2),
        maxDuration: +dur.toFixed(2),
        text: curTxt,
        text_en: enTxt,
        text_vi: viTxt,
        voice: defaultVoice,
      });
    }
  }

  const cues = segments.map(s => ({
    id: s.id,
    start: s.startSec,
    max_end: s.endSec,
    text: s.text,
    text_en: s.text_en,
    text_vi: s.text_vi,
  }));

  const muxCmd = `node VideoStudio/video-ai.mjs mux-vo ${videoFile} voiceover.wav --out ${outputFile} --lufs ${targetLufs}`;
  return {
    name: spec.name,
    title: spec.title,
    lang,
    voice: defaultVoice,
    rate: defaultRate,
    target_lufs: targetLufs,
    targetLufs,
    video_file: videoFile,
    output_file: outputFile,
    size: `${spec.width}x${spec.height}@${spec.fps}fps`,
    totalDuration: +spec.totalDuration.toFixed(2),
    segmentCount: segments.length,
    muxCommand: muxCmd,
    cues,
    segments,
  };
}

export function buildAddVoPythonScript() {
  return `#!/usr/bin/env python3
"""
add_vo.py — Generate voiceover cues with edge-tts, mix onto video with ducking,
and mux without re-encoding video (-c:v copy, -14 LUFS).

Usage:
    pip install edge-tts
    python3 add_vo.py [vo_script.json]
"""
import asyncio
import json
import subprocess
import sys
import tempfile
from pathlib import Path


def probe_duration(path: Path) -> float:
    out = subprocess.check_output(
        [
            "ffprobe", "-v", "error", "-show_entries", "format=duration",
            "-of", "default=noprint_wrappers=1:nokey=1", str(path),
        ],
        text=True,
    ).strip()
    return float(out)


def has_audio(path: Path) -> bool:
    r = subprocess.run(
        [
            "ffprobe", "-v", "error", "-select_streams", "a:0",
            "-show_entries", "stream=codec_type", "-of", "csv=p=0", str(path),
        ],
        capture_output=True,
        text=True,
    )
    return r.returncode == 0 and "audio" in (r.stdout or "").lower()


async def synth_cues(cues, voice, rate, tmp_dir: Path):
    import edge_tts  # type: ignore

    files = []
    for i, cue in enumerate(cues):
        text = (cue.get("text") or "").strip()
        if not text:
            continue
        out_mp3 = tmp_dir / f"cue_{i:03d}.mp3"
        comm = edge_tts.Communicate(text=text, voice=cue.get("voice") or voice, rate=rate)
        await comm.save(str(out_mp3))
        files.append((float(cue["start"]), float(cue.get("max_end", 0)), out_mp3))
    return files


def main():
    script_path = Path(sys.argv[1] if len(sys.argv) > 1 else "vo_script.json")
    cfg = json.loads(script_path.read_text(encoding="utf-8"))
    base_dir = script_path.parent
    video_path = base_dir / cfg["video_file"]
    output_path = base_dir / cfg["output_file"]
    voice = cfg.get("voice", "en-US-AndrewNeural")
    rate = cfg.get("rate", "+8%")
    target_lufs = cfg.get("target_lufs", -14)
    cues = cfg.get("cues", [])

    if not video_path.exists():
        raise FileNotFoundError(f"Video not found: {video_path}")
    if not cues:
        raise ValueError("No cues found in vo_script.json")

    video_dur = probe_duration(video_path)
    with tempfile.TemporaryDirectory(prefix="vo_pack_") as td:
        tmp_dir = Path(td)
        cue_files = asyncio.run(synth_cues(cues, voice, rate, tmp_dir))
        if not cue_files:
            raise ValueError("No non-empty VO cues to synthesize")

        cmd = ["ffmpeg", "-y", "-hide_banner", "-loglevel", "error", "-i", str(video_path)]
        chains = []
        labels = []
        for idx, (start_s, max_end_s, mp3_path) in enumerate(cue_files, start=1):
            cmd.extend(["-i", str(mp3_path)])
            delay_ms = max(0, int(round(start_s * 1000)))
            f = ["aformat=sample_rates=48000:channel_layouts=stereo"]
            if max_end_s > start_s:
                slot = max_end_s - start_s
                actual = probe_duration(mp3_path)
                if actual > slot + 0.05:
                    tempo = min(1.35, actual / slot)
                    f.append(f"atempo={tempo:.3f}")
            if delay_ms > 0:
                f.append(f"adelay={delay_ms}|{delay_ms}")
            lbl = f"c{idx}"
            chains.append(f"[{idx}:a]{','.join(f)}[{lbl}]")
            labels.append(f"[{lbl}]")

        dur_clamp = f"apad=whole_dur={video_dur:.3f},atrim=0:{video_dur:.3f}"
        if len(labels) == 1:
            chains.append(f"{labels[0]}{dur_clamp}[vo_all]")
        else:
            chains.append(
                f"{''.join(labels)}amix=inputs={len(labels)}:duration=longest:dropout_transition=0:normalize=0,{dur_clamp}[vo_all]"
            )

        if has_audio(video_path):
            chains.append("[vo_all]asplit=2[vo_sc][vo_mix]")
            chains.append(f"[0:a]aformat=sample_rates=48000:channel_layouts=stereo,volume=0.55,{dur_clamp}[bed]")
            chains.append("[bed][vo_sc]sidechaincompress=threshold=0.03:ratio=6:attack=25:release=250[bed_duck]")
            chains.append(
                f"[bed_duck][vo_mix]amix=inputs=2:duration=longest:dropout_transition=0:normalize=0,{dur_clamp},loudnorm=I={target_lufs}:TP=-1.5:LRA=11[aout]"
            )
        else:
            chains.append(f"[vo_all]loudnorm=I={target_lufs}:TP=-1.5:LRA=11[aout]")

        cmd.extend([
            "-filter_complex", ";".join(chains),
            "-map", "0:v:0",
            "-map", "[aout]",
            "-c:v", "copy",
            "-c:a", "aac",
            "-b:a", "128k",
            "-movflags", "+faststart",
            "-t", f"{video_dur:.3f}",
            str(output_path),
        ])
        subprocess.check_call(cmd)
        print(f"OK   {output_path} ({video_dur:.2f}s, {len(cue_files)} cues, {target_lufs} LUFS)")


if __name__ == "__main__":
    main()
`;
}

export function writeVoScriptFiles(spec, outDir, opts = {}) {
  const data = buildVoScriptData(spec, opts);
  fs.mkdirSync(outDir, { recursive: true });
  const jsonName = opts.packLayout ? 'vo_script.json' : `${spec.name}_vo_script.json`;
  const mdName = opts.packLayout ? 'vo_script.md' : `${spec.name}_vo_script.md`;
  const jsonPath = path.join(outDir, jsonName);
  const mdPath = path.join(outDir, mdName);

  fs.writeFileSync(jsonPath, JSON.stringify(data, null, 2));

  const lines = [
    `# Voiceover Script (VO) — ${data.title}`,
    '',
    `- Format: \`${data.size}\` · Duration: **${data.totalDuration}s** · Lang: **${data.lang}**`,
    `- Default voice: \`${data.voice}\` · Rate: \`${data.rate}\` · Target loudness: **${data.targetLufs} LUFS**`,
    opts.includeAddVoPy ? `- Auto TTS + mux (no video re-encode): \`python3 add_vo.py\`` : `- Mux command (no video re-encode):`,
    ...(opts.includeAddVoPy ? [] : ['```sh', data.muxCommand, '```']),
    '',
    '| Time (s) | Shot | Max (s) | Line (active) |',
    '|---|---:|---:|---|',
    ...data.segments.map(s => `| ${s.startSec.toFixed(2)}–${s.endSec.toFixed(2)} | \`${s.shotId}\` | ${s.maxDuration.toFixed(2)} | ${s.text.replace(/\|/g, '\\|')} |`),
    '',
  ];
  fs.writeFileSync(mdPath, lines.join('\n'));
  return { jsonPath, mdPath, data };
}

export function writeVoPackFiles(spec, outDir, opts = {}) {
  const res = writeVoScriptFiles(spec, outDir, { ...opts, includeAddVoPy: true });
  const pyPath = path.join(outDir, 'add_vo.py');
  fs.writeFileSync(pyPath, buildAddVoPythonScript(), { mode: 0o755 });
  return { ...res, pyPath };
}
