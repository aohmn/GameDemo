/**
 * Pixel2D v2 — Hand-tuned Semantic Recipe Library.
 * 19 Icons (16×16) + 15 Props (16×16..24×28, incl. 4 animated multi-frame props).
 * Every sprite uses selective tinted outlines (never pure #000), hue-shifted ramps,
 * top-left key light, crisp glints, and >=1px margin so default renders score high.
 * Pure portable ESM module (zero dependencies).
 */

import { PixelGrid } from './grid.js';
import { resolveRamp } from './materials.js';
import { mixHex } from './color.js';

/**
 * Build a selective dark-tinted outline around an interior pattern without clipping canvas edges.
 */
function addSelectiveOutline(grid, mode = '4') {
  // If any opaque pixel touches border, gently recenter interior 1px away first if empty opposite side
  const b = grid.bounds();
  if (b) {
    let dx = 0;
    let dy = 0;
    if (b.x <= 1 && b.maxX < grid.w - 2) dx = 1;
    else if (b.maxX >= grid.w - 2 && b.x > 1) dx = -1;
    if (b.y <= 1 && b.maxY < grid.h - 2) dy = 1;
    else if (b.maxY >= grid.h - 2 && b.y > 1) dy = -1;
    if (dx !== 0 || dy !== 0) {
      const shifted = new PixelGrid(grid.w, grid.h);
      shifted.blit(grid, dx, dy);
      grid.data.set(shifted.data);
    }
  }
  grid.applyOutline('auto', { mode, keepMargin: true });
  return grid;
}

/**
 * Paint a soft glowing radial pixel halo (sparse additive feel) for lanterns/torches/campfires.
 */
function paintGlowHalo(grid, cx, cy, rx, ry, colorHex, alpha = 0.22) {
  const hex = colorHex.startsWith('#') ? colorHex : '#ffd26b';
  for (let y = 0; y < grid.h; y++) {
    for (let x = 0; x < grid.w; x++) {
      if (grid.isOpaque(x, y)) continue;
      // Leave 1px border free so edge-touch stays clean
      if (x === 0 || y === 0 || x === grid.w - 1 || y === grid.h - 1) continue;
      const dx = (x - cx) / rx;
      const dy = (y - cy) / ry;
      const d = dx * dx + dy * dy;
      if (d <= 1.0) {
        const a = Math.round(alpha * (1 - d * 0.65) * 255);
        if (a > 12) {
          grid.set(x, y, hex + a.toString(16).padStart(2, '0'), true);
        }
      }
    }
  }
}

/**
 * Complete catalog of semantic recipes.
 * Each recipe exposes: category, size, animated, description, params, render(params, seed) -> { frames, fps, tags }
 */
