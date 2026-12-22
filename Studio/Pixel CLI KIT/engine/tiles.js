/**
 * Pixel2D v2 — Hand-crafted Autotile (16 cardinal / 47 blob), variant tiles,
 * decal generator, and seamless 3×3 map preview composer.
 * Zero random speckle — uses structured cluster motifs inspired by Stardew / Sea of Stars.
 * Pure portable ESM module (zero dependencies).
 */

import { PixelGrid, createRng, hash2D } from './grid.js';

/**
 * Curated surface ramps: [edgeDark, shadow, base, highlight, rimOrAccent, underDark, underBase, underLight].
 */
export const SURFACES = {
  grass: {
    label: 'Meadow Grass',
    ramp: ['#1e382e', '#2d5e3f', '#4f9148', '#83c258', '#bce074'],
    under: ['#3b251e', '#633e2b', '#8f5e3e'],
    accent: '#fff0a6',
    flower: '#eb7d94',
  },
  dirt: {
    label: 'Packed Dirt',
    ramp: ['#2b1b19', '#573626', '#8c5c3b', '#ba8656', '#d9ad79'],
    under: ['#1f3028', '#33593f', '#548549'],
    accent: '#d9ad79',
    flower: '#a39f9a',
  },
  stone: {
    label: 'Flagstone',
    ramp: ['#1f2030', '#3d4157', '#676d85', '#9aa3b8', '#cbd3e0'],
    under: ['#181924', '#2a2d3d', '#404559'],
    accent: '#cbd3e0',
    flower: '#7e9e68',
  },
  cobble: {
    label: 'Cobblestone',
    ramp: ['#211f2e', '#403d54', '#6b677f', '#9b98ad', '#cccbd9'],
    under: ['#1a1724', '#2e2b3d', '#454159'],
    accent: '#e0d6c8',
    flower: '#789660',
  },
  brick: {
    label: 'Warm Brick',
    ramp: ['#2b171f', '#59292e', '#99473d', '#c76e50', '#e8a179'],
    under: ['#211319', '#382226', '#543536'],
    accent: '#ebd8c3',
    flower: '#c9a683',
  },
  water: {
    label: 'Shallow Water',
    ramp: ['#162e47', '#1e4e73', '#2e7da1', '#69bfd1', '#d9f7f2'],
    under: ['#614933', '#9c784c', '#cfa96e'],
    accent: '#f0fffc',
    flower: '#7ec9c7',
  },
  wood: {
    label: 'Wood Planks',
    ramp: ['#26161b', '#4d2d24', '#825036', '#b57b52', '#d9a777'],
    under: ['#170e12', '#2b1a18', '#422823'],
    accent: '#8a91a6',
    flower: '#5c3c2e',
  },
};

/**
 * Standard 47-tile blob bitmask map (bit weights: N=1, NE=2, E=4, SE=8, S=16, SW=32, W=64, NW=128).
 * Valid canonical masks after stripping orphan diagonal bits.
 */
export const BLOB_47_MASKS = [
  0, 1, 4, 5, 7, 16, 17, 20, 21, 23, 28, 29, 31, 64, 65, 68, 69, 71, 80, 81, 84, 85, 87, 92, 93, 95,
  112, 113, 116, 117, 119, 124, 125, 127, 193, 197, 199, 209, 213, 215, 221, 223, 241, 245, 247, 253, 255,
];

/**
 * Canonicalize an 8-bit neighbor mask by ignoring diagonals whose adjacent cardinals aren't present.
 */
export function canonicalMask47(raw) {
  const n = (raw & 1) !== 0;
  const e = (raw & 4) !== 0;
  const s = (raw & 16) !== 0;
  const w = (raw & 64) !== 0;
  let m = (n ? 1 : 0) | (e ? 4 : 0) | (s ? 16 : 0) | (w ? 64 : 0);
  if (n && e && (raw & 2)) m |= 2;
  if (s && e && (raw & 8)) m |= 8;
  if (s && w && (raw & 32)) m |= 32;
  if (n && w && (raw & 128)) m |= 128;
  return m;
}

