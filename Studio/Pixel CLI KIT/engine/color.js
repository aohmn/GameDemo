/**
 * Pixel2D v2 — Color math, hue-shifted ramp generator, and curated palettes.
 * Pure portable ESM module (zero dependencies, browser & Node.js 22 compatible).
 */

/**
 * Clamp numeric value between min and max.
 * @param {number} v
 * @param {number} min
 * @param {number} max
 * @returns {number}
 */
export function clamp(v, min, max) {
  return v < min ? min : v > max ? max : v;
}

/**
 * Parse a hex color (#rgb, #rgba, #rrggbb, #rrggbbaa) into [r, g, b, a] (0..255).
 * Returns null for "transparent", ".", "", or null/undefined.
 * @param {string|number[]|null|undefined} input
 * @returns {[number, number, number, number]|null}
 */
export function parseColor(input) {
  if (input == null) return null;
  if (Array.isArray(input)) {
    return [
      clamp(Math.round(input[0] ?? 0), 0, 255),
      clamp(Math.round(input[1] ?? 0), 0, 255),
      clamp(Math.round(input[2] ?? 0), 0, 255),
      clamp(Math.round(input[3] ?? 255), 0, 255),
    ];
  }
  const s = String(input).trim().toLowerCase();
  if (!s || s === '.' || s === 'transparent' || s === 'none') return null;
  const raw = s.startsWith('#') ? s.slice(1) : s;
  if (raw.length === 3) {
    return [
      parseInt(raw[0] + raw[0], 16),
      parseInt(raw[1] + raw[1], 16),
      parseInt(raw[2] + raw[2], 16),
      255,
    ];
  }
  if (raw.length === 4) {
    return [
      parseInt(raw[0] + raw[0], 16),
      parseInt(raw[1] + raw[1], 16),
      parseInt(raw[2] + raw[2], 16),
      parseInt(raw[3] + raw[3], 16),
    ];
  }
  if (raw.length === 6) {
    const n = parseInt(raw, 16);
    if (Number.isNaN(n)) return null;
    return [(n >> 16) & 255, (n >> 8) & 255, n & 255, 255];
  }
  if (raw.length === 8) {
    const n = parseInt(raw, 16);
    if (Number.isNaN(n)) return null;
    return [(n >>> 24) & 255, (n >>> 16) & 255, (n >>> 8) & 255, n & 255];
  }
  return null;
}

/**
 * Pack [r, g, b, a] into a 32-bit unsigned integer (0xRRGGBBAA).
 */
export function packRGBA(r, g, b, a = 255) {
  return (((r & 255) << 24) | ((g & 255) << 16) | ((b & 255) << 8) | (a & 255)) >>> 0;
}

/**
 * Unpack 32-bit unsigned integer (0xRRGGBBAA) into [r, g, b, a].
 */
export function unpackRGBA(u) {
  return [(u >>> 24) & 255, (u >>> 16) & 255, (u >>> 8) & 255, u & 255];
}

/**
 * Convert packed RGBA or [r,g,b,a] to #rrggbb (or #rrggbbaa when alpha < 255).
 */
export function toHex(color, includeAlpha = false) {
  const [r, g, b, a] = typeof color === 'number' ? unpackRGBA(color) : parseColor(color) ?? [0, 0, 0, 0];
  const hex =
    '#' +
    r.toString(16).padStart(2, '0') +
    g.toString(16).padStart(2, '0') +
    b.toString(16).padStart(2, '0');
  if (includeAlpha && a < 255) return hex + a.toString(16).padStart(2, '0');
  return hex;
}

/**
 * Convert RGB (0..255) to HSL (h: 0..360, s: 0..1, l: 0..1).
 */
export function rgbToHsl(r, g, b) {
  const rn = r / 255;
  const gn = g / 255;
  const bn = b / 255;
  const max = Math.max(rn, gn, bn);
  const min = Math.min(rn, gn, bn);
  const l = (max + min) / 2;
  if (max === min) return [0, 0, l];
  const d = max - min;
  const s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
  let h;
  if (max === rn) h = (gn - bn) / d + (gn < bn ? 6 : 0);
  else if (max === gn) h = (bn - rn) / d + 2;
  else h = (rn - gn) / d + 4;
  return [h * 60, s, l];
}