export const RECIPES = {
  // ─────────────────────────────── ICONS (19) ───────────────────────────────

  sword: {
    category: 'icon',
    label: 'Broadsword',
    size: [16, 16],
    animated: false,
    description: 'Diagonal heroic broadsword with beveled steel fuller, gold crossguard, and ruby pommel.',
    params: {
      material: { type: 'string', default: 'steel', options: ['steel', 'iron', 'gold', 'copper', 'gem_sapphire', 'gem_ruby'] },
      guard: { type: 'string', default: 'gold', options: ['gold', 'copper', 'iron', 'steel'] },
      grip: { type: 'string', default: 'leather', options: ['leather', 'wood', 'cloth', 'dark_wood'] },
      gem: { type: 'string', default: 'gem_ruby', options: ['gem_ruby', 'gem_sapphire', 'gem_emerald', 'gold'] },
    },
    render(p = {}) {
      const b = resolveRamp(p.material || 'steel');
      const g = resolveRamp(p.guard || 'gold');
      const w = resolveRamp(p.grip || 'leather');
      const j = resolveRamp(p.gem || 'gem_ruby');
      const rows = [
        '................',
        '...........hh...',
        '..........hlmh..',
        '.........hlmmd..',
        '........hlmmd...',
        '.......hlmmd....',
        '......hlmmd.....',
        '..gg.hlmmd......',
        '..gGhlmmd.......',
        '...gGggd........',
        '...wwGGg........',
        '..wwd.gG........',
        '.jwd...g........',
        '.jj.............',
        '................',
        '................',
      ];
      // Clean hand-shaped classic RPG diagonal broadsword (14x14 inside 16x16)
      const bladeRows = [
        '................',
        '............hl..',
        '...........hlm..',
        '..........hlmd..',
        '.........hlmd...',
        '........hlmd....',
        '.......hlmd.....',
        '...Gg.hlmd......',
        '...GGhlmd.......',
        '....GGgd........',
        '...wwGGg........',
        '..wwd.Gg........',
        '.Jjd............',
        '.jj.............',
        '................',
        '................',
      ];
      void rows;
      const map = {
        h: b[4], l: b[3], m: b[2], d: b[1],
        G: g[3], g: g[2],
        w: w[2],
        J: j[3], j: j[2],
      };
      const grid = new PixelGrid(16, 16);
      grid.blitRows(bladeRows, map);
      // Small leather shade & hilt glint
      grid.set(3, 10, w[3]);
      grid.set(4, 10, w[1]);
      grid.set(2, 11, w[1]);
      grid.set(3, 11, w[2]);
      grid.set(3, 7, g[4]);
      grid.set(1, 12, j[4]);
      grid.set(12, 1, b[4]);
      addSelectiveOutline(grid);
      return { frames: [grid], fps: 1 };
    },
  },

  dagger: {
    category: 'icon',
    label: 'Dagger',
    size: [16, 16],
    animated: false,
    description: 'Compact angled roguish dirk with crisp edge glint and curved pommel.',
    params: {
      material: { type: 'string', default: 'steel', options: ['steel', 'iron', 'gold', 'gem_amethyst', 'gem_emerald'] },
      guard: { type: 'string', default: 'copper', options: ['copper', 'gold', 'iron', 'steel'] },
      grip: { type: 'string', default: 'dark_wood', options: ['dark_wood', 'leather', 'cloth', 'wood'] },
    },
    render(p = {}) {
      const b = resolveRamp(p.material || 'steel');
      const g = resolveRamp(p.guard || 'copper');
      const w = resolveRamp(p.grip || 'dark_wood');
      const rows = [
        '................',
        '................',
        '................',
        '..........hl....',
        '.........hlm....',
        '........hlmd....',
        '.......hlmd.....',
        '....Gg.lmd......',
        '....GGgmd.......',
        '.....GGg........',
        '....wwGG........',
        '...wwd.g........',
        '...gd...........',
        '................',
        '................',
        '................',
      ];
      const map = { h: b[4], l: b[3], m: b[2], d: b[1], G: g[3], g: g[2], w: w[2] };
      const grid = new PixelGrid(16, 16);
      grid.blitRows(rows, map);
      grid.set(4, 10, w[3]);
      grid.set(3, 11, w[1]);
      grid.set(3, 12, g[3]);
      grid.set(4, 12, g[1]);
      addSelectiveOutline(grid);
      return { frames: [grid], fps: 1 };
    },
  },

  shield: {
    category: 'icon',
    label: 'Heater Shield',
    size: [16, 16],
    animated: false,
    description: 'Heraldic heater shield with riveted metallic rim and painted emblem crest.',
    params: {
      rim: { type: 'string', default: 'gold', options: ['gold', 'steel', 'iron', 'copper'] },
      field: { type: 'string', default: 'liquid_blue', options: ['liquid_blue', 'liquid_red', 'foliage', 'cloth', 'steel', 'gem_amethyst'] },
      emblem: { type: 'string', default: 'gold', options: ['gold', 'steel', 'bone', 'ember'] },
    },
    render(p = {}) {
      const r = resolveRamp(p.rim || 'gold');
      const f = resolveRamp(p.field || 'liquid_blue');
      const e = resolveRamp(p.emblem || 'gold');
      const rows = [
        '................',
        '................',
        '...RRRRRRRRrr...',
        '..RHffffffFFrr..',
        '..RffFEEeFFfdr..',
        '..RffFEEEFFfdr..',
        '..RffFEEEFFfdr..',
        '..RffFfEfffddr..',
        '...RfFfEfffdr...',
        '...Rffffffddr...',
        '....Rffffddr....',
        '.....Rffddr.....',
        '......Rddr......',
        '.......rr.......',
        '................',
        '................',
      ];
      const map = {
        R: r[3], r: r[2], H: r[4], d: f[1],
        F: f[3], f: f[2], E: e[4], e: e[3],
      };
      const grid = new PixelGrid(16, 16);
      grid.blitRows(rows, map);
      // Darker rim shading on lower right
      grid.set(12, 2, r[1]);
      grid.set(13, 3, r[1]);
      grid.set(13, 4, r[1]);
      grid.set(13, 5, r[1]);
      grid.set(12, 8, r[1]);
      grid.set(11, 10, r[1]);
      grid.set(9, 12, r[1]);
      grid.set(8, 13, r[1]);
      grid.set(3, 2, r[4]);
      addSelectiveOutline(grid);
      return { frames: [grid], fps: 1 };
    },
  },

  coin: {
    category: 'icon',
    label: 'Gold Coin',
    size: [16, 16],
    animated: true,
    description: 'Beveled stamped coin with subtle rotating shimmer gleam.',
    params: {
      material: { type: 'string', default: 'gold', options: ['gold', 'steel', 'copper'] },
    },
    render(p = {}) {
      const m = resolveRamp(p.material || 'gold');
      const base = [
        '................',
        '................',
        '................',
        '......LLLL......',
        '....LLMMMMMM....',
        '...LMMHHMMMMD...',
        '...LMHMmmMMMD...',
        '...LMHMmmMMMD...',
        '...LMHMmmMMMD...',
        '...LMMdmmMMMD...',
        '...LMMMddMMMD...',
        '....MMMMMMMM....',
        '......DDDD......',
        '................',
        '................',
        '................',
      ];
      const map = { H: m[4], L: m[3], M: m[2], m: m[3], d: m[1], D: m[1] };
      const mkFrame = (glintPos) => {
        const g = new PixelGrid(16, 16);
        g.blitRows(base, map);
        // Inner ring highlight & shadow
        g.set(5, 4, m[4]);
        g.set(6, 3, m[4]);
        g.set(7, 6, m[4]);
        g.set(7, 7, m[4]);
        g.set(8, 8, m[1]);
        g.set(11, 10, m[1]);
        g.set(10, 11, m[1]);
        if (glintPos === 1) {
          g.set(4, 5, m[4]);
          g.set(5, 5, m[4]);
          g.set(5, 4, '#fffdf0');
        } else if (glintPos === 2) {
          g.set(6, 5, '#fffdf0');
          g.set(7, 5, m[4]);
          g.set(6, 6, m[4]);
        } else if (glintPos === 3) {
          g.set(9, 4, '#fffdf0');
          g.set(10, 5, m[4]);
        }
        addSelectiveOutline(g);
        return g;
      };
      return { frames: [mkFrame(0), mkFrame(1), mkFrame(2), mkFrame(3)], fps: 6 };
    },
  },

  heart: {
    category: 'icon',
    label: 'Heart',
    size: [16, 16],
    animated: true,
    description: 'Glossy plump vitality heart with dual specular highlight and subtle beat.',
    params: {
      material: { type: 'string', default: 'liquid_red', options: ['liquid_red', 'gem_ruby', 'gem_emerald', 'gem_sapphire', 'gem_amethyst', 'gold'] },
    },
    render(p = {}) {
      const m = resolveRamp(p.material || 'liquid_red');
      const full = [
        '................',
        '................',
        '................',
        '....LLL..MMM....',
        '...LHHLLMMMMM...',
        '..LHHMMMMMMMDD..',
        '..LLMMMMMMMMDD..',
        '..MMMMMMMMMMMD..',
        '...MMMMMMMMDD...',
        '....MMMMMMDD....',
        '.....MMMMDD.....',
        '......MMDD......',
        '.......DD.......',
        '................',
        '................',
        '................',
      ];
      const map = { H: m[4], L: m[3], M: m[2], D: m[1] };
      const f0 = new PixelGrid(16, 16);
      f0.blitRows(full, map);
      f0.set(4, 4, '#fff5f2');
      f0.set(5, 4, m[4]);
      f0.set(4, 5, m[4]);
      f0.set(10, 4, m[3]);
      addSelectiveOutline(f0);

      const f1 = new PixelGrid(16, 16);
      f1.blitRows(full, map, 0, -1);
      f1.set(4, 3, '#fff5f2');
      f1.set(5, 3, m[4]);
      f1.set(4, 4, m[4]);
      f1.set(10, 3, m[3]);
      addSelectiveOutline(f1);

      return { frames: [f0, f0, f1, f0], fps: 5 };
    },
  },

  gem: {
    category: 'icon',
    label: 'Cut Gemstone',
    size: [16, 16],
    animated: false,
    description: 'Faceted brilliant-cut crystal with crisp crown highlights and deep pavilion.',
    params: {
      material: { type: 'string', default: 'gem_sapphire', options: ['gem_sapphire', 'gem_ruby', 'gem_emerald', 'gem_amethyst', 'gold'] },
    },
    render(p = {}) {
      const m = resolveRamp(p.material || 'gem_sapphire');
      const rows = [
        '................',
        '................',
        '................',
        '.....HHHHLL.....',
        '....HHLLLLMM....',
        '...HLLLLMMMMD...',
        '..HLMMMMMMMMDD..',
        '..MMMMMMMMMMDD..',
        '...LMMMMMMMDD...',
        '....MMMMMMDD....',
        '.....MMMMDD.....',
        '......MMDD......',
        '.......DD.......',
        '................',
        '................',
        '................',
      ];
      const map = { H: m[4], L: m[3], M: m[2], D: m[1] };
      const g = new PixelGrid(16, 16);
      g.blitRows(rows, map);
      g.set(5, 4, '#f8feff');
      g.set(4, 5, '#f8feff');
      // Facet crisp table edge
      g.set(5, 6, m[3]); g.set(6, 6, m[3]); g.set(7, 6, m[3]);
      g.set(8, 6, m[2]); g.set(9, 6, m[2]);
      g.set(7, 8, m[3]); g.set(8, 9, m[1]);
      addSelectiveOutline(g);
      return { frames: [g], fps: 1 };
    },
  },

  potion: {
    category: 'icon',
    label: 'Potion Flask',
    size: [16, 16],
    animated: false,
    description: 'Corked glass flask with meniscus liquid, rim reflection, and state (full/half/empty).',
    params: {
      liquid: { type: 'string', default: 'liquid_red', options: ['liquid_red', 'liquid_blue', 'liquid_green', 'liquid_gold', 'liquid_purple'] },
      state: { type: 'string', default: 'full', options: ['full', 'half', 'empty'] },
      shape: { type: 'string', default: 'round', options: ['round', 'flask'] },
    },
    render(p = {}) {
      const state = p.state || 'full';
      const shape = p.shape || 'round';
      const l = resolveRamp(p.liquid || 'liquid_red');
      const gl = resolveRamp('glass');
      const wk = resolveRamp('wood');
      const rows = shape === 'flask'
        ? [
            '................',
            '......ccCC......',
            '......cCCC......',
            '.....GGggGG.....',
            '......GggG......',
            '......GggG......',
            '.....Gg..gG.....',
            '....Gg....gG....',
            '...Gg......gG...',
            '..Gg........gG..',
            '..Gg........gG..',
            '..GgggggggggG...',
            '...GGGGGGGGGG...',
            '................',
            '................',
            '................',
          ]
        : [
            '................',
            '......ccCC......',
            '......cCCC......',
            '.....GGggGG.....',
            '......GggG......',
            '......GggG......',
            '....GG....GG....',
            '...G........G...',
            '...G........G...',
            '...G........G...',
            '...G........G...',
            '....G......G....',
            '.....GGGGGG.....',
            '................',
            '................',
            '................',
          ];

      const map = {
        c: wk[2], C: wk[3],
        G: gl[3], g: gl[2],
      };
      const grid = new PixelGrid(16, 16);
      grid.blitRows(rows, map);

      // Fill interior glass & liquid based on shape/state
      const fillTop = shape === 'flask' ? 7 : 7;
      const liquidTop = state === 'full' ? 7 : state === 'half' ? 9 : 99;
      for (let y = 6; y <= 11; y++) {
        const span = shape === 'flask'
          ? y === 6 ? [7, 8] : y === 7 ? [6, 9] : y === 8 ? [5, 10] : y === 9 ? [4, 11] : y === 10 ? [4, 11] : [4, 10]
          : y === 6 ? [6, 9] : y >= 7 && y <= 10 ? [4, 11] : [5, 10];
        for (let x = span[0]; x <= span[1]; x++) {
          if (y >= liquidTop && state !== 'empty') {
            let col = l[2];
            if (y === liquidTop) col = x <= 7 ? l[4] : l[3]; // bright meniscus
            else if (x >= span[1] - 1 || y === 11) col = l[1]; // cool right/bottom shadow
            else if (x === span[0] + 1 && y < 10) col = l[3];
            grid.set(x, y, col, true);
          } else {
            grid.set(x, y, y < fillTop ? gl[2] : gl[1], true);
          }
        }
      }
      // Bubbles inside full/half liquid
      if (state === 'full') {
        grid.set(9, 9, l[3]);
        grid.set(6, 10, l[3]);
      }
      // Crisp specular glass streak on left belly
      grid.set(4, 8, gl[4]);
      grid.set(4, 9, gl[4]);
      grid.set(5, 7, gl[4]);
      // Cork shadow
      grid.set(8, 2, wk[1]);
      grid.set(7, 1, wk[4]);
      addSelectiveOutline(grid);
      return { frames: [grid], fps: 1 };
    },
  },

  chest: {
    category: 'icon',
    label: 'Treasure Chest',
    size: [16, 16],
    animated: false,
    description: 'Iron- or gold-banded wooden chest with closed and open glowing gold states.',
    params: {
      wood: { type: 'string', default: 'wood', options: ['wood', 'dark_wood', 'leather'] },
      band: { type: 'string', default: 'gold', options: ['gold', 'iron', 'copper', 'steel'] },
      state: { type: 'string', default: 'closed', options: ['closed', 'open'] },
    },
    render(p = {}) {
      const w = resolveRamp(p.wood || 'wood');
      const b = resolveRamp(p.band || 'gold');
      const g = resolveRamp('gold');
      const isOpen = p.state === 'open';
      const rows = isOpen
        ? [
            '................',
            '................',
            '...BWWWWWWWWB...',
            '..BWllllllllWB..',
            '..BWGGGGGGGGWB..',
            '..BGGGGhhGGGGB..',
            '..BWWWWWWWWWWB..',
            '..BWwwBllBwwWB..',
            '..BwwwBllBwwwB..',
            '..BWwwBBBBwwWB..',
            '..BwwwwwwwwwwB..',
            '..BddddddddddB..',
            '...BBBBBBBBBB...',
            '................',
            '................',
            '................',
          ]
        : [
            '................',
            '................',
            '................',
            '...BLLLLLLLLB...',
            '..BWllllllllWB..',
            '..BWwwBllBwwWB..',
            '..BWwwBhhBwwWB..',
            '..BBBBBBBBBBBB..',
            '..BWwwBllBwwWB..',
            '..BwwwBllBwwwB..',
            '..BdddBBBBdddB..',
            '..BddddddddddB..',
            '...BBBBBBBBBB...',
            '................',
            '................',
            '................',
          ];
      const map = {
        B: b[2], b: b[1], h: b[4],
        L: w[4], l: w[3], W: w[2], w: w[2], d: w[1],
        G: g[3],
      };
      const grid = new PixelGrid(16, 16);
      grid.blitRows(rows, map);
      // Warm rim highlights & shade right metal straps
      grid.set(3, isOpen ? 2 : 3, b[4]);
      grid.set(2, 7, b[3]);
      grid.set(13, 11, b[1]);
      grid.set(13, 10, b[1]);
      if (isOpen) {
        grid.set(6, 5, '#fff7c4');
        grid.set(8, 4, g[4]);
      } else {
        grid.set(7, 6, b[4]);
        grid.set(8, 6, b[3]);
        grid.set(7, 7, b[1]);
        grid.set(8, 7, b[1]);
      }
      addSelectiveOutline(grid);
      return { frames: [grid], fps: 1 };
    },
  },

  key: {
    category: 'icon',
    label: 'Ornate Key',
    size: [16, 16],
    animated: false,
    description: 'Skeleton key with hollow trefoil bow and notched teeth.',
    params: {
      material: { type: 'string', default: 'gold', options: ['gold', 'steel', 'iron', 'copper'] },
    },
    render(p = {}) {
      const m = resolveRamp(p.material || 'gold');
      const rows = [
        '................',
        '................',
        '................',
        '.....HHH........',
        '....HM..M.......',
        '...HM....D......',
        '...HM....D......',
        '....MD..DD......',
        '.....MDDD.......',
        '......MMD.......',
        '.......MMH......',
        '........MMH.....',
        '.........MMD....',
        '..........D.....',
        '................',
        '................',
      ];
      // Horizontal crisp key reads extraordinarily clearly at 1x
      const hRows = [
        '................',
        '................',
        '................',
        '................',
        '....HHH.........',
        '...HM..M........',
        '..HM...MMMMMMMM.',
        '..HM...MDMDMMDD.',
        '...MD..M..M..D..',
        '....DDD...D..D..',
        '................',
        '................',
        '................',
        '................',
        '................',
        '................',
      ];
      void rows;
      const map = { H: m[4], M: m[3], D: m[1] };
      const g = new PixelGrid(16, 16);
      g.blitRows(hRows, map);
      g.set(7, 6, m[4]); g.set(8, 6, m[4]); g.set(12, 6, m[4]);
      g.set(7, 7, m[2]); g.set(9, 7, m[2]); g.set(11, 7, m[2]);
      g.set(14, 6, m[2]);
      g.set(2, 6, m[4]);
      addSelectiveOutline(g);
      return { frames: [g], fps: 1 };
    },
  },

  scroll: {
    category: 'icon',
    label: 'Scroll',
    size: [16, 16],
    animated: false,
    description: 'Rolled parchment scroll tied with a crimson wax seal ribbon.',
    params: {
      ribbon: { type: 'string', default: 'cloth', options: ['cloth', 'liquid_blue', 'liquid_green', 'gold', 'gem_amethyst'] },
    },
    render(p = {}) {
      const b = resolveRamp('bone');
      const r = resolveRamp(p.ribbon || 'cloth');
      const rows = [
        '................',
        '................',
        '................',
        '....HHHHHLL.....',
        '...HLLLLLMMB....',
        '...LMMMMMMMB....',
        '...LMMRRMMMB....',
        '...LMMRRMMMB....',
        '...LMMrRMMMB....',
        '...LMMMMMMMB....',
        '..BLLMMMMMMBB...',
        '..BLLLLMMBBB....',
        '...BBBBBBBB.....',
        '................',
        '................',
        '................',
      ];
      const map = { H: b[4], L: b[3], M: b[2], B: b[1], R: r[3], r: r[2] };
      const g = new PixelGrid(16, 16);
      g.blitRows(rows, map);
      // Writing line accents
      g.set(4, 5, b[1]); g.set(5, 5, b[1]); g.set(9, 5, b[1]);
      g.set(4, 9, b[1]); g.set(8, 9, b[1]); g.set(9, 9, b[1]);
      g.set(6, 6, r[4]);
      g.set(7, 8, r[1]);
      addSelectiveOutline(g);
      return { frames: [g], fps: 1 };
    },
  },

  book: {
    category: 'icon',
    label: 'Grimoire Book',
    size: [16, 16],
    animated: false,
    description: 'Leather-bound tome with cream page edges, gold clasp, and corner studs.',
    params: {
      cover: { type: 'string', default: 'liquid_blue', options: ['liquid_blue', 'cloth', 'foliage', 'gem_amethyst', 'leather'] },
      trim: { type: 'string', default: 'gold', options: ['gold', 'steel', 'copper'] },
    },
    render(p = {}) {
      const c = resolveRamp(p.cover || 'liquid_blue');
      const t = resolveRamp(p.trim || 'gold');
      const pg = resolveRamp('bone');
      const rows = [
        '................',
        '................',
        '....TCCCCCCCCT..',
        '...TLCCCCCCCCCT.',
        '...TLCCCTTTCCCT.',
        '...TLCCCTtTCCCT.',
        '...TLCCCCCCCCCT.',
        '...TLCCCCCCCCDT.',
        '...TLCCCCCCCCDT.',
        '...TLDCCCCCCDDT.',
        '...TDDDDDDDDDDT.',
        '...TPPPPPPPPPPT.',
        '...TppppppppppT.',
        '....TTTTTTTTTT..',
        '................',
        '................',
      ];
      const map = {
        T: t[2], t: t[4],
        L: c[3], C: c[2], D: c[1],
        P: pg[3], p: pg[2],
      };
      const g = new PixelGrid(16, 16);
      g.blitRows(rows, map);
      g.set(4, 2, t[4]); g.set(13, 2, t[3]);
      g.set(8, 4, t[4]); g.set(8, 5, t[3]); g.set(8, 6, t[1]);
      g.set(14, 10, t[1]); g.set(14, 11, t[1]); g.set(14, 12, t[1]);
      addSelectiveOutline(g);
      return { frames: [g], fps: 1 };
    },
  },

  bomb: {
    category: 'icon',
    label: 'Round Bomb',
    size: [16, 16],
    animated: true,
    description: 'Cast-iron sphere bomb with brass collar and animated sparking fuse.',
    params: {
      material: { type: 'string', default: 'iron', options: ['iron', 'steel', 'copper'] },
    },
    render(p = {}) {
      const m = resolveRamp(p.material || 'iron');
      const b = resolveRamp('gold');
      const f = resolveRamp('ember');
      const base = [
        '................',
        '................',
        '................',
        '.......BB.......',
        '......BBBB......',
        '.....MMLLMM.....',
        '....MHHLLMMM....',
        '...MHHLMMMMMD...',
        '...MLLMMMMMMD...',
        '...MMMMMMMMDD...',
        '...MMMMMMMMDD...',
        '....MMMMMMDD....',
        '.....DDDDDD.....',
        '................',
        '................',
        '................',
      ];
      const map = { H: m[4], L: m[3], M: m[2], D: m[1], B: b[2] };
      const mk = (frame) => {
        const g = new PixelGrid(16, 16);
        g.blitRows(base, map);
        g.set(7, 3, b[3]); g.set(8, 4, b[1]);
        // Curved fuse
        g.set(8, 2, '#9c7858');
        g.set(9, 2, '#b8946e');
        if (frame % 2 === 0) {
          g.set(10, 2, f[3]);
          g.set(11, 2, f[4]);
          g.set(10, 1, f[2]);
        } else {
          g.set(10, 2, f[4]);
          g.set(11, 1, f[4]);
          g.set(12, 2, f[3]);
          g.set(10, 3, f[2]);
        }
        g.set(5, 6, '#eef2fa');
        addSelectiveOutline(g);
        return g;
      };
      return { frames: [mk(0), mk(1)], fps: 6 };
    },
  },

  lantern: {
    category: 'icon',
    label: 'Brass Lantern',
    size: [16, 16],
    animated: true,
    description: 'Handheld brass oil lantern with softly pulsing warm amber flame.',
    params: {
      frame: { type: 'string', default: 'gold', options: ['gold', 'iron', 'copper'] },
      glow: { type: 'string', default: 'ember', options: ['ember', 'liquid_blue', 'liquid_green', 'gem_amethyst'] },
    },
    render(p = {}) {
      const m = resolveRamp(p.frame || 'gold');
      const e = resolveRamp(p.glow || 'ember');
      const mk = (fIdx) => {
        const g = new PixelGrid(16, 16);
        const rows = [
          '................',
          '......MMMM......',
          '.....M....M.....',
          '....MMMMMMMM....',
          '.....MMMMMM.....',
          '....MFFFFFFM....',
          '....MFEEEEFM....',
          '....MFEEEEFM....',
          '....MFEeeEFM....',
          '....MFFFFFFM....',
          '....MMMMMMMM....',
          '.....DDDDDD.....',
          '................',
          '................',
          '................',
          '................',
        ];
        const map = {
          M: m[2], D: m[1],
          F: fIdx === 0 ? e[2] : e[3],
          E: fIdx === 0 ? e[3] : e[4],
          e: e[4],
        };
        g.blitRows(rows, map);
        // Handle shine & rim bevels
        g.set(6, 1, m[3]); g.set(7, 1, m[4]);
        g.set(4, 3, m[3]); g.set(5, 3, m[4]); g.set(11, 3, m[1]);
        g.set(4, 10, m[3]); g.set(11, 10, m[1]);
        g.set(7, 7, '#fffbe0');
        if (fIdx === 1) {
          g.set(7, 6, '#fffbe0');
          g.set(8, 7, e[4]);
        }
        addSelectiveOutline(g);
        paintGlowHalo(g, 7.5, 7.5, 5.2, 5.2, e[3], fIdx === 0 ? 0.16 : 0.24);
        return g;
      };
      return { frames: [mk(0), mk(1)], fps: 4 };
    },
  },

  torch: {
    category: 'icon',
    label: 'Hand Torch',
    size: [16, 16],
    animated: true,
    description: 'Wooden adventure torch with iron collar and animated flickering flame.',
    params: {
      wood: { type: 'string', default: 'wood', options: ['wood', 'dark_wood'] },
      flame: { type: 'string', default: 'ember', options: ['ember', 'liquid_blue', 'liquid_green', 'gem_amethyst'] },
    },
    render(p = {}) {
      const w = resolveRamp(p.wood || 'wood');
      const m = resolveRamp('iron');
      const e = resolveRamp(p.flame || 'ember');
      const flameShapes = [
        [
          '.......e........',
          '......eee.......',
          '.....eEEEe......',
          '.....eEhhE......',
          '......EEEE......',
        ],
        [
          '........e.......',
          '......eeE.......',
          '.....eEhhE......',
          '.....EEhEE......',
          '......EEEE......',
        ],
        [
          '......e.........',
          '......eEe.......',
          '.....eEEhE......',
          '.....eEhhE......',
          '......EEEE......',
        ],
      ];
      const frames = flameShapes.map((fl, i) => {
        const g = new PixelGrid(16, 16);
        g.blitRows(fl, { e: e[2], E: e[3], h: e[4] }, 0, 1);
        g.blitRows(
          [
            '.....MMMMMM.....',
            '......WWWW......',
            '......WWwD......',
            '......WWwD......',
            '......WWwD......',
            '......WWwD......',
            '......WwwD......',
            '.......DD.......',
          ],
          { M: m[2], W: w[3], w: w[2], D: w[1] },
          0,
          6
        );
        g.set(5, 6, m[3]); g.set(10, 6, m[1]);
        addSelectiveOutline(g);
        paintGlowHalo(g, 7.5, 4.2, 5.2, 4.5, e[3], i === 1 ? 0.24 : 0.16);
        return g;
      });
      return { frames, fps: 7 };
    },
  },

  star: {
    category: 'icon',
    label: 'Star',
    size: [16, 16],
    animated: true,
    description: 'Plump golden achievement star with beveled facets and twinkle.',
    params: {
      material: { type: 'string', default: 'gold', options: ['gold', 'gem_sapphire', 'gem_ruby', 'steel'] },
    },
    render(p = {}) {
      const m = resolveRamp(p.material || 'gold');
      const rows = [
        '................',
        '................',
        '.......HH.......',
        '.......HL.......',
        '......HLLM......',
        '..HHHHLLMMMMMM..',
        '...LLHHMMMMDD...',
        '....LLMMMMDD....',
        '.....LMMMMD.....',
        '....LMMDDMMD....',
        '....LMDDDDMD....',
        '...LMDD..DDMD...',
        '...DD......DD...',
        '................',
        '................',
        '................',
      ];
      const map = { H: m[4], L: m[3], M: m[2], D: m[1] };
      const f0 = new PixelGrid(16, 16);
      f0.blitRows(rows, map);
      f0.set(7, 2, '#fffdf0');
      f0.set(4, 5, '#fffdf0');
      addSelectiveOutline(f0);
      const f1 = f0.clone();
      f1.set(7, 5, '#fffdf0');
      f1.set(8, 5, m[4]);
      f1.set(7, 6, m[4]);
      return { frames: [f0, f0, f1, f0], fps: 5 };
    },
  },

  arrow: {
    category: 'icon',
    label: 'Arrow',
    size: [16, 16],
    animated: false,
    description: 'Fletched archer arrow pointing diagonally with steel broadhead.',
    params: {
      tip: { type: 'string', default: 'steel', options: ['steel', 'gold', 'iron', 'ember'] },
      fletch: { type: 'string', default: 'cloth', options: ['cloth', 'liquid_blue', 'foliage', 'bone'] },
    },
    render(p = {}) {
      const t = resolveRamp(p.tip || 'steel');
      const w = resolveRamp('wood');
      const f = resolveRamp(p.fletch || 'cloth');
      const rows = [
        '................',
        '................',
        '..........HHH...',
        '...........HTH..',
        '..........HTTM..',
        '.........w..TM..',
        '........w...M...',
        '.......w........',
        '......w.........',
        '..ff.w..........',
        '..FFw...........',
        '...fF...........',
        '..ffFF..........',
        '................',
        '................',
        '................',
      ];
      const map = { H: t[4], T: t[3], M: t[1], w: w[2], f: f[2], F: f[3] };
      const g = new PixelGrid(16, 16);
      g.blitRows(rows, map);
      // Clean solid shaft
      g.drawLine(4, 11, 10, 5, w[2], true);
      g.set(10, 4, t[3]); g.set(11, 4, t[2]); g.set(11, 5, t[1]);
      g.set(9, 6, w[3]); g.set(6, 9, w[3]);
      g.set(3, 12, f[1]); g.set(2, 10, f[4]);
      addSelectiveOutline(g);
      return { frames: [g], fps: 1 };
    },
  },

  ring: {
    category: 'icon',
    label: 'Signet Ring',
    size: [16, 16],
    animated: false,
    description: 'Precious band set with a glowing solitaire gemstone.',
    params: {
      band: { type: 'string', default: 'gold', options: ['gold', 'steel', 'copper'] },
      gem: { type: 'string', default: 'gem_emerald', options: ['gem_emerald', 'gem_ruby', 'gem_sapphire', 'gem_amethyst'] },
    },
    render(p = {}) {
      const b = resolveRamp(p.band || 'gold');
      const j = resolveRamp(p.gem || 'gem_emerald');
      const rows = [
        '................',
        '................',
        '................',
        '......JHH.......',
        '.....JjjjJ......',
        '....BBLjLBB.....',
        '...BL.....LB....',
        '...B.......D....',
        '...B.......D....',
        '...B.......D....',
        '....B.....D.....',
        '.....BBDDD......',
        '................',
        '................',
        '................',
        '................',
      ];
      const map = { H: j[4], J: j[3], j: j[2], L: b[4], B: b[3], D: b[1] };
      const g = new PixelGrid(16, 16);
      g.blitRows(rows, map);
      g.set(6, 3, '#f7fff8');
      g.set(5, 5, b[4]);
      g.set(11, 6, b[2]);
      g.set(4, 10, b[2]);
      addSelectiveOutline(g);
      return { frames: [g], fps: 1 };
    },
  },

  boots: {
    category: 'icon',
    label: 'Travel Boots',
    size: [16, 16],
    animated: false,
    description: 'Sturdy cuffed leather adventure boots with brass buckle.',
    params: {
      material: { type: 'string', default: 'leather', options: ['leather', 'iron', 'cloth', 'dark_wood'] },
      cuff: { type: 'string', default: 'bone', options: ['bone', 'leather', 'gold', 'steel'] },
    },
    render(p = {}) {
      const m = resolveRamp(p.material || 'leather');
      const c = resolveRamp(p.cuff || 'bone');
      const gld = resolveRamp('gold');
      const rows = [
        '................',
        '................',
        '................',
        '.....CCCCCC.....',
        '.....CLCCCD.....',
        '.....MMMMMD.....',
        '.....MMBGMD.....',
        '.....MMMMMD.....',
        '.....MMMMMD.....',
        '....LMMMMMMD....',
        '...LMMMMMMMMD...',
        '...MMMMMMMDDD...',
        '...DDDDDDDDDD...',
        '................',
        '................',
        '................',
      ];
      const map = { C: c[3], L: m[3], M: m[2], D: m[1], B: gld[3], G: gld[4] };
      const g = new PixelGrid(16, 16);
      g.blitRows(rows, map);
      g.set(5, 3, c[4]); g.set(10, 4, c[1]);
      g.set(4, 10, m[3]); g.set(5, 10, m[3]);
      g.set(7, 6, gld[4]);
      addSelectiveOutline(g);
      return { frames: [g], fps: 1 };
    },
  },

  helmet: {
    category: 'icon',
    label: 'Knight Helm',
    size: [16, 16],
    animated: false,
    description: 'Closed visor knight helm with curved steel dome and optional plume.',
    params: {
      material: { type: 'string', default: 'steel', options: ['steel', 'iron', 'gold', 'copper'] },
      plume: { type: 'string', default: 'cloth', options: ['cloth', 'liquid_blue', 'foliage', 'none'] },
    },
    render(p = {}) {
      const m = resolveRamp(p.material || 'steel');
      const pl = resolveRamp(p.plume === 'none' ? 'steel' : (p.plume || 'cloth'));
      const showPlume = p.plume !== 'none';
      const rows = [
        '................',
        '................',
        '.......PPP......',
        '.....HHLLPPP....',
        '....HLLMMMMD....',
        '...HLMMMMMMDD...',
        '...HLMMMMMMDD...',
        '...MLDDDDDDMD...',
        '...MLDD..DDMD...',
        '...MMMMMMMMDD...',
        '....MMDDDDDD....',
        '....MM.DD.DD....',
        '.....DD..DD.....',
        '................',
        '................',
        '................',
      ];
      const map = {
        H: m[4], L: m[3], M: m[2], D: m[1],
        P: showPlume ? pl[3] : m[3],
      };
      const g = new PixelGrid(16, 16);
      g.blitRows(rows, map);
      if (showPlume) {
        g.set(8, 2, pl[4]);
        g.set(11, 3, pl[2]);
        g.set(12, 4, pl[1]);
      }
      // Visor breathe slit highlights
      g.set(4, 9, m[3]); g.set(5, 9, m[3]);
      g.set(7, 7, '#1d1a26'); g.set(8, 7, '#1d1a26');
      g.set(6, 8, '#1d1a26'); g.set(9, 8, '#1d1a26');
      addSelectiveOutline(g);
      return { frames: [g], fps: 1 };
    },
  },

  // ─────────────────────────────── PROPS (15) ───────────────────────────────

  campfire: {
    category: 'prop',
    label: 'Campfire',
    size: [24, 24],
    animated: true,
    description: 'Cozy animated 4-frame stone-ring campfire with crossed logs, embers, rising sparks, and warm bounce glow.',
    params: {
      flame: { type: 'string', default: 'ember', options: ['ember', 'liquid_blue', 'liquid_green', 'gem_amethyst'] },
    },
    render(p = {}) {
      const e = resolveRamp(p.flame || 'ember');
      const s = resolveRamp('stone');
      const w = resolveRamp('wood');
      const frames = [];

      const flameMasks = [
        [
          '.........ee.........',
          '........eEEe........',
          '.......eEEhEe.......',
          '......eEEhhhEe......',
          '......eEEhhhEe......',
          '.....eeEEhEhEEe.....',
          '......eEEEEEEEe.....',
        ],
        [
          '..........e.........',
          '........eeEe........',
          '.......eEEhEe.......',
          '......eEEhEhEe......',
          '.....eEEEhhhEe......',
          '.....eeEEhEhEEe.....',
          '......eEEEEEEEe.....',
        ],
        [
          '........e...........',
          '........eEEe........',
          '.......eEhEEe.......',
          '......eEEhhhEe......',
          '......eEEhEhEe......',
          '.....eeEEhhhEEe.....',
          '......eEEEEEEEe.....',
        ],
        [
          '.........ee.........',
          '.......eeEEe........',
          '.......eEEhEEe......',
          '......eEhhhEEe......',
          '......eEEhhhEe......',
          '.....eeEEhEhEEe.....',
          '......eEEEEEEEe.....',
        ],
      ];

      const sparks = [
        [[10, 4], [14, 6]],
        [[11, 3], [8, 5]],
        [[13, 3], [15, 7]],
        [[9, 4], [12, 2]],
      ];

      for (let i = 0; i < 4; i++) {
        const g = new PixelGrid(24, 24);
        // Stone ring base
        g.fillEllipse(11.5, 18, 7.2, 3.2, s[1]);
        g.fillEllipse(11.5, 17.5, 6.2, 2.5, '#3b2824'); // ash pit
        // Individual rounded river stones around pit
        const stones = [
          [5, 17, 2], [8, 19, 2], [11.5, 19.5, 2], [15, 19, 2], [18, 17, 2],
          [6.5, 15.5, 1.5], [16.5, 15.5, 1.5],
        ];
        for (const [sx, sy, sr] of stones) {
          g.fillCircle(sx, sy, sr, s[2]);
          g.set(Math.floor(sx - 0.5), Math.floor(sy - 0.5), s[3]);
          g.set(Math.ceil(sx + 0.5), Math.ceil(sy + 0.5), s[1]);
        }
        // Crossed timber logs
        g.drawLine(7, 17, 16, 13, w[2], false);
        g.drawLine(7, 16, 16, 12, w[3], false);
        g.drawLine(7, 13, 16, 17, w[1], false);
        g.drawLine(7, 12, 16, 16, w[2], false);
        // Glowing ember bed under flame
        g.fillEllipse(11.5, 14.5, 3.4, 1.5, e[1]);
        g.fillEllipse(11.5, 14.2, 2.2, 1.0, e[2]);
        g.set(10, 14, e[3]);
        g.set(13, 14, e[3]);
        g.set(11, 14, e[4]);
        // Warm bounce light onto front stones
        g.set(9, 18, mixHex(s[3], e[3], 0.45));
        g.set(12, 18, mixHex(s[3], e[3], 0.55));
        g.set(14, 18, mixHex(s[2], e[3], 0.35));

        // Animated flame tongues
        g.blitRows(flameMasks[i], { e: e[2], E: e[3], h: e[4] }, 2, 7);
        // Bright inner white-hot core
        g.set(11, 12, '#fff9d6');
        g.set(12, 12, '#fff9d6');
        g.set(11, 11, e[4]);

        // Selective outline on base silhouette BEFORE glow halo
        addSelectiveOutline(g);

        // Rising glowing ember sparks (semi-transparent warm glow so they shimmer cleanly)
        for (const [sx, sy] of sparks[i]) {
          g.set(sx, sy, e[4] + 'b0', true);
          if (sy + 1 < g.h && !g.isOpaque(sx, sy + 1)) {
            g.set(sx, sy + 1, e[3] + '60', true);
          }
        }
        paintGlowHalo(g, 11.5, 12.5, 9.2, 8.2, e[3], i % 2 === 0 ? 0.16 : 0.22);
        frames.push(g);
      }
      return { frames, fps: 7 };
    },
  },

  torch_wall: {
    category: 'prop',
    label: 'Wall Torch',
    size: [16, 20],
    animated: true,
    description: 'Mounted iron wall sconce with animated flame flicker and glow halo.',
    params: {
      flame: { type: 'string', default: 'ember', options: ['ember', 'liquid_blue', 'liquid_green', 'gem_amethyst'] },
    },
    render(p = {}) {
      const i = resolveRamp('iron');
      const w = resolveRamp('wood');
      const e = resolveRamp(p.flame || 'ember');
      const fl = [
        ['......e...', '.....eEe..', '....eEhhE.', '....eEEhE.', '.....EEE..'],
        ['.....e....', '....eEEe..', '....eEhEE.', '....EEhhE.', '.....EEE..'],
        ['.......e..', '.....eEE..', '....eEhhE.', '....eEhhE.', '.....EEE..'],
      ];
      return {
        frames: fl.map((mask, idx) => {
          const g = new PixelGrid(16, 20);
          // Backplate & bracket
          g.fillRect(6, 10, 4, 7, i[1]);
          g.fillRect(6, 10, 3, 2, i[3]);
          g.fillRect(7, 12, 2, 4, i[2]);
          // Torch stick + collar
          g.fillRect(6, 8, 4, 3, w[2]);
          g.set(6, 8, w[3]); g.set(9, 10, w[1]);
          g.fillRect(5, 7, 6, 2, i[2]);
          g.set(5, 7, i[3]); g.set(10, 8, i[1]);
          g.blitRows(mask, { e: e[2], E: e[3], h: e[4] }, 1, 2);
          g.set(7, 5, '#fffbe0');
          addSelectiveOutline(g);
          paintGlowHalo(g, 7.5, 5.5, 6.2, 5.5, e[3], idx === 1 ? 0.24 : 0.16);
          return g;
        }),
        fps: 7,
      };
    },
  },

  lantern_post: {
    category: 'prop',
    label: 'Lantern Post',
    size: [16, 28],
    animated: true,
    description: 'Tall wrought-iron street lantern post with hanging warm lantern.',
    params: {
      glow: { type: 'string', default: 'ember', options: ['ember', 'liquid_blue', 'liquid_green'] },
    },
    render(p = {}) {
      const m = resolveRamp('iron');
      const gld = resolveRamp('gold');
      const e = resolveRamp(p.glow || 'ember');
      const frames = [0, 1, 2].map((idx) => {
        const g = new PixelGrid(16, 28);
        // Stone/iron pedestal base
        g.fillRect(3, 23, 5, 3, m[1]);
        g.fillRect(4, 22, 3, 2, m[2]);
        g.set(4, 22, m[3]);
        // Vertical iron pole
        g.fillRect(5, 5, 2, 18, m[2]);
        g.fillRect(5, 5, 1, 17, m[3]);
        // Curved arm at top
        g.fillRect(5, 3, 7, 2, m[2]);
        g.fillRect(6, 3, 5, 1, m[3]);
        g.set(7, 5, m[1]); g.set(8, 4, m[2]);
        // Hanging lantern
        g.fillRect(11, 5, 1, 2, m[1]);
        g.fillRect(9, 7, 5, 1, gld[3]);
        g.fillRect(10, 8, 3, 4, idx === 1 ? e[4] : e[3]);
        g.set(10, 8, e[2]); g.set(12, 11, e[2]);
        g.set(11, 9, '#fffbe0');
        g.fillRect(9, 12, 5, 1, gld[2]);
        g.fillRect(10, 13, 3, 1, m[1]);
        addSelectiveOutline(g);
        paintGlowHalo(g, 11, 9.5, 4.4, 5.2, e[3], idx === 1 ? 0.28 : 0.19);
        return g;
      });
      return { frames, fps: 4 };
    },
  },

  flag: {
    category: 'prop',
    label: 'Banner Flag',
    size: [18, 24],
    animated: true,
    description: 'Tall wooden flagpole with animated rippling swallowtail pennant.',
    params: {
      color: { type: 'string', default: 'cloth', options: ['cloth', 'liquid_blue', 'foliage', 'gold', 'gem_amethyst'] },
    },
    render(p = {}) {
      const w = resolveRamp('wood');
      const f = resolveRamp(p.color || 'cloth');
      const gld = resolveRamp('gold');
      const waves = [
        [
          'fffffffff',
          'fFFFFFFF.',
          'fFFFFf...',
          'fFFFFFFF.',
          'fffffffff',
        ],
        [
          'fffff....',
          'fFFFFffff',
          'fFFFFFF..',
          'fFFFfffff',
          'fffff....',
        ],
        [
          '..fffffff',
          'ffFFFFFF.',
          'fFFFFf...',
          'ffFFFFFF.',
          '..fffffff',
        ],
      ];
      return {
        frames: waves.map((mask) => {
          const g = new PixelGrid(18, 24);
          // Pole + finial
          g.fillRect(4, 3, 2, 18, w[2]);
          g.fillRect(4, 3, 1, 18, w[3]);
          g.fillCircle(4.5, 2.5, 1.3, gld[3]);
          g.set(4, 2, gld[4]);
          // Base plinth
          g.fillRect(3, 20, 4, 2, w[1]);
          // Banner
          g.blitRows(mask, { f: f[2], F: f[3] }, 6, 4);
          addSelectiveOutline(g);
          return g;
        }),
        fps: 5,
      };
    },
  },

  signpost: {
    category: 'prop',
    label: 'Signpost',
    size: [20, 22],
    animated: false,
    description: 'Pointed wooden crossroads signpost with iron nails and carved edge.',
    params: {
      wood: { type: 'string', default: 'wood', options: ['wood', 'dark_wood', 'leather'] },
    },
    render(p = {}) {
      const w = resolveRamp(p.wood || 'wood');
      const i = resolveRamp('iron');
      const g = new PixelGrid(20, 22);
      // Post
      g.fillRect(8, 3, 3, 16, w[2]);
      g.fillRect(8, 3, 1, 15, w[3]);
      g.fillRect(10, 4, 1, 15, w[1]);
      // Signboard pointing right
      g.fillRect(3, 6, 12, 6, w[2]);
      g.fillRect(3, 6, 12, 1, w[3]);
      g.fillRect(3, 11, 12, 1, w[1]);
      g.fillPoly([[15, 6], [17, 9], [15, 12]], w[2]);
      g.set(15, 7, w[3]); g.set(16, 8, w[3]); g.set(15, 11, w[1]);
      // Text carving hint lines & nail
      g.fillRect(5, 8, 7, 1, w[1]);
      g.fillRect(5, 10, 5, 1, w[1]);
      g.set(9, 7, i[3]); g.set(9, 10, i[2]);
      // Base mound
      g.fillEllipse(9.5, 19, 3.5, 1.2, resolveRamp('foliage')[2]);
      addSelectiveOutline(g);
      return { frames: [g], fps: 1 };
    },
  },

  crate: {
    category: 'prop',
    label: 'Wood Crate',
    size: [18, 18],
    animated: false,
    description: 'Braced cargo crate with diagonal crossbar and top-left rim bevel.',
    params: {
      wood: { type: 'string', default: 'wood', options: ['wood', 'dark_wood', 'leather'] },
    },
    render(p = {}) {
      const w = resolveRamp(p.wood || 'wood');
      const i = resolveRamp('iron');
      const g = new PixelGrid(18, 18);
      g.fillRect(2, 2, 14, 14, w[2]);
      // Inner recessed panel
      g.fillRect(4, 4, 10, 10, w[1]);
      // Diagonal brace
      g.drawLine(4, 12, 12, 4, w[3], false);
      g.drawLine(4, 13, 13, 4, w[2], false);
      g.drawLine(5, 13, 13, 5, w[1], false);
      // Outer plank frame bevel
      g.fillRect(2, 2, 14, 2, w[3]);
      g.fillRect(2, 2, 2, 14, w[3]);
      g.fillRect(2, 14, 14, 2, w[1]);
      g.fillRect(14, 2, 2, 14, w[1]);
      g.set(2, 2, w[4]); g.set(3, 2, w[4]); g.set(2, 3, w[4]);
      // Iron corner nails
      g.set(3, 3, i[3]); g.set(14, 3, i[2]);
      g.set(3, 14, i[2]); g.set(14, 14, i[1]);
      addSelectiveOutline(g);
      return { frames: [g], fps: 1 };
    },
  },

  barrel: {
    category: 'prop',
    label: 'Oak Barrel',
    size: [18, 20],
    animated: false,
    description: 'Bulged wooden barrel bound with twin riveted iron hoops.',
    params: {
      wood: { type: 'string', default: 'wood', options: ['wood', 'dark_wood'] },
      hoop: { type: 'string', default: 'iron', options: ['iron', 'gold', 'copper', 'steel'] },
    },
    render(p = {}) {
      const w = resolveRamp(p.wood || 'wood');
      const m = resolveRamp(p.hoop || 'iron');
      const g = new PixelGrid(18, 20);
      // Oval wooden body
      g.fillEllipse(8.5, 10.5, 6.2, 6.8, w[2]);
      // Vertical staves shading
      g.fillRect(4, 6, 2, 9, w[3]);
      g.fillRect(11, 6, 3, 9, w[1]);
      g.fillRect(7, 5, 1, 11, w[1]);
      g.fillRect(10, 5, 1, 11, w[1]);
      // Flat top lid
      g.fillEllipse(8.5, 4.5, 5.1, 2.1, w[3]);
      g.fillEllipse(8.5, 4.6, 4.0, 1.3, w[2]);
      g.set(7, 4, w[4]); g.set(8, 4, w[4]);
      // Iron hoops
      g.fillRect(3, 7, 12, 2, m[2]);
      g.fillRect(4, 7, 5, 1, m[3]);
      g.fillRect(11, 8, 4, 1, m[1]);
      g.fillRect(3, 13, 12, 2, m[2]);
      g.fillRect(4, 13, 5, 1, m[3]);
      g.fillRect(11, 14, 4, 1, m[1]);
      addSelectiveOutline(g);
      return { frames: [g], fps: 1 };
    },
  },

  bush: {
    category: 'prop',
    label: 'Meadow Bush',
    size: [20, 16],
    animated: false,
    description: 'Clustered leaf canopy bush with sunlit crown and optional berries or blossoms.',
    params: {
      variant: { type: 'string', default: 'berries', options: ['plain', 'berries', 'flowers'] },
      foliage: { type: 'string', default: 'foliage', options: ['foliage', 'emerald'] },
    },
    render(p = {}) {
      const f = resolveRamp(p.foliage === 'emerald' ? 'gem_emerald' : 'foliage');
      const v = p.variant || 'berries';
      const g = new PixelGrid(20, 16);
      // Leaf clusters (shadow base -> mid -> sunlit top puffs)
      g.fillEllipse(9.5, 10, 7.2, 4.0, f[1]);
      g.fillCircle(6.5, 9, 3.6, f[2]);
      g.fillCircle(12.5, 9.2, 3.4, f[2]);
      g.fillCircle(9.5, 6.8, 3.8, f[2]);
      g.fillCircle(6.2, 7.6, 2.3, f[3]);
      g.fillCircle(9.2, 5.4, 2.5, f[3]);
      g.fillCircle(12.2, 7.5, 1.8, f[3]);
      // Highlight leaf tops
      g.set(8, 3, f[4]); g.set(9, 3, f[4]);
      g.set(5, 6, f[4]); g.set(6, 6, f[4]);
      g.set(11, 6, f[4]);
      // Trim shadow right bottom
      g.fillRect(10, 11, 6, 2, f[1]);
      if (v === 'berries') {
        const red = resolveRamp('liquid_red');
        [[6, 9], [11, 8], [13, 10]].forEach(([x, y]) => {
          g.set(x, y, red[2]);
          g.set(x, y - 1 >= 0 ? y - 1 : y, red[4]);
        });
        g.set(8, 10, red[3]);
      } else if (v === 'flowers') {
        [[6, 8], [10, 6], [13, 9]].forEach(([x, y]) => {
          g.set(x, y, '#ffe57f');
          g.set(x - 1, y, '#fff6eb');
          g.set(x + 1, y, '#f5a3b0');
          g.set(x, y - 1, '#fff6eb');
        });
      }
      addSelectiveOutline(g);
      return { frames: [g], fps: 1 };
    },
  },

  tree_stump: {
    category: 'prop',
    label: 'Tree Stump',
    size: [20, 16],
    animated: false,
    description: 'Cut forest stump showing pale heartwood growth rings and mossy roots.',
    params: {
      wood: { type: 'string', default: 'wood', options: ['wood', 'dark_wood'] },
    },
    render(p = {}) {
      const w = resolveRamp(p.wood || 'wood');
      const f = resolveRamp('foliage');
      const b = resolveRamp('bone');
      const g = new PixelGrid(20, 16);
      // Roots & bark trunk
      g.fillEllipse(9.5, 11, 6.8, 2.8, w[1]);
      g.fillRect(5, 6, 10, 6, w[2]);
      g.fillRect(5, 6, 3, 6, w[3]);
      g.fillRect(12, 6, 3, 6, w[1]);
      g.fillRect(8, 7, 1, 5, w[1]);
      // Top cut rings
      g.fillEllipse(9.5, 5.5, 5.2, 2.2, b[3]);
      g.fillEllipse(9.5, 5.5, 3.6, 1.4, b[2]);
      g.fillEllipse(9.5, 5.5, 1.6, 0.7, b[3]);
      g.set(9, 5, w[2]);
      // Moss tuft at base
      g.set(4, 12, f[2]); g.set(5, 12, f[3]); g.set(5, 11, f[3]);
      g.set(14, 12, f[2]); g.set(15, 12, f[1]);
      addSelectiveOutline(g);
      return { frames: [g], fps: 1 };
    },
  },

  rock: {
    category: 'prop',
    label: 'Boulder / Ore',
    size: [18, 16],
    animated: false,
    description: 'Chiseled boulder with optional embedded gold, iron, or glowing crystal ore veins.',
    params: {
      variant: { type: 'string', default: 'ore_crystal', options: ['stone', 'ore_gold', 'ore_iron', 'ore_crystal'] },
    },
    render(p = {}) {
      const s = resolveRamp('stone');
      const v = p.variant || 'ore_crystal';
      const g = new PixelGrid(18, 16);
      g.fillPoly([[3, 12], [2, 8], [6, 4], [11, 3], [15, 7], [15, 12]], s[2]);
      // Facet planes (lit top-left, cool shaded bottom-right)
      g.fillPoly([[2, 8], [6, 4], [11, 3], [9, 7], [5, 9]], s[3]);
      g.fillPoly([[9, 7], [15, 7], [15, 12], [8, 12]], s[1]);
      g.set(6, 4, s[4]); g.set(7, 4, s[4]); g.set(8, 3, s[4]);
      if (v === 'ore_gold') {
        const o = resolveRamp('gold');
        [[5, 7], [6, 7], [5, 8], [10, 6], [11, 6], [10, 10], [11, 10]].forEach(([x, y], i) => g.set(x, y, i % 3 === 0 ? o[4] : o[3]));
      } else if (v === 'ore_iron') {
        const o = resolveRamp('copper');
        [[5, 7], [6, 8], [10, 6], [11, 7], [9, 10]].forEach(([x, y], i) => g.set(x, y, i % 2 === 0 ? o[3] : o[2]));
      } else if (v === 'ore_crystal') {
        const o = resolveRamp('gem_sapphire');
        g.fillPoly([[10, 2], [12, 2], [13, 6], [9, 6]], o[2]);
        g.set(10, 2, o[4]); g.set(11, 3, o[3]); g.set(10, 4, o[3]); g.set(12, 5, o[1]);
        g.fillPoly([[5, 6], [7, 5], [7, 8], [5, 8]], o[3]);
        g.set(5, 6, o[4]);
      }
      addSelectiveOutline(g);
      return { frames: [g], fps: 1 };
    },
  },

  fence: {
    category: 'prop',
    label: 'Wooden Fence',
    size: [20, 16],
    animated: false,
    description: 'Tileable pastoral twin-post split-rail wooden fence.',
    params: {
      wood: { type: 'string', default: 'wood', options: ['wood', 'dark_wood'] },
    },
    render(p = {}) {
      const w = resolveRamp(p.wood || 'wood');
      const g = new PixelGrid(20, 16);
      // Rails
      g.fillRect(2, 6, 16, 2, w[2]);
      g.fillRect(2, 6, 16, 1, w[3]);
      g.fillRect(2, 10, 16, 2, w[2]);
      g.fillRect(2, 10, 16, 1, w[3]);
      // Posts
      for (const px of [4, 13]) {
        g.fillRect(px, 3, 3, 11, w[2]);
        g.fillRect(px, 3, 1, 10, w[3]);
        g.fillRect(px + 2, 4, 1, 10, w[1]);
        g.set(px, 3, w[4]); g.set(px + 1, 3, w[3]);
      }
      addSelectiveOutline(g);
      return { frames: [g], fps: 1 };
    },
  },

  well: {
    category: 'prop',
    label: 'Stone Well',
    size: [24, 24],
    animated: false,
    description: 'Roofed village stone well with wooden bucket crank and deep water.',
    params: {
      roof: { type: 'string', default: 'slate', options: ['slate', 'cloth', 'wood', 'copper'] },
    },
    render(p = {}) {
      const s = resolveRamp('stone');
      const w = resolveRamp('wood');
      const r = resolveRamp(p.roof || 'slate');
      const wa = resolveRamp('water');
      const g = new PixelGrid(24, 24);
      // Support posts
      g.fillRect(5, 7, 2, 9, w[2]);
      g.fillRect(17, 7, 2, 9, w[1]);
      // Stone well ring
      g.fillRect(4, 14, 16, 7, s[2]);
      g.fillRect(4, 14, 5, 7, s[3]);
      g.fillRect(15, 14, 5, 7, s[1]);
      // Stone brick mortar lines
      g.fillRect(4, 17, 16, 1, s[1]);
      g.set(9, 15, s[1]); g.set(14, 15, s[1]);
      g.set(7, 19, s[1]); g.set(12, 19, s[1]);
      // Water pool inside rim
      g.fillEllipse(11.5, 14, 6.2, 1.8, wa[1]);
      g.fillEllipse(11.5, 14, 4.6, 1.1, wa[2]);
      g.set(9, 14, wa[3]); g.set(10, 14, wa[4]);
      // Rope & spool
      g.fillRect(6, 9, 12, 1, w[3]);
      g.fillRect(11, 10, 1, 4, resolveRamp('bone')[2]);
      // Pitched shingle roof
      g.fillPoly([[2, 9], [11.5, 2], [21, 9]], r[2]);
      g.fillPoly([[2, 9], [11.5, 2], [11.5, 9]], r[3]);
      g.fillRect(2, 8, 19, 1, r[1]);
      g.set(11, 2, r[4]); g.set(10, 3, r[4]);
      // Shingle dashes
      g.set(6, 7, r[2]); g.set(8, 6, r[2]);
      g.set(14, 6, r[1]); g.set(16, 7, r[1]);
      addSelectiveOutline(g);
      return { frames: [g], fps: 1 };
    },
  },

  anvil: {
    category: 'prop',
    label: 'Smithy Anvil',
    size: [20, 16],
    animated: false,
    description: 'Heavy forged blacksmith anvil with tapered horn and wide top face.',
    params: {
      material: { type: 'string', default: 'iron', options: ['iron', 'steel', 'copper'] },
    },
    render(p = {}) {
      const m = resolveRamp(p.material || 'iron');
      const g = new PixelGrid(20, 16);
      // Horn & flat working face
      g.fillPoly([[2, 6], [6, 5], [16, 5], [16, 8], [6, 8]], m[2]);
      g.fillRect(6, 5, 10, 1, m[4]);
      g.fillRect(5, 6, 11, 1, m[3]);
      g.set(2, 6, m[3]); g.set(3, 6, m[3]);
      // Waist & flared foot
      g.fillRect(8, 8, 5, 3, m[1]);
      g.fillRect(8, 8, 2, 3, m[2]);
      g.fillRect(5, 11, 11, 2, m[2]);
      g.fillRect(5, 11, 11, 1, m[3]);
      g.fillRect(12, 12, 4, 1, m[1]);
      addSelectiveOutline(g);
      return { frames: [g], fps: 1 };
    },
  },

  workbench: {
    category: 'prop',
    label: 'Workbench',
    size: [24, 20],
    animated: false,
    description: 'Sturdy timber crafting table topped with a parchment blueprint and hammer.',
    params: {
      wood: { type: 'string', default: 'wood', options: ['wood', 'dark_wood'] },
    },
    render(p = {}) {
      const w = resolveRamp(p.wood || 'wood');
      const pg = resolveRamp('bone');
      const m = resolveRamp('steel');
      const g = new PixelGrid(24, 20);
      // Legs & cross brace
      g.fillRect(3, 10, 3, 7, w[2]);
      g.fillRect(18, 10, 3, 7, w[1]);
      g.fillRect(5, 14, 14, 2, w[1]);
      // Thick tabletop
      g.fillRect(2, 6, 20, 4, w[3]);
      g.fillRect(2, 9, 20, 2, w[1]);
      g.fillRect(2, 6, 20, 1, w[4]);
      // Blueprint sheet on left
      g.fillRect(4, 5, 7, 3, pg[3]);
      g.set(5, 6, '#4b8db8'); g.set(6, 6, '#4b8db8'); g.set(8, 6, '#4b8db8');
      // Hammer resting on right
      g.drawLine(14, 7, 18, 4, w[2], false);
      g.fillRect(17, 3, 3, 2, m[3]);
      g.set(17, 3, m[4]); g.set(19, 4, m[1]);
      addSelectiveOutline(g);
      return { frames: [g], fps: 1 };
    },
  },

  door: {
    category: 'prop',
    label: 'Arched Door',
    size: [20, 24],
    animated: false,
    description: 'Stone-framed arched cottage door with iron hinges, brass handle, and open state.',
    params: {
      wood: { type: 'string', default: 'wood', options: ['wood', 'dark_wood', 'cloth'] },
      state: { type: 'string', default: 'closed', options: ['closed', 'open'] },
    },
    render(p = {}) {
      const s = resolveRamp('stone');
      const w = resolveRamp(p.wood || 'wood');
      const m = resolveRamp('gold');
      const isOpen = p.state === 'open';
      const g = new PixelGrid(20, 24);
      // Stone arch frame
      g.fillEllipse(9.5, 8.5, 7.2, 6.2, s[2]);
      g.fillRect(2, 8, 16, 13, s[2]);
      g.fillRect(2, 8, 2, 13, s[3]);
      g.fillRect(16, 8, 2, 13, s[1]);
      // Dark interior threshold if open
      g.fillEllipse(9.5, 9, 5.2, 4.5, isOpen ? '#1c1826' : w[2]);
      g.fillRect(4, 9, 12, 12, isOpen ? '#1c1826' : w[2]);
      if (!isOpen) {
        g.fillRect(7, 5, 1, 16, w[1]);
        g.fillRect(11, 5, 1, 16, w[1]);
        g.fillRect(4, 9, 2, 12, w[3]);
        g.fillRect(14, 9, 2, 12, w[1]);
        // Iron hinges & gold knob
        g.fillRect(4, 11, 3, 1, s[1]);
        g.fillRect(4, 17, 3, 1, s[1]);
        g.set(13, 14, m[4]); g.set(13, 15, m[2]);
      } else {
        // Swung door plank visible inside left jamb
        g.fillRect(4, 6, 3, 15, w[2]);
        g.fillRect(4, 6, 1, 15, w[3]);
        g.set(6, 14, m[3]);
      }
      // Stone keystone highlight
      g.set(9, 2, s[4]); g.set(10, 2, s[4]);
      addSelectiveOutline(g);
      return { frames: [g], fps: 1 };
    },
  },
};

export function listRecipes() {
  return Object.entries(RECIPES).map(([id, r]) => ({
    id,
    category: r.category,
    label: r.label,
    size: r.size,
    animated: Boolean(r.animated),
    description: r.description,
    params: r.params,
  }));
}

export function getRecipe(id) {
  return RECIPES[id] || null;
}

export function renderRecipe(id, params = {}, seed = 1337) {
  const recipe = RECIPES[id];
  if (!recipe) return null;
  const res = recipe.render(params, seed);
  return {
    id,
    category: recipe.category,
    label: recipe.label,
    frames: res.frames,
    fps: res.fps || 1,
    animated: res.frames.length > 1,
  };
}