/**
 * Draw hand-crafted base texture for a single 16×16 interior surface tile.
 */
function paintBaseTile(g, surface, ox, oy, size, variant = 0, seed = 1337) {
  const s = SURFACES[surface] || SURFACES.grass;
  const [dark, sh, base, hi, rim] = s.ramp;

  g.fillRect(ox, oy, size, size, base, true);

  if (surface === 'grass') {
    // Organic layered clover/turf clusters — never random single pixels
    const clusters = [
      [[2, 3], [3, 3], [4, 3], [3, 2]],
      [[10, 6], [11, 6], [12, 6], [11, 5]],
      [[5, 11], [6, 11], [7, 11], [6, 10]],
      [[12, 13], [13, 13], [14, 13]],
    ];
    for (let i = 0; i < clusters.length; i++) {
      const shiftX = (variant * 5 + i * 2) % size;
      const shiftY = (variant * 3 + i) % size;
      for (const [cx, cy] of clusters[i]) {
        const px = ox + ((cx + shiftX) % size);
        const py = oy + ((cy + shiftY) % size);
        g.set(px, py, i % 2 === 0 ? hi : sh);
      }
    }
    // Crisp sunlit grass blade pairs
    const blades = variant === 0 ? [[2, 4], [11, 11]] : variant === 1 ? [[8, 3], [4, 12]] : [[12, 4], [7, 8]];
    for (const [bx, by] of blades) {
      g.set(ox + bx, oy + by, rim);
      g.set(ox + bx, oy + ((by + 1) % size), hi);
      g.set(ox + ((bx + 1) % size), oy + ((by + 1) % size), sh);
    }
    // Rare tiny meadow blossom on variant 2
    if (variant === 2) {
      g.set(ox + 9, oy + 11, s.flower);
      g.set(ox + 10, oy + 10, '#fff7ed');
      g.set(ox + 10, oy + 11, s.accent);
      g.set(ox + 10, oy + 12, '#fff7ed');
      g.set(ox + 11, oy + 11, '#fff7ed');
    }
  } else if (surface === 'dirt') {
    // Soft compacted earth bands + rounded pebble clusters
    const patches = variant === 0 ? [[2, 3, 4, 2], [9, 9, 5, 2]] : variant === 1 ? [[5, 2, 5, 2], [2, 11, 4, 2]] : [[8, 4, 4, 2], [3, 8, 5, 2]];
    for (const [px, py, pw, ph] of patches) {
      g.fillRect(ox + px, oy + py, pw, ph, sh);
      g.fillRect(ox + px, oy + py, pw - 1, 1, hi);
    }
    const pebbles = [[4, 6], [12, 12], [11, 3]];
    const [px, py] = pebbles[variant % pebbles.length];
    g.fillRect(ox + px, oy + py, 2, 2, rim);
    g.set(ox + px + 1, oy + py + 1, sh);
    g.set(ox + px, oy + py + 1, base);
  } else if (surface === 'stone') {
    // Large dressed flagstones with crisp mortar seams & beveled top-left rims
    g.fillRect(ox, oy, size, size, sh, true);
    const stones =
      variant === 1
        ? [[0, 0, 10, 7], [11, 0, 5, 7], [0, 8, 5, 8], [6, 8, 10, 8]]
        : [[0, 0, 7, 7], [8, 0, 8, 7], [0, 8, 11, 8], [12, 8, 4, 8]];
    for (const [sx, sy, sw, shH] of stones) {
      g.fillRect(ox + sx, oy + sy, Math.max(1, sw - 1), Math.max(1, shH - 1), base);
      g.fillRect(ox + sx, oy + sy, Math.max(1, sw - 1), 1, hi);
      g.fillRect(ox + sx, oy + sy, 1, Math.max(1, shH - 1), hi);
      g.set(ox + sx, oy + sy, rim);
      if (sw > 4 && shH > 4) {
        g.set(ox + sx + sw - 2, oy + sy + shH - 2, sh);
      }
    }
    if (variant === 2) {
      // Subtle weathered crack line
      g.set(ox + 3, oy + 3, dark);
      g.set(ox + 4, oy + 4, sh);
      g.set(ox + 5, oy + 4, dark);
    }
  } else if (surface === 'cobble') {
    // Rounded interlocking cobbles with sunlit caps and cool indigo mortar
    g.fillRect(ox, oy, size, size, dark, true);
    const layout = [
      [1, 1, 6, 4], [8, 1, 7, 4],
      [0, 6, 4, 4], [5, 6, 6, 4], [12, 6, 4, 4],
      [1, 11, 7, 4], [9, 11, 6, 4],
    ];
    for (let i = 0; i < layout.length; i++) {
      const [cx, cy, cw, ch] = layout[i];
      const tone = (i + variant) % 3 === 0 ? sh : base;
      g.fillRoundRect(ox + cx, oy + cy, cw, ch, 1, tone);
      g.fillRect(ox + cx + 1, oy + cy, Math.max(1, cw - 2), 1, hi);
      if (i % 2 === 0) g.set(ox + cx + 1, oy + cy, rim);
    }
  } else if (surface === 'brick') {
    // Running-bond warm terracotta brick with crisp pale mortar
    g.fillRect(ox, oy, size, size, '#4f3530', true); // warm shadow mortar
    const rows = [
      [0, 1, 7, 6], [8, 1, 8, 6],
      [-4, 9, 8, 6], [5, 9, 7, 6], [13, 9, 7, 6],
    ];
    for (let i = 0; i < rows.length; i++) {
      const [bx, by, bw, bh] = rows[i];
      for (let dy = 0; dy < bh; dy++) {
        for (let dx = 0; dx < bw; dx++) {
          const px = bx + dx;
          if (px < 0 || px >= size) continue;
          const isTop = dy === 0;
          const isBot = dy === bh - 1;
          let col = (i + variant) % 4 === 0 ? sh : base;
          if (isTop) col = hi;
          else if (isBot) col = sh;
          if (isTop && (dx === 1 || dx === 2) && (i + variant) % 2 === 0) col = rim;
          g.set(ox + px, oy + by + dy, col);
        }
      }
    }
  } else if (surface === 'water') {
    // Clear shallow teal water with graceful horizontal wave crests
    g.fillRect(ox, oy, size, size, base, true);
    const waveOffset = variant * 5;
    for (let y = 0; y < size; y++) {
      for (let x = 0; x < size; x++) {
        const wv = Math.sin(((x + waveOffset) / size) * Math.PI * 2 + y * 0.55);
        if (y % 5 === 2 && wv > 0.35) g.set(ox + x, oy + y, hi);
        else if (y % 5 === 3 && wv < -0.55) g.set(ox + x, oy + y, sh);
      }
    }
    // Crisp specular crest streaks
    const sy = 3 + ((variant * 4) % 9);
    const sx = (variant * 6 + 2) % 10;
    g.fillRect(ox + sx, oy + sy, 4, 1, rim);
    g.fillRect(ox + ((sx + 8) % 12), oy + ((sy + 7) % 14), 3, 1, hi);
  } else if (surface === 'wood') {
    // Horizontal cabin floorboards with subtle grain & iron nail heads
    const plankH = 4;
    for (let r = 0; r < size / plankH; r++) {
      const py = oy + r * plankH;
      const jointX = (r * 6 + 5 + variant * 3) % size;
      g.fillRect(ox, py, size, plankH - 1, (r + variant) % 2 === 0 ? base : sh);
      g.fillRect(ox, py, size, 1, hi);
      g.fillRect(ox, py + plankH - 1, size, 1, dark);
      // Plank seam + nails
      g.fillRect(ox + jointX, py, 1, plankH, dark);
      g.set(ox + ((jointX + 1) % size), py + 1, s.accent);
      g.set(ox + ((jointX + size - 2) % size), py + 2, s.accent);
      // Short wood grain dash
      const gx = (jointX + 5) % (size - 4);
      g.fillRect(ox + gx, py + 2, 3, 1, (r + variant) % 2 === 0 ? sh : rim);
    }
  }
  void seed;
  void hash2D;
}

