/**
 * Pixel2D v2 — Objective Quality Critic & Machine-Readable Pixel Linter.
 * Scores art on color discipline, hue-shift ramp quality, orphan pixels,
 * banding, edge touch, contrast/readability, silhouette solidity, outline tint,
 * and balance — returning actionable hints with exact [x, y] coordinates.
 * Pure portable ESM module (zero dependencies).
 */

import { hueDelta, luminance, parseColor, rgbToHsl, toHex } from './color.js';

function clampScore(n) {
  return Math.max(0, Math.min(100, Math.round(n)));
}

/**
 * Critique a single PixelGrid sprite frame.
 * @param {import('./grid.js').PixelGrid} grid
 * @param {object} [opts]
 * @param {boolean} [opts.allowEdgeTouch=false] set true for full-bleed tiles/UI sheets
 * @param {string} [opts.kind='sprite']
 */
export function critiqueGrid(grid, opts = {}) {
  const allowEdgeTouch = Boolean(opts.allowEdgeTouch || opts.kind === 'autotile' || opts.kind === 'ui9slice');
  const warnings = [];
  const totalPixels = grid.w * grid.h;

  // Gather opaque pixels (alpha >= 200 for core silhouette metrics)
  let solidCount = 0;
  let pureBlackCount = 0;
  const pureBlackCoords = [];
  const edgeCoords = [];
  const solidColors = new Map();

  for (let y = 0; y < grid.h; y++) {
    for (let x = 0; x < grid.w; x++) {
      const p = grid.get(x, y);
      const a = p & 255;
      if (a < 180) continue;
      solidCount++;
      const hex = toHex(p);
      solidColors.set(hex, (solidColors.get(hex) || 0) + 1);
      if (hex === '#000000') {
        pureBlackCount++;
        if (pureBlackCoords.length < 8) pureBlackCoords.push([x, y]);
      }
      if (!allowEdgeTouch && (x === 0 || y === 0 || x === grid.w - 1 || y === grid.h - 1)) {
        edgeCoords.push([x, y]);
      }
    }
  }

  if (solidCount === 0) {
    return {
      ok: false,
      score: 0,
      grade: 'F',
      stats: { width: grid.w, height: grid.h, colors: 0, opaquePixels: 0, coverage: 0 },
      metrics: {},
      warnings: [
        {
          code: 'EMPTY_CANVAS',
          severity: 'error',
          message: 'Rendered canvas has no opaque pixels.',
          hint: 'Specify a valid recipe, shapes, or ASCII rows.',
          coords: [],
        },
      ],
    };
  }

  const colorList = Array.from(solidColors.keys()).sort((a, b) => luminance(a) - luminance(b));
  const colorCount = colorList.length;

  // 1. Color budget discipline (<=18 at 16×16, scales softly with canvas size)
  const budget = grid.w <= 16 && grid.h <= 16 ? 18 : grid.w <= 24 && grid.h <= 24 ? 22 : 28;
  let colorScore = 100;
  if (colorCount > budget) {
    const over = colorCount - budget;
    colorScore = clampScore(100 - over * 7);
    warnings.push({
      code: 'COLOR_BUDGET',
      severity: over > 4 ? 'warning' : 'info',
      message: `Uses ${colorCount} solid colors (target <= ${budget} for ${grid.w}×${grid.h}).`,
      hint: 'Merge near-duplicate shades or stick to 1-2 cohesive 5-stop material ramps.',
      coords: [],
    });
  }

  // 2. Hue-shift / ramp continuity check
  let hueShiftSteps = 0;
  let lumPairs = 0;
  let maxLum = 0;
  let minLum = 1;
  for (const hex of colorList) {
    const lum = luminance(hex);
    if (lum < minLum) minLum = lum;
    if (lum > maxLum) maxLum = lum;
  }
  const chromatic = colorList
    .map((hex) => {
      const [r, g, b] = parseColor(hex);
      const [h, s, l] = rgbToHsl(r, g, b);
      return { hex, h, s, l };
    })
    .filter((c) => c.s >= 0.1);
  for (let i = 1; i < chromatic.length; i++) {
    const dL = Math.abs(chromatic[i].l - chromatic[i - 1].l);
    const dH = Math.abs(hueDelta(chromatic[i - 1].h, chromatic[i].h));
    if (dL >= 0.04 && dL <= 0.32) {
      lumPairs++;
      if (dH >= 2.5) hueShiftSteps++;
    }
  }
  const rampScore =
    chromatic.length < 3 || lumPairs === 0
      ? 88
      : clampScore(68 + (hueShiftSteps / lumPairs) * 32);
  if (chromatic.length >= 4 && lumPairs >= 2 && hueShiftSteps === 0) {
    warnings.push({
      code: 'FLAT_RAMP',
      severity: 'info',
      message: 'Color ramp shifts only in brightness with zero hue shift.',
      hint: 'Pull shadow stops cooler (indigo/violet) and highlight stops warmer (gold) for 16-bit richness.',
      coords: [],
    });
  }

  // 3. Orphan pixel detection (isolated 1px solid noise with zero 8-connected solid neighbors)
  const orphanCoords = [];
  for (let y = 0; y < grid.h; y++) {
    for (let x = 0; x < grid.w; x++) {
      if ((grid.get(x, y) & 255) < 200) continue;
      let neighbors = 0;
      for (let dy = -1; dy <= 1; dy++) {
        for (let dx = -1; dx <= 1; dx++) {
          if (dx === 0 && dy === 0) continue;
          if ((grid.get(x + dx, y + dy) & 255) >= 180) neighbors++;
        }
      }
      if (neighbors === 0) orphanCoords.push([x, y]);
    }
  }
  const orphanScore = clampScore(100 - orphanCoords.length * 24);
  if (orphanCoords.length > 0) {
    warnings.push({
      code: 'ORPHAN_PIXEL',
      severity: 'warning',
      message: `Found ${orphanCoords.length} isolated orphan pixel(s) at ${orphanCoords
        .slice(0, 5)
        .map(([x, y]) => `[${x},${y}]`)
        .join(', ')}.`,
      hint: 'Connect stray pixels into clusters or run "fix" to remove them automatically.',
      coords: orphanCoords.slice(0, 16),
    });
  }

  // 4. Edge-touch check
  const edgeScore = allowEdgeTouch ? 100 : clampScore(100 - edgeCoords.length * 16);
  if (!allowEdgeTouch && edgeCoords.length > 0) {
    warnings.push({
      code: 'EDGE_TOUCH',
      severity: 'warning',
      message: `${edgeCoords.length} opaque pixel(s) touch the canvas border (first: [${edgeCoords[0][0]},${edgeCoords[0][1]}]).`,
      hint: 'Keep a 1px transparent margin around sprites so outlines never clip at the edge.',
      coords: edgeCoords.slice(0, 16),
    });
  }

  // 5. Outline quality check (penalizes pure #000000)
  const outlineScore = pureBlackCount === 0 ? 100 : clampScore(100 - pureBlackCount * 8);
  if (pureBlackCount > 0) {
    warnings.push({
      code: 'PURE_BLACK',
      severity: 'warning',
      message: `Uses ${pureBlackCount} pure #000000 pixel(s).`,
      hint: 'Replace pure black with a cool dark-tinted ink (e.g. #221c2c) for softer modern pixel art.',
      coords: pureBlackCoords,
    });
  }

  // 6. Contrast & dynamic range
  const contrastRange = maxLum - minLum;
  const contrastScore = clampScore(
    contrastRange >= 0.5 ? 100 : contrastRange >= 0.34 ? 84 : contrastRange * 210
  );
  if (contrastRange < 0.34) {
    warnings.push({
      code: 'LOW_CONTRAST',
      severity: 'warning',
      message: `Low value contrast (${Math.round(contrastRange * 100)}% luminance range).`,
      hint: 'Deepen outline/shadow stops and add a crisp 1-2px specular glint on the top-left edge.',
      coords: [],
    });
  }

  // 7. Silhouette solidity (largest connected component ratio + bounding fill)
  const b = grid.bounds();
  const visited = new Uint8Array(totalPixels);
  let largestComp = 0;
  for (let y = 0; y < grid.h; y++) {
    for (let x = 0; x < grid.w; x++) {
      const idx = y * grid.w + x;
      if (visited[idx] || (grid.get(x, y) & 255) < 180) continue;
      let count = 0;
      const stack = [[x, y]];
      visited[idx] = 1;
      while (stack.length) {
        const [cx, cy] = stack.pop();
        count++;
        for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1], [1, 1], [-1, 1], [1, -1], [-1, -1]]) {
          const nx = cx + dx;
          const ny = cy + dy;
          if (nx < 0 || ny < 0 || nx >= grid.w || ny >= grid.h) continue;
          const nidx = ny * grid.w + nx;
          if (!visited[nidx] && (grid.get(nx, ny) & 255) >= 180) {
            visited[nidx] = 1;
            stack.push([nx, ny]);
          }
        }
      }
      if (count > largestComp) largestComp = count;
    }
  }
  const compRatio = largestComp / solidCount;
  const bboxFill = b ? solidCount / (b.w * b.h) : 0;
  const silhouetteScore = clampScore(
    compRatio * 75 + (bboxFill >= 0.25 && bboxFill <= 0.92 ? 25 : 14)
  );
  if (compRatio < 0.85 && orphanCoords.length === 0) {
    warnings.push({
      code: 'FRAGMENTED_SILHOUETTE',
      severity: 'info',
      message: `Main silhouette holds ${Math.round(compRatio * 100)}% of solid pixels.`,
      hint: 'Check whether floating accents (sparks, dust) are intentional.',
      coords: [],
    });
  }

  // 8. Banding detector (adjacent parallel runs of identical 3+ length sharing exact start/end)
  let bandCount = 0;
  const bandCoords = [];
  for (let y = 0; y < grid.h - 1; y++) {
    let runColor = 0;
    let runStart = 0;
    let runLen = 0;
    for (let x = 0; x <= grid.w; x++) {
      const c = x < grid.w ? grid.get(x, y) : 0;
      if (c === runColor && (c & 255) >= 200) {
        runLen++;
      } else {
        if (runLen >= 4 && runColor !== 0) {
          // Check if row below has an adjacent parallel run of a different shade matching start & end
          const belowC = grid.get(runStart, y + 1);
          if ((belowC & 255) >= 200 && belowC !== runColor) {
            let match = true;
            for (let rx = runStart; rx < runStart + runLen; rx++) {
              if (grid.get(rx, y + 1) !== belowC) {
                match = false;
                break;
              }
            }
            if (match && grid.get(runStart - 1, y + 1) !== belowC && grid.get(runStart + runLen, y + 1) !== belowC) {
              bandCount++;
              if (bandCoords.length < 4) bandCoords.push([runStart, y]);
            }
          }
        }
        runColor = c;
        runStart = x;
        runLen = (c & 255) >= 200 ? 1 : 0;
      }
    }
  }
  const bandingScore = clampScore(100 - Math.max(0, bandCount - 2) * 8);
  if (bandCount > 4) {
    warnings.push({
      code: 'BANDING',
      severity: 'info',
      message: `Detected ${bandCount} parallel pixel bands that may look pillow-shaded.`,
      hint: 'Stagger shade transitions organically along the form instead of aligning edges.',
      coords: bandCoords,
    });
  }

  // 9. Alignment / Center-of-mass balance
  let sumX = 0;
  let sumY = 0;
  for (let y = 0; y < grid.h; y++) {
    for (let x = 0; x < grid.w; x++) {
      if ((grid.get(x, y) & 255) >= 180) {
        sumX += x;
        sumY += y;
      }
    }
  }
  const comX = sumX / solidCount;
  const comY = sumY / solidCount;
  const offX = Math.abs(comX - (grid.w - 1) / 2) / (grid.w / 2);
  const offY = Math.abs(comY - (grid.h - 1) / 2) / (grid.h / 2);
  const alignmentScore = clampScore(100 - Math.max(0, Math.hypot(offX, offY) - 0.18) * 65);

  const metrics = {
    colorBudget: colorScore,
    rampQuality: rampScore,
    orphanPixels: orphanScore,
    edgeTouch: edgeScore,
    outlineQuality: outlineScore,
    contrast: contrastScore,
    silhouetteSolidity: silhouetteScore,
    banding: bandingScore,
    alignment: alignmentScore,
  };

  // Weighted overall score
  const score = clampScore(
    colorScore * 0.14 +
      rampScore * 0.12 +
      orphanScore * 0.18 +
      edgeScore * 0.14 +
      outlineScore * 0.1 +
      contrastScore * 0.12 +
      silhouetteScore * 0.1 +
      bandingScore * 0.05 +
      alignmentScore * 0.05
  );

  const grade =
    score >= 93 ? 'S' : score >= 85 ? 'A' : score >= 75 ? 'B' : score >= 62 ? 'C' : score >= 45 ? 'D' : 'F';

  return {
    ok: warnings.every((w) => w.severity !== 'error'),
    score,
    grade,
    stats: {
      width: grid.w,
      height: grid.h,
      colors: colorCount,
      colorBudget: budget,
      opaquePixels: solidCount,
      coverage: Math.round((solidCount / totalPixels) * 100),
      contrastRange: Math.round(contrastRange * 100),
      orphans: orphanCoords.length,
      edgeTouches: edgeCoords.length,
      pureBlack: pureBlackCount,
      bands: bandCount,
      palette: colorList,
    },
    metrics,
    warnings,
  };
}
