// lib/storyboard.mjs — Generates a compact PNG contact sheet of key moments per shot
// (start / mid / end) with timecodes and safe-area guides for visual AI CLI review.
import fs from 'node:fs';
import { encodePNG } from './png.mjs';
import { renderShotFrame, drawRect, drawBorder } from './compositor.mjs';
import { drawText } from './font.mjs';

function downscaleNearest(src, sw, sh, dw, dh) {
  const out = new Uint8Array(dw * dh * 4);
  for (let y = 0; y < dh; y++) {
    const sy = Math.min(sh - 1, Math.floor((y * sh) / dh));
    for (let x = 0; x < dw; x++) {
      const sx = Math.min(sw - 1, Math.floor((x * sw) / dw));
      const si = (sy * sw + sx) * 4;
      const di = (y * dw + x) * 4;
      out[di] = src[si]; out[di + 1] = src[si + 1]; out[di + 2] = src[si + 2]; out[di + 3] = 255;
    }
  }
  return out;
}

export function writeStoryboardPNG(spec, assets, outPath, opts = {}) {
  const perShot = Math.max(1, Math.min(3, Number(opts.perShot ?? 2)));
  const maxThumbW = Number(opts.thumbW ?? (spec.width >= spec.height ? 320 : 180));
  const thumbW = Math.min(spec.width, maxThumbW);
  const thumbH = Math.max(40, Math.round((thumbW * spec.height) / spec.width));
  const showSafe = opts.safeArea !== false;

  const cells = [];
  for (const sh of spec.shots) {
    const picks = perShot === 1
      ? [Math.floor(sh.frameCount / 2)]
      : perShot === 2
        ? [Math.floor(sh.frameCount * 0.15), Math.max(0, Math.floor(sh.frameCount * 0.8))]
        : [0, Math.floor(sh.frameCount / 2), Math.max(0, sh.frameCount - 1)];
    for (let pi = 0; pi < picks.length; pi++) {
      const lf = Math.max(0, Math.min(sh.frameCount - 1, picks[pi]));
      const timeSec = sh.startSec + lf / spec.fps;
      const raw = renderShotFrame(spec, assets, sh, lf);
      const thumb = thumbW === spec.width && thumbH === spec.height
        ? raw
        : downscaleNearest(raw, spec.width, spec.height, thumbW, thumbH);
      cells.push({
        label: `${sh.id}  ${timeSec.toFixed(1)}s`,
        thumb,
      });
    }
  }

  const cols = Math.min(cells.length || 1, Number(opts.cols ?? (perShot * 2 <= 4 ? perShot * 2 : 3)));
  const rows = Math.ceil(Math.max(1, cells.length) / cols);
  const pad = 12, gap = 10, labelH = 14, headH = 26;
  const W = pad * 2 + cols * thumbW + (cols - 1) * gap;
  const H = headH + pad * 2 + rows * (thumbH + labelH) + (rows - 1) * gap;
  const img = new Uint8Array(W * H * 4);
  drawRect(img, W, H, 0, 0, W, H, [12, 15, 22], 1);
  drawText(
    img, W, H,
    `${spec.name}  ${spec.width}x${spec.height}@${spec.fps}fps  ${spec.totalDuration.toFixed(1)}s  ${spec.shots.length} shots`,
    pad, 9, [226, 232, 240], { scale: 1 },
  );

  cells.forEach((cell, i) => {
    const col = i % cols, row = Math.floor(i / cols);
    const ox = pad + col * (thumbW + gap);
    const oy = headH + pad + row * (thumbH + labelH + gap);
    drawText(img, W, H, cell.label, ox, oy, [79, 209, 197], { scale: 1 });
    const ty = oy + labelH;
    for (let y = 0; y < thumbH; y++) {
      const dstOff = ((ty + y) * W + ox) * 4;
      const srcOff = y * thumbW * 4;
      img.set(cell.thumb.subarray(srcOff, srcOff + thumbW * 4), dstOff);
    }
    if (showSafe) {
      const sx = Math.round((spec.safeArea.left / spec.width) * thumbW);
      const sy = Math.round((spec.safeArea.top / spec.height) * thumbH);
      const sw = Math.max(4, thumbW - Math.round(((spec.safeArea.left + spec.safeArea.right) / spec.width) * thumbW));
      const sh = Math.max(4, thumbH - Math.round(((spec.safeArea.top + spec.safeArea.bottom) / spec.height) * thumbH));
      drawBorder(img, W, H, ox + sx, ty + sy, sw, sh, 1, [246, 173, 85], 0.45);
    }
    drawBorder(img, W, H, ox - 1, ty - 1, thumbW + 2, thumbH + 2, 1, [48, 60, 82], 1);
  });

  fs.writeFileSync(outPath, encodePNG(img, W, H));
  return { outPath, width: W, height: H, cells: cells.length };
}