/**
 * Render one 16×16 autotile with neighbor bitmask (N=1, NE=2, E=4, SE=8, S=16, SW=32, W=64, NW=128).
 */
export function renderAutotileCell(surface, mask, size = 16, variant = 0, seed = 1337) {
  const s = SURFACES[surface] || SURFACES.grass;
  const [dark, sh, base, hi, rim] = s.ramp;
  const [uDark, uBase, uLight] = s.under;
  const g = new PixelGrid(size, size);

  const hasN = (mask & 1) !== 0;
  const hasNE = (mask & 2) !== 0;
  const hasE = (mask & 4) !== 0;
  const hasSE = (mask & 8) !== 0;
  const hasS = (mask & 16) !== 0;
  const hasSW = (mask & 32) !== 0;
  const hasW = (mask & 64) !== 0;
  const hasNW = (mask & 128) !== 0;

  // Underlayer (exposed earth / shore sand / recessed stone) around open edges
  g.fillRect(0, 0, size, size, uBase, true);
  // Subtle underlayer clusters
  for (let y = 0; y < size; y += 4) {
    for (let x = 0; x < size; x += 4) {
      if (hash2D(x, y, seed + mask) > 0.62) g.fillRect(x, y, 2, 1, uLight);
    }
  }

  // Paint the full interior tile onto a temp buffer so transitions read cleanly
  const top = new PixelGrid(size, size);
  paintBaseTile(top, surface, 0, 0, size, variant, seed);

  const padN = hasN ? 0 : 2;
  const padS = hasS ? 0 : 3;
  const padW = hasW ? 0 : 2;
  const padE = hasE ? 0 : 2;

  for (let y = 0; y < size; y++) {
    for (let x = 0; x < size; x++) {
      // Gentle organic edge modulation for natural terrains (avoids harsh sawtooth)
      const organic = surface === 'grass' || surface === 'dirt' || surface === 'water';
      const wobN = organic && !hasN ? ((x + variant) % 6 === 0 ? -1 : 0) : 0;
      const wobS = organic && !hasS ? ((x + variant * 2) % 5 === 0 ? 1 : 0) : 0;
      const wobW = organic && !hasW ? ((y + variant) % 6 === 0 ? -1 : 0) : 0;
      const wobE = organic && !hasE ? ((y + variant) % 6 === 2 ? 1 : 0) : 0;

      let inside =
        y >= padN + wobN &&
        y < size - padS + wobS &&
        x >= padW + wobW &&
        x < size - padE + wobE;

      // Round outer corners gracefully
      if (!hasN && !hasW && x < 4 && y < 4 && (3 - x) + (3 - y) >= 3) inside = false;
      if (!hasN && !hasE && x >= size - 4 && y < 4 && (x - (size - 4)) + (3 - y) >= 3) inside = false;
      if (!hasS && !hasW && x < 4 && y >= size - 4 && (3 - x) + (y - (size - 4)) >= 3) inside = false;
      if (!hasS && !hasE && x >= size - 4 && y >= size - 4 && (x - (size - 4)) + (y - (size - 4)) >= 3) inside = false;

      // Cut inner concave corners when diagonal neighbor is absent
      if (hasN && hasW && !hasNW && x < 3 && y < 3 && x + y < 3) inside = false;
      if (hasN && hasE && !hasNE && x >= size - 3 && y < 3 && (size - 1 - x) + y < 3) inside = false;
      if (hasS && hasW && !hasSW && x < 3 && y >= size - 3 && x + (size - 1 - y) < 3) inside = false;
      if (hasS && hasE && !hasSE && x >= size - 3 && y >= size - 3 && (size - 1 - x) + (size - 1 - y) < 3) inside = false;

      if (!inside) continue;

      let px = top.get(x, y);
      // Edge bevel & highlight / shadow rim framing
      const nearTop = y === padN + wobN && !hasN;
      const nearBot = y === size - padS + wobS - 1 && !hasS;
      const nearLeft = x === padW + wobW && !hasW;
      const nearRight = x === size - padE + wobE - 1 && !hasE;

      if (surface === 'water') {
        if (nearTop || nearBot || nearLeft || nearRight) px = rim; // bright shoreline foam!
        else if (y === padN + wobN + 1 && !hasN) px = hi;
      } else if (surface === 'grass') {
        if (nearTop || nearLeft) px = rim;
        else if (nearBot) px = sh;
        else if (nearRight) px = sh;
      } else {
        if (nearTop || nearLeft) px = hi;
        else if (nearBot || nearRight) px = sh;
        if ((nearTop && nearLeft) && !(hasN && hasW)) px = rim;
      }

      g.set(x, y, px, true);

      // Cast subtle drop lip below open bottom edge
      if (nearBot && y + 1 < size) {
        g.set(x, y + 1, surface === 'water' ? uLight : uDark, true);
      }
      if (nearTop && y - 1 >= 0 && surface !== 'water') {
        g.set(x, y - 1, dark, true);
      }
    }
  }
  void base;
  return g;
}

