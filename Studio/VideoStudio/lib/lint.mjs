// lib/lint.mjs — Video & timeline QA linter.
// Flags measurable technical issues with numeric fixes (supports gameplay layers + bilingual captions).
import { hexToRgb, contrastRatio, resolveLocalizedText } from './schema.mjs';
import { measureText } from './font.mjs';
import { evalTrack } from './easing.mjs';

export function lintSpec(spec, assets, assetErrors = []) {
  const issues = [];
  const add = (code, shot, msg, fix, severity = 'warn') => {
    issues.push({ code, shot: shot || '-', severity, msg, fix });
  };

  for (const e of assetErrors) {
    add('MISSING_ASSET', e.target, e.msg, 'check src path inside assets{} (relative to video.json)', 'error');
  }

  if (!spec.shots.length) {
    add('SHOT_EMPTY', '-', 'Video has no shots', 'add at least 1 shot inside shots[]', 'error');
    return { issues };
  }

  const { width: cw, height: ch, safeArea, theme, lang } = spec;

  for (const sh of spec.shots) {
    if (!sh.layers.length && !sh.captions.length) {
      add('SHOT_EMPTY', sh.id, `Shot ${sh.id} has no layers or captions`, `add a layer to ${sh.id}.layers[] or remove shot`, 'error');
      continue;
    }

    const hasAnim = sh.layers.some(l =>
      ['terminal', 'ascii_reveal', 'diff_split', 'progress', 'particles', 'damage_text', 'floating_text', 'parallax', 'tilemap', 'rig'].includes(l.type)
      || l.typewriter
      || Array.isArray(l.x) || Array.isArray(l.y) || Array.isArray(l.scale) || Array.isArray(l.opacity) || Array.isArray(l.flash)
      || ((l.type === 'sprite' || l.type === 'rig') && ((assets.get(l.asset)?.frames?.length || 0) > 1 || assets.get(l.asset)?.kind === 'rig'))
    ) || sh.captions.length > 0 || (sh.camera && (Array.isArray(sh.camera.zoom) || Array.isArray(sh.camera.x) || Array.isArray(sh.camera.y) || sh.camera.follow));
    if (sh.duration > 3.5 && !hasAnim && !sh.hold) {
      add('DEAD_SEGMENT', sh.id, `Shot runs ${sh.duration.toFixed(1)}s with no motion`,
        `reduce duration <=3.0s, add keyframes/particles/caption, or set "hold": true`);
    }

    if (sh.index > 0) {
      const prev = spec.shots[sh.index - 1];
      if (!prev.transitionOut) {
        const lumA = (hexToRgb(prev.bg)[0] * 299 + hexToRgb(prev.bg)[1] * 587 + hexToRgb(prev.bg)[2] * 114) / 1000;
        const lumB = (hexToRgb(sh.bg)[0] * 299 + hexToRgb(sh.bg)[1] * 587 + hexToRgb(sh.bg)[2] * 114) / 1000;
        if (Math.abs(lumB - lumA) > 155) {
          add('FLASH_CUT', `${prev.id}→${sh.id}`, `Background luminance jumps ${Math.round(Math.abs(lumB - lumA))}/255 with no transition`,
            `add "transitionOut": {"type":"crossfade","duration":0.25} on ${prev.id}`);
        }
      }
    }

    for (const l of sh.layers) {
      if (['sprite', 'rig', 'image', 'ascii_reveal', 'lint_overlay'].includes(l.type)) {
        if (!l.asset || !assets.has(l.asset)) {
          add('MISSING_ASSET', sh.id, `Layer ${l.type} references missing asset: "${l.asset}"`,
            `declare "${l.asset}" in assets{} or fix asset name`, 'error');
        }
      }
      if (l.type === 'tilemap' && l.tiles && typeof l.tiles === 'object') {
        for (const [chKey, assetId] of Object.entries(l.tiles)) {
          if (typeof assetId === 'string' && !assetId.startsWith('#') && !assets.has(assetId)) {
            add('MISSING_ASSET', sh.id, `tilemap tile "${chKey}" references missing asset "${assetId}"`,
              `declare "${assetId}" in assets{} or use a hex color`, 'error');
          }
        }
      }
      if (l.type === 'diff_split') {
        const lId = l.leftAsset || l.asset, rId = l.rightAsset || l.asset;
        if (!assets.has(lId) || !assets.has(rId)) {
          add('MISSING_ASSET', sh.id, `diff_split missing left/right asset (${lId}, ${rId})`, 'declare both leftAsset and rightAsset in assets{}', 'error');
        }
      }
      if ((l.type === 'sprite' || l.type === 'rig') && typeof l.scale === 'number' && !Number.isInteger(l.scale)) {
        add('SPRITE_BLUR', sh.id, `${l.type} "${l.asset}" uses non-integer scale ${l.scale}`, `change scale to integer ${Math.max(1, Math.round(l.scale))} for crisp pixels`);
      }
      if ((l.type === 'sprite' || l.type === 'rig') && l.nearest === false) {
        add('SPRITE_BLUR', sh.id, `${l.type} "${l.asset}" disabled nearest-neighbor`, 'set "nearest": true to keep pixel edges sharp');
      }
      if (l.type === 'text') {
        const sc = Math.max(1, Math.round(evalTrack(l.scale, 0, 2)));
        const txt = resolveLocalizedText(l, lang).primary;
        const m = measureText(txt, sc, l.lineGap ?? 3);
        const x = evalTrack(l.x, 0, cw / 2);
        const y = evalTrack(l.y, 0, ch / 2);
        const leftEdge = l.align === 'center' ? x - m.w / 2 : l.align === 'right' ? x - m.w : x;
        const rightEdge = leftEdge + m.w;
        const maxW = l.maxWidth ?? (cw - safeArea.left - safeArea.right);
        if (!l.maxWidth && m.w > cw - 4) {
          add('TEXT_OVERFLOW', sh.id, `Text "${txt.slice(0, 24)}" width ${m.w}px > canvas ${cw}px`,
            `add "maxWidth": ${Math.round(cw - safeArea.left - safeArea.right)} or reduce scale from ${sc} to ${Math.max(1, sc - 1)}`);
        } else if (!l.maxWidth && (leftEdge < safeArea.left - 2 || rightEdge > cw - safeArea.right + 2 || y < safeArea.top - 2 || y + m.h > ch - safeArea.bottom + 2)) {
          add('SAFE_AREA_CLIP', sh.id, `Text "${txt.slice(0, 20)}" touches safe-area margin`,
            `keep text within x=[${safeArea.left}..${cw - safeArea.right}], y=[${safeArea.top}..${ch - safeArea.bottom}] (or set maxWidth: ${maxW})`);
        }
        const fg = hexToRgb(l.color || theme.text);
        const bg = hexToRgb(l.bg || sh.bg);
        const cr = contrastRatio(fg, bg);
        if (cr < 3.0) {
          add('LOW_CONTRAST', sh.id, `Text "${txt.slice(0, 20)}" contrast too low (${cr.toFixed(2)}:1)`,
            'pick a higher-contrast color or add "bg": "#0c0f16" with "bgOpacity": 0.85');
        }
      }
    }

    if (sh.camera?.follow) {
      const targetExists = sh.layers.some(l => l.id === sh.camera.follow);
      if (!targetExists) {
        add('MISSING_TARGET', sh.id, `camera.follow "${sh.camera.follow}" does not match any layer id`,
          `add "id": "${sh.camera.follow}" to the target sprite/rig layer`);
      }
    }

    for (const cap of sh.captions) {
      const at = Number(cap.at ?? 0);
      const dur = Number(cap.duration ?? cap.dur ?? 2);
      const { primary } = resolveLocalizedText(cap, lang);
      const len = [...primary].length;
      if (at < 0 || at + dur > sh.duration + 0.05) {
        add('SYNC_DRIFT', sh.id, `Caption exceeds shot duration (${(at + dur).toFixed(2)}s > ${sh.duration.toFixed(2)}s)`,
          `trim caption duration to ${Math.max(0.2, sh.duration - at).toFixed(2)}s or extend ${sh.id}.duration`);
      }
      if (dur > 0 && len / dur > 22) {
        const need = (len / 18).toFixed(1);
        add('TEXT_OVERFLOW', sh.id, `Caption reads too fast (${(len / dur).toFixed(1)} chars/sec)`,
          `shorten text or increase duration >=${need}s`);
      }
    }

    if (sh.vo) {
      const voObj = typeof sh.vo === 'string' ? { text: sh.vo } : sh.vo;
      const voAt = Number(voObj.at ?? 0.1);
      const maxDur = Math.max(0.2, sh.duration - voAt);
      const { primary: voText } = resolveLocalizedText(voObj, lang);
      const words = voText.trim().split(/\s+/).filter(Boolean).length;
      const maxWps = lang === 'vi' ? 3.8 : 3.2;
      if (words > 0 && words / maxDur > maxWps) {
        add('VO_OVERFLOW', sh.id, `VO line has ${words} words in ${maxDur.toFixed(2)}s (${(words / maxDur).toFixed(1)} w/s > ${maxWps})`,
          `shorten VO or extend ${sh.id}.duration >=${(words / maxWps + voAt).toFixed(2)}s`);
      }
    }

    for (const s of sh.sfx) {
      const at = Number(s.at ?? 0);
      if (s.asset && !assets.has(s.asset)) {
        add('MISSING_ASSET', sh.id, `SFX references missing asset: "${s.asset}"`, 'declare audio file in assets{}', 'error');
      }
      if (at < 0 || at > sh.duration) {
        add('AUDIO_OVERRUN', sh.id, `SFX "${s.asset}" triggers at ${at}s outside shot (${sh.duration}s)`,
          `set "at" within [0..${sh.duration}]`);
      }
    }
  }

  for (const a of spec.audio) {
    if (a.asset && !assets.has(a.asset)) {
      add('MISSING_ASSET', 'audio', `Audio track not found: "${a.asset}"`, 'declare it in assets{}', 'error');
    }
    if ((a.at ?? 0) >= spec.totalDuration) {
      add('AUDIO_OVERRUN', 'audio', `Audio track "${a.asset}" starts after video ends (${a.at}s >= ${spec.totalDuration.toFixed(1)}s)`,
        `set "at" < ${spec.totalDuration.toFixed(1)}s`);
    }
  }

  return { issues };
}

export const fmtLint = i => `[${i.code}] ${i.shot}: ${i.msg} → ${i.fix}`;
