/**
 * Pixel2D v2 — Strict forgiving spec validator + deterministic auto-fixer.
 * Produces actionable error objects { code, path, message, hint } for AI agents.
 * Pure portable ESM module (zero dependencies).
 */

import { RECIPES } from './recipes.js';
import { SURFACES } from './tiles.js';
import { UI_THEMES } from './ui9slice.js';
import { PALETTES, deriveOutlineColor, luminance, toHex, parseColor } from './color.js';
import { PixelGrid, toPacked } from './grid.js';

const VALID_KINDS = ['sprite', 'autotile', 'ui9slice', 'palette'];
const VALID_SHAPES = ['rect', 'roundRect', 'circle', 'ellipse', 'poly', 'line', 'diamond', 'pixel'];

/**
 * Validate a parsed Pixel2D v2 spec object.
 * Returns { ok, errors[], warnings[], normalized }.
 */
export function validateSpec(spec) {
  const errors = [];
  const warnings = [];

  if (!spec || typeof spec !== 'object' || Array.isArray(spec)) {
    return {
      ok: false,
      errors: [
        {
          code: 'INVALID_ROOT',
          path: '$',
          message: 'Spec must be a JSON object.',
          hint: 'Start with { "kind": "sprite", "recipe": "sword" }.',
        },
      ],
      warnings: [],
      normalized: null,
    };
  }

  const kind = spec.kind || (spec.surface ? 'autotile' : spec.theme ? 'ui9slice' : 'sprite');
  if (!VALID_KINDS.includes(kind)) {
    errors.push({
      code: 'UNKNOWN_KIND',
      path: '$.kind',
      message: `Unknown spec kind "${kind}".`,
      hint: `Use one of: ${VALID_KINDS.join(', ')}.`,
    });
  }

  if (spec.paletteRef && !PALETTES[spec.paletteRef]) {
    errors.push({
      code: 'UNKNOWN_PALETTE',
      path: '$.paletteRef',
      message: `Unknown paletteRef "${spec.paletteRef}".`,
      hint: `Valid palettes: ${Object.keys(PALETTES).join(', ')}.`,
    });
  }

  if (spec.seed !== undefined && (typeof spec.seed !== 'number' || !Number.isFinite(spec.seed))) {
    errors.push({
      code: 'INVALID_SEED',
      path: '$.seed',
      message: 'seed must be a finite number.',
      hint: 'Use an integer like "seed": 1337.',
    });
  }

  if (kind === 'sprite') {
    if (spec.canvas !== undefined) {
      if (
        !Array.isArray(spec.canvas) ||
        spec.canvas.length !== 2 ||
        !Number.isInteger(spec.canvas[0]) ||
        !Number.isInteger(spec.canvas[1]) ||
        spec.canvas[0] < 4 ||
        spec.canvas[1] < 4 ||
        spec.canvas[0] > 128 ||
        spec.canvas[1] > 128
      ) {
        errors.push({
          code: 'INVALID_CANVAS',
          path: '$.canvas',
          message: 'canvas must be [width, height] integers between 4 and 128.',
          hint: 'Example: "canvas": [16, 16] or [24, 24].',
        });
      }
    }

    if (spec.recipe !== undefined) {
      if (typeof spec.recipe !== 'string' || !RECIPES[spec.recipe]) {
        const suggestions = Object.keys(RECIPES).slice(0, 10).join(', ');
        errors.push({
          code: 'UNKNOWN_RECIPE',
          path: '$.recipe',
          message: `Unknown recipe "${spec.recipe}".`,
          hint: `Run "pixel2d catalog --json" to list all recipes (e.g. ${suggestions}...).`,
        });
      } else if (spec.params && typeof spec.params === 'object') {
        const def = RECIPES[spec.recipe].params || {};
        for (const [k, v] of Object.entries(spec.params)) {
          const pd = def[k];
          if (!pd) {
            warnings.push({
              code: 'UNKNOWN_PARAM',
              path: `$.params.${k}`,
              message: `Recipe "${spec.recipe}" does not define param "${k}".`,
              hint: Object.keys(def).length
                ? `Supported params: ${Object.keys(def).join(', ')}.`
                : 'This recipe takes no params.',
            });
          } else if (pd.options && !pd.options.includes(v) && !(typeof v === 'string' && v.startsWith('#'))) {
            warnings.push({
              code: 'UNLISTED_PARAM_VALUE',
              path: `$.params.${k}`,
              message: `Value "${v}" is not a standard preset for "${k}".`,
              hint: `Try one of: ${pd.options.join(', ')} (or a #hex color).`,
            });
          }
        }
      }
    }

    if (spec.palette !== undefined && (typeof spec.palette !== 'object' || Array.isArray(spec.palette))) {
      errors.push({
        code: 'INVALID_PALETTE_MAP',
        path: '$.palette',
        message: 'palette must be an object mapping single characters to hex colors.',
        hint: 'Example: "palette": { "a": "#e0a236", "b": "#221c2c" }.',
      });
    } else if (spec.palette) {
      for (const [ch, hex] of Object.entries(spec.palette)) {
        if (hex !== null && hex !== '.' && hex !== 'transparent' && !parseColor(hex)) {
          errors.push({
            code: 'INVALID_COLOR',
            path: `$.palette.${ch}`,
            message: `Invalid color value "${hex}".`,
            hint: 'Use #rrggbb hex notation (e.g. "#d95763") or "transparent".',
          });
        }
      }
    }

    if (spec.rows !== undefined) {
      if (!Array.isArray(spec.rows) || spec.rows.some((r) => typeof r !== 'string')) {
        errors.push({
          code: 'INVALID_ROWS',
          path: '$.rows',
          message: 'rows must be an array of equal-length strings.',
          hint: 'Use "." for transparent pixels and palette keys for filled pixels.',
        });
      }
    }

    if (spec.shapes !== undefined) {
      if (!Array.isArray(spec.shapes)) {
        errors.push({
          code: 'INVALID_SHAPES',
          path: '$.shapes',
          message: 'shapes must be an array of shape objects.',
          hint: 'Example: "shapes": [{ "type": "ellipse", "cx": 8, "cy": 8, "rx": 5, "ry": 4, "material": "gold" }].',
        });
      } else {
        spec.shapes.forEach((sh, i) => {
          const st = sh?.type || sh?.shape;
          if (!sh || typeof sh !== 'object' || !VALID_SHAPES.includes(st)) {
            errors.push({
              code: 'INVALID_SHAPE_TYPE',
              path: `$.shapes[${i}]`,
              message: `Shape missing valid type (got "${st}").`,
              hint: `Use one of: ${VALID_SHAPES.join(', ')}.`,
            });
          }
        });
      }
    }

    if (spec.patch !== undefined && !Array.isArray(spec.patch)) {
      errors.push({
        code: 'INVALID_PATCH',
        path: '$.patch',
        message: 'patch must be an array of edits.',
        hint: 'Example: "patch": [[7, 4, "#fff5cc"], { "del": [2, 2] }].',
      });
    }

    const hasContent =
      Boolean(spec.recipe) ||
      (Array.isArray(spec.rows) && spec.rows.length > 0) ||
      (Array.isArray(spec.shapes) && spec.shapes.length > 0) ||
      (Array.isArray(spec.layers) && spec.layers.length > 0) ||
      (Array.isArray(spec.patch) && spec.patch.length > 0);
    if (!hasContent) {
      errors.push({
        code: 'EMPTY_SPRITE',
        path: '$',
        message: 'Sprite spec has no recipe, rows, shapes, or layers to draw.',
        hint: 'Add "recipe": "sword" or provide "shapes" / "rows".',
      });
    }
  } else if (kind === 'autotile') {
    if (spec.surface && !SURFACES[spec.surface]) {
      errors.push({
        code: 'UNKNOWN_SURFACE',
        path: '$.surface',
        message: `Unknown autotile surface "${spec.surface}".`,
        hint: `Valid surfaces: ${Object.keys(SURFACES).join(', ')}.`,
      });
    }
    if (spec.mode !== undefined && Number(spec.mode) !== 16 && Number(spec.mode) !== 47) {
      errors.push({
        code: 'INVALID_AUTOTILE_MODE',
        path: '$.mode',
        message: `Autotile mode must be 16 or 47 (got "${spec.mode}").`,
        hint: 'Use 16 for simple cardinal bitmasks or 47 for full blob transitions.',
      });
    }
  } else if (kind === 'ui9slice') {
    if (spec.theme && !UI_THEMES[spec.theme]) {
      errors.push({
        code: 'UNKNOWN_THEME',
        path: '$.theme',
        message: `Unknown UI theme "${spec.theme}".`,
        hint: `Valid themes: ${Object.keys(UI_THEMES).join(', ')}.`,
      });
    }
  }

  return {
    ok: errors.length === 0,
    errors,
    warnings,
    normalized: {
      ...spec,
      kind,
      seed: spec.seed ?? 1337,
    },
  };
}