/**
 * Generate a charming 16×16 terrain decal sprite (grass tuft, pebbles, wildflower, crack, puddle).
 */
export function renderDecal(kind = 'wildflower', seed = 1337) {
  const g = new PixelGrid(16, 16);
  const rng = createRng(seed);
  void rng;
  if (kind === 'grass_tuft') {
    g.blitRows(
      [
        '................',
        '................',
        '................',
        '................',
        '................',
        '.......h...h....',
        '.....h.l.h.l....',
        '.....l.l.l.l....',
        '....dm.m.m.md...',
        '.....dmmmmmmd...',
        '......dddddd....',
        '................',
        '................',
        '................',
        '................',
        '................',
      ],
      { h: '#c4e679', l: '#83c258', m: '#4f9148', d: '#254a34' }
    );
  } else if (kind === 'pebbles') {
    g.fillRoundRect(4, 7, 5, 4, 1, '#767d96');
    g.fillRect(5, 7, 3, 1, '#c8d1de');
    g.fillRoundRect(10, 9, 3, 3, 1, '#5e647a');
    g.set(10, 9, '#b5bfd1');
    g.applyOutline('auto', { strength: 0.65 });
  } else if (kind === 'wildflower') {
    g.fillRect(7, 8, 1, 4, '#3c7a49');
    g.set(6, 10, '#69b359'); g.set(8, 11, '#4f9148');
    // Petals
    g.set(7, 5, '#fff5eb'); g.set(6, 6, '#f29eb0'); g.set(8, 6, '#f29eb0'); g.set(7, 7, '#fff5eb');
    g.set(7, 6, '#ffd257');
    g.set(11, 9, '#fff5eb'); g.set(10, 10, '#98d6e8'); g.set(12, 10, '#98d6e8'); g.set(11, 10, '#ffd257');
  } else if (kind === 'crack') {
    g.drawLine(4, 4, 8, 7, '#29293b', true);
    g.drawLine(8, 7, 7, 11, '#29293b', true);
    g.drawLine(8, 7, 12, 9, '#3e3f57', true);
    g.set(9, 6, '#9ca4b8');
  } else if (kind === 'puddle') {
    g.fillEllipse(7.5, 8.5, 5.2, 2.5, '#2b6b8f');
    g.fillEllipse(7.5, 8.3, 4.2, 1.8, '#4f9ec2');
    g.fillRect(5, 7, 3, 1, '#b8eef2');
    g.set(10, 9, '#91dbe8');
  }
  return g;
}