/**
 * Convert HSL (h: 0..360, s: 0..1, l: 0..1) to RGB (0..255).
 */
export function hslToRgb(h, s, l) {
  const hh = ((h % 360) + 360) % 360;
  const ss = clamp(s, 0, 1);
  const ll = clamp(l, 0, 1);
  if (ss === 0) {
    const v = Math.round(ll * 255);
    return [v, v, v];
  }
  const q = ll < 0.5 ? ll * (1 + ss) : ll + ss - ll * ss;
  const p = 2 * ll - q;
  const hk = hh / 360;
  const hue2rgb = (t) => {
    let tt = t;
    if (tt < 0) tt += 1;
    if (tt > 1) tt -= 1;
    if (tt < 1 / 6) return p + (q - p) * 6 * tt;
    if (tt < 1 / 2) return q;
    if (tt < 2 / 3) return p + (q - p) * (2 / 3 - tt) * 6;
    return p;
  };
  return [
    Math.round(hue2rgb(hk + 1 / 3) * 255),
    Math.round(hue2rgb(hk) * 255),
    Math.round(hue2rgb(hk - 1 / 3) * 255),
  ];
}

/**
 * Shortest angular distance in degrees from h1 to h2 (-180..180).
 */
export function hueDelta(h1, h2) {
  return ((((h2 - h1) % 360) + 540) % 360) - 180;
}

/**
 * Shift hue toward a target hue (e.g. cool violet 258° for shadows, warm gold 48° for highlights).
 */
export function shiftHueToward(h, targetH, amount) {
  return (((h + hueDelta(h, targetH) * amount) % 360) + 360) % 360;
}

/**
 * Relative perceived luminance (0..1).
 */