/**
 * Safely parse a JSON string and validate it.
 */
export function parseAndValidateSpec(jsonText) {
  let parsed;
  try {
    parsed = JSON.parse(jsonText);
  } catch (err) {
    return {
      ok: false,
      errors: [
        {
          code: 'JSON_SYNTAX',
          path: '$',
          message: err instanceof Error ? err.message : 'Invalid JSON syntax.',
          hint: 'Check for trailing commas, missing quotes, or unclosed braces.',
        },
      ],
      warnings: [],
      normalized: null,
    };
  }
  return validateSpec(parsed);
}

/**
 * Auto-fix common pixel lint issues on a rendered PixelGrid:
 * - Removes isolated opaque orphan speckle pixels (no 8-connected opaque neighbor)
 * - Softens pure #000000 outline pixels into tinted dark plum-slate
 * - Recenters/shifts sprite away from 1px canvas borders if empty margin exists on opposite side
 */
export function fixGridIssues(grid, opts = {}) {
  const out = grid.clone();
  const fixes = [];

  // 1. Replace pure black (#000000) pixels with cool dark-tinted ink derived from brightest neighbor
  if (opts.tintBlack !== false) {
    let blackFixed = 0;
    for (let y = 0; y < out.h; y++) {
      for (let x = 0; x < out.w; x++) {
        const p = out.get(x, y);
        if ((p & 255) > 0 && toHex(p) === '#000000') {
          let neighbor = '#38304c';
          let bestLum = 0;
          for (const [dx, dy] of [[0, -1], [0, 1], [-1, 0], [1, 0]]) {
            const np = out.get(x + dx, y + dy);
            if ((np & 255) > 0 && toHex(np) !== '#000000') {
              const nl = luminance(np);
              if (nl > bestLum) {
                bestLum = nl;
                neighbor = toHex(np);
              }
            }
          }
          out.set(x, y, toPacked(deriveOutlineColor(neighbor, 0.72)), true);
          blackFixed++;
        }
      }
    }
    if (blackFixed > 0) fixes.push(`Tinted ${blackFixed} pure-black pixel(s) to cool dark ink.`);
  }

  // 2. Remove isolated 1px orphan noise pixels (zero opaque 8-neighbors)
  if (opts.removeOrphans !== false) {
    const remove = [];
    for (let y = 0; y < out.h; y++) {
      for (let x = 0; x < out.w; x++) {
        const p = out.get(x, y);
        if ((p & 255) < 220) continue; // skip intentional semi-transparent glow sparks
        let neighbors = 0;
        for (let dy = -1; dy <= 1; dy++) {
          for (let dx = -1; dx <= 1; dx++) {
            if (dx === 0 && dy === 0) continue;
            if ((out.get(x + dx, y + dy) & 255) >= 180) neighbors++;
          }
        }
        if (neighbors === 0) remove.push([x, y]);
      }
    }
    for (const [x, y] of remove) out.set(x, y, 0, true);
    if (remove.length > 0) fixes.push(`Removed ${remove.length} isolated orphan pixel(s).`);
  }

  // 3. Nudge away from canvas edges when space allows on the opposite side
  if (opts.fixEdgeTouch !== false) {
    const b = out.bounds();
    if (b) {
      let dx = 0;
      let dy = 0;
      if (b.x === 0 && b.maxX < out.w - 2) dx = 1;
      else if (b.maxX === out.w - 1 && b.x > 1) dx = -1;
      if (b.y === 0 && b.maxY < out.h - 2) dy = 1;
      else if (b.maxY === out.h - 1 && b.y > 1) dy = -1;
      if (dx !== 0 || dy !== 0) {
        const shifted = new PixelGrid(out.w, out.h);
        shifted.blit(out, dx, dy);
        fixes.push(`Nudged sprite by [${dx}, ${dy}] to restore 1px border margin.`);
        return { grid: shifted, fixes };
      }
    }
  }

  return { grid: out, fixes };
}

/**
 * Strip offending noisy pixels from a spec's `patch` array if they match orphan/black/edge warnings.
 */
export function fixSpec(spec, critique) {
  const next = JSON.parse(JSON.stringify(spec));
  const actions = [];
  if (!critique || !Array.isArray(next.patch)) return { spec: next, actions };

  const badCoords = new Set();
  for (const w of critique.warnings || []) {
    if ((w.code === 'ORPHAN_PIXEL' || w.code === 'EDGE_TOUCH') && Array.isArray(w.coords)) {
      for (const c of w.coords) badCoords.add(`${c[0]},${c[1]}`);
    }
  }
  if (badCoords.size > 0) {
    const before = next.patch.length;
    next.patch = next.patch.filter((entry) => {
      if (Array.isArray(entry) && entry.length >= 2) {
        return !badCoords.has(`${entry[0]},${entry[1]}`);
      }
      return true;
    });
    const removed = before - next.patch.length;
    if (removed > 0) actions.push(`Removed ${removed} offending patch edit(s).`);
    if (next.patch.length === 0) delete next.patch;
  }
  return { spec: next, actions };
}
