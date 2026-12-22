/**
 * Pixel2D v2 — Unified Spec Renderer, Self-Discovery Catalog & Assembly API.
 * Supports sprite (recipe, layers, shapes, rows, patch, frames, outline, shadow, recolor),
 * autotile (16/47 + 3x3 preview), ui9slice (mockup + sheet), and palette display.
 * Pure portable ESM module (zero dependencies).
 */

import { PixelGrid, packHorizontalAtlas } from './grid.js';
import { getPalette, listPalettes, generateRamp } from './color.js';
import { listMaterials, resolveRamp } from './materials.js';
import { listRecipes, renderRecipe } from './recipes.js';
import { listSurfaces, renderAutotile } from './tiles.js';
import { listUIThemes, renderUI9Slice } from './ui9slice.js';
import { validateSpec } from './validate.js';
import { critiqueGrid } from './critic.js';
import { generateSpriteFramesTres, generateStyleBoxTres, generateTileSetTres } from './godot.js';

/**
 * Draw a single declarative shape onto a PixelGrid (with optional auto form shading & outline).
 */
function drawShape(target, shape, paletteMap) {
  const type = shape.type || shape.shape;
  const color = resolveColor(shape.color || shape.fill, paletteMap, shape.material);
  const targetGrid = shape.shade === 'auto' || shape.outline ? new PixelGrid(target.w, target.h) : target;

  if (type === 'rect') {
    targetGrid.fillRect(shape.x ?? 0, shape.y ?? 0, shape.w ?? 4, shape.h ?? 4, color);
  } else if (type === 'roundRect') {
    targetGrid.fillRoundRect(shape.x ?? 0, shape.y ?? 0, shape.w ?? 6, shape.h ?? 6, shape.r ?? 1, color);
  } else if (type === 'circle') {
    targetGrid.fillCircle(shape.cx ?? 8, shape.cy ?? 8, shape.r ?? 4, color);
  } else if (type === 'ellipse') {
    targetGrid.fillEllipse(shape.cx ?? 8, shape.cy ?? 8, shape.rx ?? 5, shape.ry ?? 4, color);
  } else if (type === 'diamond') {
    targetGrid.fillDiamond(shape.cx ?? 8, shape.cy ?? 8, shape.rx ?? 4, shape.ry ?? 4, color);
  } else if (type === 'poly' && Array.isArray(shape.points)) {
    targetGrid.fillPoly(shape.points, color);
  } else if (type === 'line') {
    targetGrid.drawLine(shape.x0 ?? 0, shape.y0 ?? 0, shape.x1 ?? 8, shape.y1 ?? 8, color, shape.pixelPerfect !== false);
  } else if (type === 'pixel') {
    targetGrid.set(shape.x ?? 0, shape.y ?? 0, color);
  }

  if (targetGrid !== target) {
    if (shape.shade === 'auto') {
      const ramp = shape.material
        ? resolveRamp(shape.material)
        : generateRamp(color, 5);
      targetGrid.applyFormShade(ramp, { dither: Boolean(shape.dither) });
    }
    if (shape.outline) {
      targetGrid.applyOutline(shape.outline === true ? 'auto' : shape.outline);
    }
    target.blit(targetGrid, 0, 0);
  }
}

function resolveColor(token, paletteMap, material) {
  if (token && typeof token === 'string') {
    if (paletteMap[token]) return paletteMap[token];
    if (token.startsWith('#') || token === 'transparent' || token === '.') return token;
  }
  if (material) return resolveRamp(material)[2];
  return '#7684a3';
}

/**
 * Apply patch array edits:
 *   [x, y, "#hex" | null]
 *   { x, y, color }
 *   { del: [x, y] }
 *   { rect: [x, y, w, h], color }
 */
function applyPatches(grid, patches, paletteMap) {
  if (!Array.isArray(patches)) return;
  for (const edit of patches) {
    if (Array.isArray(edit) && edit.length >= 2) {
      const [x, y, col] = edit;
      const resolved = col === null || col === '.' || col === 'transparent' ? 0 : resolveColor(col, paletteMap);
      grid.set(x, y, resolved, true);
    } else if (edit && typeof edit === 'object') {
      if (Array.isArray(edit.del)) {
        grid.set(edit.del[0], edit.del[1], 0, true);
      } else if (Array.isArray(edit.rect)) {
        const [x, y, w, h] = edit.rect;
        const resolved = edit.color === null || edit.color === '.' ? 0 : resolveColor(edit.color, paletteMap);
        grid.fillRect(x, y, w, h, resolved, true);
      } else if (typeof edit.x === 'number' && typeof edit.y === 'number') {
        const resolved = edit.color === null || edit.color === '.' ? 0 : resolveColor(edit.color, paletteMap);
        grid.set(edit.x, edit.y, resolved, true);
      }
    }
  }
}

/**
 * Render a palette swatch sheet as a clean pixel grid (useful for preview & CLI gallery).
 */