export function luminance(color) {
  const [r, g, b] = typeof color === 'number' ? unpackRGBA(color) : parseColor(color) ?? [0, 0, 0];
  return (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255;
}

/**
 * Linear mix between two hex colors.
 */
export function mixHex(hexA, hexB, t) {
  const a = parseColor(hexA) ?? [0, 0, 0, 255];
  const b = parseColor(hexB) ?? [0, 0, 0, 255];
  const k = clamp(t, 0, 1);
  return toHex([
    Math.round(a[0] + (b[0] - a[0]) * k),
    Math.round(a[1] + (b[1] - a[1]) * k),
    Math.round(a[2] + (b[2] - a[2]) * k),
    Math.round(a[3] + (b[3] - a[3]) * k),
  ]);
}

/**
 * Perceptual-ish RGB distance (redmean weighted).
 */
export function colorDistance(c1, c2) {
  const [r1, g1, b1] = typeof c1 === 'number' ? unpackRGBA(c1) : parseColor(c1) ?? [0, 0, 0];
  const [r2, g2, b2] = typeof c2 === 'number' ? unpackRGBA(c2) : parseColor(c2) ?? [0, 0, 0];
  const rMean = (r1 + r2) / 2;
  const dr = r1 - r2;
  const dg = g1 - g2;
  const db = b1 - b2;
  return Math.sqrt(
    (2 + rMean / 256) * dr * dr + 4 * dg * dg + (2 + (255 - rMean) / 256) * db * db
  );
}

/**
 * Generate a hue-shifted 16-bit pixel-art ramp from a base hex color.
 * Shadows pull subtly toward cool indigo/violet (258°); highlights warm toward sunlight (48°).
 * Returns array of hex strings from darkest [0] to brightest [steps - 1].
 *
 * @param {string} baseHex
 * @param {number} [steps=5]
 * @param {object} [opts]
 * @param {number} [opts.shadowHue=258]
 * @param {number} [opts.lightHue=48]
 * @param {number} [opts.shadowShift=0.28]
 * @param {number} [opts.lightShift=0.22]
 * @param {number} [opts.darkFloor=0.14]
 * @param {number} [opts.lightCeil=0.9]
 * @returns {string[]}
 */
export function generateRamp(baseHex, steps = 5, opts = {}) {
  const parsed = parseColor(baseHex) ?? [128, 136, 152, 255];
  const [h, s, l] = rgbToHsl(parsed[0], parsed[1], parsed[2]);
  const shadowHue = opts.shadowHue ?? 258;
  const lightHue = opts.lightHue ?? 48;
  const shadowShift = opts.shadowShift ?? 0.3;
  const lightShift = opts.lightShift ?? 0.24;
  const darkFloor = opts.darkFloor ?? 0.13;
  const lightCeil = opts.lightCeil ?? 0.9;
  const midIdx = (steps - 1) * 0.5;
  const out = [];

  for (let i = 0; i < steps; i++) {
    const t = steps === 1 ? 0 : (i - midIdx) / midIdx; // -1..1
    let nh = h;
    let ns = s;
    let nl = l;
    if (t < 0) {
      const k = -t;
      nh = shiftHueToward(h, shadowHue, k * shadowShift);
      // Slight saturation boost in mid-shadows, slight clamp near deep outline
      ns = clamp(s + k * 0.12 - (k > 0.75 ? 0.08 : 0), 0.08, 0.92);
      nl = Math.max(darkFloor, l * (1 - k * 0.68) - k * 0.03);
    } else if (t > 0) {
      const k = t;
      nh = shiftHueToward(h, lightHue, k * lightShift);
      ns = clamp(s - k * 0.16, 0.04, 0.9);
      nl = Math.min(lightCeil, l + (lightCeil - l) * Math.pow(k, 0.85) * 0.85);
    }
    const [r, g, b] = hslToRgb(nh, ns, nl);
    out.push(toHex([r, g, b, 255]));
  }
  return out;
}

/**
 * Derive a selective dark-tinted outline color from a neighbor fill color.
 * Never returns pure #000000 — pulls hue cooler toward deep plum-slate.
 */
export function deriveOutlineColor(hex, strength = 0.72) {
  const parsed = parseColor(hex) ?? [40, 36, 54, 255];
  const [h, s, l] = rgbToHsl(parsed[0], parsed[1], parsed[2]);
  const nh = shiftHueToward(h, 262, 0.42);
  const ns = clamp(Math.max(s * 0.88, 0.24), 0.2, 0.62);
  const nl = clamp(l * (1 - strength), 0.09, 0.2);
  const [r, g, b] = hslToRgb(nh, ns, nl);
  return toHex([r, g, b, 255]);
}

/**
 * Curated 16-bit studio palettes inspired by modern indie pixel art.
 * Each palette contains named semantic tokens and core ramps.
 */
export const PALETTES = {
  alabaster_dawn: {
    name: 'Alabaster Dawn',
    description: 'Sunlit stone, warm timber, cool slate-violet shadows, and brass accents.',
    ink: '#221c2c',
    shadow: '#38304c',
    colors: {
      ink: '#221c2c',
      slate_d: '#3e4259',
      slate: '#636c87',
      slate_l: '#98a6bf',
      ivory: '#f4ecd8',
      wood_d: '#59362f',
      wood: '#8b5742',
      wood_l: '#bd855f',
      gold_d: '#a66224',
      gold: '#e0a236',
      gold_l: '#f7db7c',
      moss_d: '#2f5a44',
      moss: '#4e8d58',
      moss_l: '#8ec46d',
      sky_d: '#2c547d',
      sky: '#4b8db8',
      sky_l: '#98d6e8',
      ember: '#e8683a',
      ember_l: '#ffd26b',
      rose: '#c94c5b',
    },
  },
  rpg_16bit: {
    name: 'RPG 16-Bit',
    description: 'Classic jewel-toned adventure palette with deep indigo outlines.',
    ink: '#1b1629',
    shadow: '#2e2547',
    colors: {
      ink: '#1b1629',
      steel_d: '#3b425c',
      steel: '#6c7a99',
      steel_l: '#b2c2d9',
      white: '#f2f5f9',
      leather_d: '#4f2c27',
      leather: '#824b3a',
      leather_l: '#bf7c58',
      gold_d: '#9c591f',
      gold: '#e3a530',
      gold_l: '#fce482',
      ruby_d: '#7d2038',
      ruby: '#c73a4c',
      ruby_l: '#f57e7a',
      azure_d: '#244680',
      azure: '#3e7cc9',
      azure_l: '#8cd4f5',
      leaf_d: '#255442',
      leaf: '#438f59',
      leaf_l: '#8cc96c',
    },
  },
  sea_mist: {
    name: 'Sea Mist',
    description: 'Coastal teal water, bleached driftwood, warm limestone, and coral.',
    ink: '#182430',
    shadow: '#263c4d',
    colors: {
      ink: '#182430',
      deep: '#1e4259',
      sea: '#2d7a8f',
      foam: '#7ec9c7',
      crest: '#d9f2ed',
      sand_d: '#a6835c',
      sand: '#d4b37f',
      sand_l: '#f2dfb3',
      cliff_d: '#424b59',
      cliff: '#6b798c',
      cliff_l: '#a2b2c4',
      coral: '#db635c',
      coral_l: '#f5a18c',
      kelp_d: '#245249',
      kelp: '#3f8a6e',
      kelp_l: '#7ac292',
    },
  },
  ember_hearth: {
    name: 'Ember Hearth',
    description: 'Cozy forge tones: charred iron, warm cedar, copper, and glowing flame.',
    ink: '#21151d',
    shadow: '#38222e',
    colors: {
      ink: '#21151d',
      ash_d: '#3f3640',
      ash: '#6b5e68',
      ash_l: '#a3959c',
      iron_d: '#313242',
      iron: '#55586e',
      iron_l: '#8e93ab',
      cedar_d: '#4f2822',
      cedar: '#874832',
      cedar_l: '#c4794f',
      copper_d: '#783424',
      copper: '#bd5c33',
      copper_l: '#e89d5d',
      fire_d: '#b83c2a',
      fire: '#ed742d',
      fire_l: '#ffcf5c',
      spark: '#fff3ba',
    },
  },
  verdant_vale: {
    name: 'Verdant Vale',
    description: 'Pastoral meadow greens, fertile loam, clover blossom, and soft sky.',
    ink: '#1f241f',
    shadow: '#2f3d33',
    colors: {
      ink: '#1f241f',
      bark_d: '#4a3126',
      bark: '#7a523c',
      bark_l: '#b0805d',
      grass_d: '#29573b',
      grass: '#4c8f4b',
      grass_l: '#85c458',
      grass_hi: '#c4e37b',
      soil_d: '#5c3c2e',
      soil: '#8c6044',
      soil_l: '#bd8c64',
      stone_d: '#4f545c',
      stone: '#7b848c',
      stone_l: '#b3bdc4',
      petal: '#e8788a',
      cream: '#f5ecc9',
    },
  },
  moonlit_crypt: {
    name: 'Moonlit Crypt',
    description: 'Atmospheric blue-violet stonework, arcane cyan glow, and aged brass.',
    ink: '#141224',
    shadow: '#25213d',
    colors: {
      ink: '#141224',
      stone_d: '#2d2d4a',
      stone: '#4d4e70',
      stone_l: '#7d80a6',
      moon: '#b9c4e0',
      moss_d: '#203b45',
      moss: '#336166',
      moss_l: '#5d9991',
      brass_d: '#785024',
      brass: '#bd8a3c',
      brass_l: '#e8c474',
      arcane_d: '#274f7d',
      arcane: '#4298c9',
      arcane_l: '#9ee8f5',
      blood: '#9e2e49',
      bone: '#ded9c8',
    },
  },
};

export function getPalette(name = 'alabaster_dawn') {
  return PALETTES[name] || PALETTES.alabaster_dawn;
}

export function listPalettes() {
  return Object.entries(PALETTES).map(([id, p]) => ({
    id,
    name: p.name,
    description: p.description,
    ink: p.ink,
    count: Object.keys(p.colors).length,
    colors: p.colors,
  }));
}
