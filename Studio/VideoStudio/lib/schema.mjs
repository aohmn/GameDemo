// lib/schema.mjs — Spec loader, preset resolution, EN-default localized text, color & WCAG contrast.
import fs from 'node:fs';
import path from 'node:path';

export function readJson(filePath) {
  return JSON.parse(fs.readFileSync(filePath, 'utf8').replace(/^\uFEFF/, ''));
}

export function hexToRgb(hex, fallback = [0, 0, 0]) {
  if (Array.isArray(hex) && hex.length >= 3) {
    return [hex[0] | 0, hex[1] | 0, hex[2] | 0, hex.length >= 4 ? hex[3] | 0 : 255];
  }
  if (typeof hex !== 'string') return [...fallback, 255];
  let s = hex.trim().replace(/^#/, '');
  if (s.length === 3) s = s.split('').map(c => c + c).join('') + 'ff';
  else if (s.length === 4) s = s.split('').map(c => c + c).join('');
  else if (s.length === 6) s += 'ff';
  if (!/^[0-9a-fA-F]{8}$/.test(s)) return [...fallback, 255];
  const n = parseInt(s, 16);
  return [(n >>> 24) & 255, (n >>> 16) & 255, (n >>> 8) & 255, n & 255];
}

export function relLuminance(rgb) {
  const ch = v => {
    const c = v / 255;
    return c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
  };
  return 0.2126 * ch(rgb[0]) + 0.7152 * ch(rgb[1]) + 0.0722 * ch(rgb[2]);
}

export function contrastRatio(c1, c2) {
  const l1 = relLuminance(c1), l2 = relLuminance(c2);
  return (Math.max(l1, l2) + 0.05) / (Math.min(l1, l2) + 0.05);
}

/**
 * Resolves localized subtitle / VO / text fields with English ("en") as default.
 * Supports:
 * - plain string
 * - { en: "...", vi: "..." }
 * - object with text_en / text_vi / text
 * Returns { primary, secondary } where secondary is set only for lang === "both".
 */
export function resolveLocalizedText(item, lang = 'en') {
  const mode = (lang || 'en').toLowerCase();
  let en = '', vi = '', fallback = '';

  if (typeof item === 'string') {
    fallback = item;
  } else if (item && typeof item === 'object') {
    if (item.text && typeof item.text === 'object') {
      en = String(item.text.en ?? '');
      vi = String(item.text.vi ?? '');
    } else if (typeof item.text === 'string') {
      fallback = item.text;
    }
    if (item.en !== undefined) en = String(item.en);
    if (item.vi !== undefined) vi = String(item.vi);
    if (item.text_en !== undefined) en = String(item.text_en);
    if (item.text_vi !== undefined) vi = String(item.text_vi);
  }

  const pickEn = en || fallback || vi;
  const pickVi = vi || fallback || en;
  if (mode === 'vi') return { primary: pickVi, secondary: '' };
  if (mode === 'both') {
    return {
      primary: pickEn,
      secondary: pickVi && pickVi !== pickEn ? pickVi : '',
    };
  }
  return { primary: pickEn, secondary: '' };
}

export function listPresets(toolRoot) {
  const out = { formats: [], styles: [], templates: [] };
  for (const key of Object.keys(out)) {
    const dir = path.join(toolRoot, 'presets', key);
    if (!fs.existsSync(dir)) continue;
    out[key] = fs.readdirSync(dir)
      .filter(f => f.endsWith('.json'))
      .map(f => f.replace(/(?:\.video)?\.json$/i, ''))
      .sort();
  }
  return out;
}

export function loadPreset(toolRoot, kind, name) {
  if (!name) return null;
  const candidates = [
    path.join(toolRoot, 'presets', kind, `${name}.json`),
    path.join(toolRoot, 'presets', kind, `${name}.video.json`),
    path.join(toolRoot, 'presets', kind, name),
  ];
  for (const p of candidates) {
    if (fs.existsSync(p) && fs.statSync(p).isFile()) return readJson(p);
  }
  return null;
}

export function normalizeSpec(rawSpec, specPath, toolRoot, overrides = {}) {
  const baseDir = path.dirname(path.resolve(specPath));
  const fmtName = overrides.format || rawSpec.format || rawSpec.preset || '16_9_360p_fast';
  const fmtPreset = loadPreset(toolRoot, 'formats', fmtName) || {};
  const stylePreset = loadPreset(toolRoot, 'styles', rawSpec.style || 'dark_cli_terminal') || {};

  const useFmtDims = !!overrides.format;
  const width = Math.max(64, Math.round(Number((useFmtDims ? fmtPreset.width : (rawSpec.width ?? rawSpec.canvas?.width)) ?? fmtPreset.width ?? 640)));
  const height = Math.max(64, Math.round(Number((useFmtDims ? fmtPreset.height : (rawSpec.height ?? rawSpec.canvas?.height)) ?? fmtPreset.height ?? 360)));
  const fps = Math.max(1, Math.min(60, Math.round(Number((useFmtDims ? fmtPreset.fps : (rawSpec.fps ?? rawSpec.canvas?.fps)) ?? fmtPreset.fps ?? 15))));
  const langRaw = String(overrides.lang || rawSpec.lang || 'en').toLowerCase();
  const lang = ['en', 'vi', 'both'].includes(langRaw) ? langRaw : 'en';

  const safeArea = (overrides.format && fmtPreset.safeArea) ? fmtPreset.safeArea : (rawSpec.safeArea || fmtPreset.safeArea || {
    left: Math.round(width * 0.05),
    right: Math.round(width * 0.05),
    top: Math.round(height * 0.06),
    bottom: Math.round(height * 0.08),
  });

  const theme = {
    bg: '#10141d',
    panelBg: '#161b26',
    panelBorder: '#2a3347',
    terminalBg: '#0c0f16',
    terminalBar: '#1b2232',
    text: '#eef2f7',
    muted: '#94a3b8',
    accent: '#4fd1c5',
    accent2: '#f6ad55',
    danger: '#fc8181',
    ok: '#68d391',
    ...stylePreset,
    ...(rawSpec.theme || {}),
  };

  const target = overrides.target ? String(overrides.target).toLowerCase() : null;
  const allShots = Array.isArray(rawSpec.shots) ? rawSpec.shots : [];
  const shots = target
    ? allShots.filter(sh => !Array.isArray(sh.only) || sh.only.map(x => String(x).toLowerCase()).includes(target))
    : allShots;
  let cursor = 0;
  const normalizedShots = shots.map((sh, i) => {
    const duration = Math.max(0.1, Number(sh.duration ?? 2));
    const startSec = cursor;
    const startFrame = Math.round(startSec * fps);
    const frameCount = Math.max(1, Math.round(duration * fps));
    cursor += duration;
    return {
      ...sh,
      id: sh.id || `s${String(i + 1).padStart(2, '0')}`,
      index: i,
      duration,
      startSec,
      endSec: cursor,
      startFrame,
      frameCount,
      endFrame: startFrame + frameCount,
      bg: sh.bg || theme.bg,
      layers: Array.isArray(sh.layers) ? sh.layers : [],
      captions: Array.isArray(sh.captions) ? sh.captions : [],
      sfx: Array.isArray(sh.sfx) ? sh.sfx : [],
      transitionOut: sh.transitionOut || null,
      camera: sh.camera || null,
    };
  });

  const totalFrames = normalizedShots.reduce((acc, s) => acc + s.frameCount, 0);
  const totalDuration = cursor;

  return {
    name: String(rawSpec.name || path.basename(specPath).replace(/(?:\.video)?\.json$/i, '') || 'video')
      .toLowerCase()
      .replace(/[^a-z0-9_-]+/g, '_')
      .replace(/^_+|_+$/g, '') || 'video',
    title: rawSpec.title || rawSpec.name || 'Video',
    lang,
    baseDir,
    specPath: path.resolve(specPath),
    width,
    height,
    fps,
    safeArea,
    theme,
    assets: rawSpec.assets || {},
    audio: Array.isArray(rawSpec.audio) ? rawSpec.audio : [],
    shots: normalizedShots,
    totalDuration,
    totalFrames,
    loop: rawSpec.loop !== false,
    overlays: Array.isArray(rawSpec.overlays) ? rawSpec.overlays : [],
  };
}

export function resolveAssetPath(rawPath, baseDir, toolRoot) {
  if (!rawPath) return null;
  if (path.isAbsolute(rawPath)) return rawPath;
  const tries = [
    path.resolve(baseDir, rawPath),
    path.resolve(process.cwd(), rawPath),
    path.resolve(toolRoot, rawPath),
    path.resolve(toolRoot, '..', rawPath),
  ];
  for (const t of tries) if (fs.existsSync(t)) return t;
  return tries[0];
}