/**
 * Generate a complete autotile sheet (16 cardinal or 47 blob) + 3 variants + 3×3 seamless preview.
 */
export function renderAutotile(spec = {}) {
  const surface = SURFACES[spec.surface] ? spec.surface : 'grass';
  const mode = Number(spec.mode) === 47 ? 47 : 16;
  const tileSize = Math.max(8, Math.min(32, Number(spec.tileSize) || 16));
  const seed = Number(spec.seed) || 1337;

  const masks = mode === 47 ? BLOB_47_MASKS : Array.from({ length: 16 }, (_, i) => {
    let m = 0;
    if (i & 1) m |= 1;   // N
    if (i & 2) m |= 4;   // E
    if (i & 4) m |= 16;  // S
    if (i & 8) m |= 64;  // W
    // For 16-cardinal, assume corners fill when adjacent cardinals exist
    if ((i & 1) && (i & 2)) m |= 2;
    if ((i & 2) && (i & 4)) m |= 8;
    if ((i & 4) && (i & 8)) m |= 32;
    if ((i & 8) && (i & 1)) m |= 128;
    return m;
  });

  const cols = mode === 47 ? 8 : 4;
  const rows = Math.ceil(masks.length / cols);
  const atlas = new PixelGrid(cols * tileSize, rows * tileSize);

  const tiles = masks.map((mask, idx) => {
    const variant = idx % 3;
    const cell = renderAutotileCell(surface, mask, tileSize, variant, seed + idx * 7);
    const col = idx % cols;
    const row = Math.floor(idx / cols);
    atlas.blit(cell, col * tileSize, row * tileSize);
    return { index: idx, mask, col, row };
  });

  // Also generate 3 clean interior variants strip
  const variants = [0, 1, 2].map((v) => {
    const t = new PixelGrid(tileSize, tileSize);
    paintBaseTile(t, surface, 0, 0, tileSize, v, seed + v * 31);
    return t;
  });

  // Build seamless 3×3 island preview map (48×48 at 16px)
  const preview3x3 = new PixelGrid(tileSize * 3, tileSize * 3);
  const mapGrid = [
    [1, 1, 1],
    [1, 1, 1],
    [1, 1, 1],
  ];
  const at = (cx, cy) => cx >= 0 && cy >= 0 && cx < 3 && cy < 3 && mapGrid[cy][cx] === 1;
  for (let ry = 0; ry < 3; ry++) {
    for (let rx = 0; rx < 3; rx++) {
      let m = 0;
      if (at(rx, ry - 1)) m |= 1;
      if (at(rx + 1, ry - 1)) m |= 2;
      if (at(rx + 1, ry)) m |= 4;
      if (at(rx + 1, ry + 1)) m |= 8;
      if (at(rx, ry + 1)) m |= 16;
      if (at(rx - 1, ry + 1)) m |= 32;
      if (at(rx - 1, ry)) m |= 64;
      if (at(rx - 1, ry - 1)) m |= 128;
      const cm = canonicalMask47(m);
      const cell = renderAutotileCell(surface, cm, tileSize, (rx + ry * 2) % 3, seed + ry * 11 + rx);
      preview3x3.blit(cell, rx * tileSize, ry * tileSize);
    }
  }
  // Scatter one subtle decal inside the center tile for life
  if (surface === 'grass') {
    preview3x3.blit(renderDecal('wildflower', seed), tileSize, tileSize);
    preview3x3.blit(renderDecal('grass_tuft', seed + 2), tileSize * 2 - 4, tileSize - 2);
  } else if (surface === 'stone' || surface === 'cobble') {
    preview3x3.blit(renderDecal('crack', seed), tileSize, tileSize);
  } else if (surface === 'dirt') {
    preview3x3.blit(renderDecal('pebbles', seed), tileSize, tileSize);
  }

  return {
    surface,
    label: SURFACES[surface].label,
    mode,
    tileSize,
    cols,
    rows,
    atlas,
    preview3x3,
    variants,
    tiles,
    decals: ['grass_tuft', 'pebbles', 'wildflower', 'crack', 'puddle'].map((k) => ({
      id: k,
      grid: renderDecal(k, seed),
    })),
  };
}

export function listSurfaces() {
  return Object.entries(SURFACES).map(([id, s]) => ({
    id,
    label: s.label,
    ramp: s.ramp,
    under: s.under,
  }));
}