export function renderPaletteSheet(paletteId = 'alabaster_dawn') {
  const pal = getPalette(paletteId);
  const entries = Object.entries(pal.colors);
  const cols = 5;
  const rows = Math.ceil(entries.length / cols);
  const cellW = 14;
  const cellH = 12;
  const g = new PixelGrid(cols * cellW + 4, rows * cellH + 4);
  g.fill('#12151e');
  entries.forEach(([, hex], idx) => {
    const cx = 2 + (idx % cols) * cellW;
    const cy = 2 + Math.floor(idx / cols) * cellH;
    g.fillRoundRect(cx + 1, cy + 1, cellW - 2, cellH - 2, 1, hex);
    g.fillRect(cx + 2, cy + 1, cellW - 4, 1, '#ffffff28');
  });
  return { paletteId, palette: pal, grid: g };
}

/**
 * Render any validated Pixel2D v2 spec into frames, atlas, preview, critique, and optional Godot .tres.
 */
export function renderSpec(rawSpec, opts = {}) {
  const validation = validateSpec(rawSpec);
  if (!validation.ok) {
    return {
      ok: false,
      errors: validation.errors,
      warnings: validation.warnings,
    };
  }

  const spec = validation.normalized;
  const seed = Number(spec.seed) || 1337;
  const name = spec.name || spec.recipe || spec.surface || spec.theme || spec.paletteRef || 'asset';

  // ── Autotile ──
  if (spec.kind === 'autotile') {
    const tileRes = renderAutotile({
      surface: spec.surface || 'grass',
      mode: spec.mode || 16,
      tileSize: spec.tileSize || 16,
      seed,
    });
    const critique = critiqueGrid(tileRes.preview3x3, { kind: 'autotile', allowEdgeTouch: true });
    return {
      ok: true,
      kind: 'autotile',
      name,
      frames: [tileRes.preview3x3],
      atlas: tileRes.atlas,
      variants: tileRes.variants,
      decals: tileRes.decals,
      fps: 1,
      animated: false,
      critique,
      warnings: validation.warnings,
      godot: generateTileSetTres({
        surface: tileRes.surface,
        tileSize: tileRes.tileSize,
        cols: tileRes.cols,
        rows: tileRes.rows,
      }),
      meta: {
        kind: 'autotile',
        surface: tileRes.surface,
        mode: tileRes.mode,
        tileSize: tileRes.tileSize,
        cols: tileRes.cols,
        rows: tileRes.rows,
        tileCount: tileRes.tiles.length,
      },
    };
  }

  // ── UI 9-Slice ──
  if (spec.kind === 'ui9slice') {
    const uiRes = renderUI9Slice({
      theme: spec.theme || 'alabaster',
      colors: spec.colors,
    });
    // Slot live crisp icons inside the mockup's two inventory slots!
    const sword = renderRecipe('sword', {}, seed);
    const potion = renderRecipe('potion', { liquid: 'liquid_red', state: 'full' }, seed);
    if (sword) uiRes.mockup.blit(sword.frames[0], 106, 12);
    if (potion) uiRes.mockup.blit(potion.frames[0], 130, 12);

    const critique = critiqueGrid(uiRes.mockup, { kind: 'ui9slice', allowEdgeTouch: true });
    return {
      ok: true,
      kind: 'ui9slice',
      name,
      frames: [uiRes.mockup],
      atlas: uiRes.atlas,
      fps: 1,
      animated: false,
      critique,
      warnings: validation.warnings,
      godot: generateStyleBoxTres({ region: [2, 2, 28, 28], margin: 4 }),
      meta: {
        kind: 'ui9slice',
        theme: uiRes.themeId,
        label: uiRes.label,
        colors: uiRes.theme,
      },
    };
  }

  // ── Palette Display ──
  if (spec.kind === 'palette') {
    const palRes = renderPaletteSheet(spec.paletteRef || 'alabaster_dawn');
    return {
      ok: true,
      kind: 'palette',
      name: palRes.paletteId,
      frames: [palRes.grid],
      atlas: palRes.grid,
      fps: 1,
      animated: false,
      critique: critiqueGrid(palRes.grid, { allowEdgeTouch: true }),
      warnings: validation.warnings,
      godot: '',
      meta: {
        kind: 'palette',
        paletteId: palRes.paletteId,
        palette: palRes.palette,
      },
    };
  }

  // ── Sprite ──
  const refPal = getPalette(spec.paletteRef || 'alabaster_dawn');
  const paletteMap = { ...refPal.colors, ...(spec.palette || {}) };

  let baseFrames = [];
  let fps = spec.fps || 6;
  let canvasW = spec.canvas?.[0];
  let canvasH = spec.canvas?.[1];

  if (spec.recipe) {
    const r = renderRecipe(spec.recipe, spec.params || {}, seed);
    if (r) {
      baseFrames = r.frames;
      if (!spec.fps) fps = r.fps;
      if (!canvasW) canvasW = r.frames[0].w;
      if (!canvasH) canvasH = r.frames[0].h;
    }
  }
  canvasW = canvasW || 16;
  canvasH = canvasH || 16;

  if (baseFrames.length === 0) {
    baseFrames = [new PixelGrid(canvasW, canvasH)];
  } else if (baseFrames[0].w !== canvasW || baseFrames[0].h !== canvasH) {
    baseFrames = baseFrames.map((bf) => {
      const resized = new PixelGrid(canvasW, canvasH);
      resized.blit(bf, Math.floor((canvasW - bf.w) / 2), Math.floor((canvasH - bf.h) / 2));
      return resized;
    });
  }

  // Apply custom layers/shapes/rows/patches across base frames or explicit spec.frames[]
  const frameOverrides = Array.isArray(spec.frames) && spec.frames.length > 0 ? spec.frames : null;
  const count = frameOverrides ? Math.max(baseFrames.length, frameOverrides.length) : baseFrames.length;
  const frames = [];

  for (let i = 0; i < count; i++) {
    const g = baseFrames[i % baseFrames.length].clone();

    if (Array.isArray(spec.shapes)) {
      for (const sh of spec.shapes) drawShape(g, sh, paletteMap);
    }
    if (Array.isArray(spec.rows) && spec.rows.length > 0) {
      g.blitRows(spec.rows, paletteMap, spec.rowsOffset?.[0] ?? 0, spec.rowsOffset?.[1] ?? 0);
    }
    if (Array.isArray(spec.layers)) {
      for (const layer of spec.layers) {
        if (layer.recipe) {
          const lr = renderRecipe(layer.recipe, layer.params || {}, seed + i);
          if (lr) g.blit(lr.frames[i % lr.frames.length], layer.x ?? 0, layer.y ?? 0, { flipX: layer.flipX, flipY: layer.flipY, alpha: layer.alpha });
        }
        if (Array.isArray(layer.shapes)) {
          for (const sh of layer.shapes) drawShape(g, sh, paletteMap);
        }
        if (Array.isArray(layer.rows)) {
          g.blitRows(layer.rows, paletteMap, layer.x ?? 0, layer.y ?? 0);
        }
      }
    }
    if (spec.outline && !spec.recipe) {
      g.applyOutline(spec.outline === true ? 'auto' : resolveColor(spec.outline, paletteMap));
    }
    if (spec.recolor) g.recolor(spec.recolor);
    if (spec.patch) applyPatches(g, spec.patch, paletteMap);

    if (frameOverrides && frameOverrides[i]) {
      const ov = frameOverrides[i];
      if (ov.patch) applyPatches(g, ov.patch, paletteMap);
      if (Array.isArray(ov.shapes)) {
        for (const sh of ov.shapes) drawShape(g, sh, paletteMap);
      }
      if (Array.isArray(ov.rows)) {
        g.blitRows(ov.rows, paletteMap, ov.x ?? 0, ov.y ?? 0);
      }
    }

    if (spec.groundShadow) g.applyGroundShadow();
    frames.push(g);
  }

  const atlas = packHorizontalAtlas(frames);
  const critique = critiqueGrid(frames[0], {
    kind: 'sprite',
    allowEdgeTouch: Boolean(opts.allowEdgeTouch || spec.allowEdgeTouch),
  });

  return {
    ok: true,
    kind: 'sprite',
    name,
    frames,
    atlas,
    fps,
    animated: frames.length > 1,
    critique,
    warnings: validation.warnings,
    godot: generateSpriteFramesTres({
      name,
      frameW: canvasW,
      frameH: canvasH,
      frameCount: frames.length,
      fps,
    }),
    meta: {
      kind: 'sprite',
      name,
      recipe: spec.recipe || null,
      width: canvasW,
      height: canvasH,
      frameCount: frames.length,
      fps,
      paletteRef: spec.paletteRef || 'alabaster_dawn',
      seed,
    },
  };
}

/**
 * Assemble a sprite spec by merging template + palette + patch overrides.
 */
export function assembleSpec(templateSpec, paletteRef, patch) {
  const out = JSON.parse(JSON.stringify(templateSpec || {}));
  if (paletteRef) out.paletteRef = paletteRef;
  if (Array.isArray(patch)) {
    out.patch = [...(out.patch || []), ...patch];
  }
  return out;
}

/**
 * Machine-readable self-discovery catalog for AI agents.
 */
export function catalog() {
  return {
    ok: true,
    engine: 'pixel2d-v2',
    version: '2.0.0',
    recipes: listRecipes(),
    surfaces: listSurfaces(),
    uiThemes: listUIThemes(),
    palettes: listPalettes(),
    materials: listMaterials(),
    outputs: {
      sprite: ['atlas.png', 'preview.png', 'preview.gif (if animated)', 'pixel2d.json', 'sprite.tres (--godot)'],
      autotile: ['atlas.png', 'preview_3x3.png', 'variants.png', 'pixel2d.json', 'tileset.tres (--godot)'],
      ui9slice: ['atlas.png', 'preview_ui.png', 'pixel2d.json', 'stylebox.tres (--godot)'],
    },
  };
}
