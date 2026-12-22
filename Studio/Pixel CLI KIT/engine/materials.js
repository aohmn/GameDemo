/**
 * Pixel2D v2 — Material registry with curated hue-shifted 5-stop ramps.
 * Ramp order: [0] outline, [1] shadow, [2] base, [3] highlight, [4] specular glint.
 * Pure portable ESM module (zero dependencies).
 */

import { generateRamp, deriveOutlineColor } from './color.js';

export const MATERIALS = {
  steel: {
    label: 'Tempered Steel',
    ramp: ['#232436', '#464d6b', '#7684a3', '#b8c8db', '#f0f5fa'],
    specular: true,
  },
  iron: {
    label: 'Forged Iron',
    ramp: ['#1e1c29', '#38384d', '#585b73', '#8c92ab', '#cfd5e3'],
    specular: true,
  },
  gold: {
    label: 'Burnished Gold',
    ramp: ['#3d2324', '#8c4b23', '#cf892b', '#f2c44d', '#fff0a6'],
    specular: true,
  },
  copper: {
    label: 'Warm Copper',
    ramp: ['#361c21', '#783629', '#b85b35', '#e39659', '#ffd49c'],
    specular: true,
  },
  wood: {
    label: 'Oak Wood',
    ramp: ['#2d1b20', '#543229', '#87543c', '#bd8158', '#e0b07e'],
    specular: false,
  },
  dark_wood: {
    label: 'Walnut Wood',
    ramp: ['#21151d', '#402522', '#663d30', '#966144', '#bf8a62'],
    specular: false,
  },
  stone: {
    label: 'Weathered Stone',
    ramp: ['#222233', '#43455c', '#6e728a', '#9ea5b8', '#cfd6e0'],
    specular: false,
  },
  slate: {
    label: 'Slate Roof',
    ramp: ['#1b1e2e', '#323a54', '#515e7d', '#7d8ead', '#b3c4d9'],
    specular: false,
  },
  glass: {
    label: 'Clear Glass',
    ramp: ['#21344a', '#487494', '#8cc2d9', '#ccebf2', '#f7ffff'],
    specular: true,
  },
  liquid_red: {
    label: 'Crimson Elixir',
    ramp: ['#3b1429', '#7d1e38', '#c43145', '#f06c6c', '#ffd1c2'],
    specular: true,
  },
  liquid_blue: {
    label: 'Mana Tonic',
    ramp: ['#18244a', '#244b8f', '#3885d1', '#78ccf2', '#dcf9ff'],
    specular: true,
  },
  liquid_green: {
    label: 'Herb Brew',
    ramp: ['#19332c', '#2a6646', '#4ba657', '#8fd669', '#e2fab1'],
    specular: true,
  },
  liquid_gold: {
    label: 'Sun Nectar',
    ramp: ['#42221e', '#994f1c', '#e09624', '#ffd659', '#fff8c4'],
    specular: true,
  },
  liquid_purple: {
    label: 'Void Draught',
    ramp: ['#241536', '#542775', '#8f46b3', '#cc7ee8', '#f5d9ff'],
    specular: true,
  },
  cloth: {
    label: 'Dyed Cloth',
    ramp: ['#2e192e', '#632944', '#a34052', '#d9726c', '#f5b8a3'],
    specular: false,
  },
  leather: {
    label: 'Tanned Leather',
    ramp: ['#2b191d', '#542d26', '#874a34', '#bd764d', '#e3ad78'],
    specular: false,
  },
  ember: {
    label: 'Live Ember',
    ramp: ['#421821', '#9e2b27', '#e66329', '#ffba3b', '#fff5b8'],
    specular: true,
  },
  gem_ruby: {
    label: 'Ruby',
    ramp: ['#3d1329', '#821c3e', '#cc2d4b', '#f56e77', '#ffd6d9'],
    specular: true,
  },
  gem_sapphire: {
    label: 'Sapphire',
    ramp: ['#171e45', '#23428c', '#357cd1', '#7ac7f5', '#e3f9ff'],
    specular: true,
  },
  gem_emerald: {
    label: 'Emerald',
    ramp: ['#14302d', '#1f6148', '#3ba363', '#82db7e', '#dcfcc5'],
    specular: true,
  },
  gem_amethyst: {
    label: 'Amethyst',
    ramp: ['#241438', '#512878', '#8947bd', '#c780eb', '#f5dbff'],
    specular: true,
  },
  foliage: {
    label: 'Meadow Foliage',
    ramp: ['#1c2e28', '#2a593f', '#4b8f4d', '#86c458', '#c8e67e'],
    specular: false,
  },
  bone: {
    label: 'Aged Parchment',
    ramp: ['#382b2c', '#735a4c', '#b89a7a', '#e0caa6', '#f7eed7'],
    specular: false,
  },
  water: {
    label: 'Shallow Water',
    ramp: ['#172e45', '#1f5278', '#3184a6', '#72c2cf', '#ccf2ed'],
    specular: true,
  },
  ceramic: {
    label: 'Glazed Ceramic',
    ramp: ['#292938', '#575870', '#8f93a8', '#c8cdd9', '#f2f4f7'],
    specular: true,
  },
  earth: {
    label: 'Rich Soil',
    ramp: ['#291b1c', '#523428', '#82553a', '#b38156', '#d9b07e'],
    specular: false,
  },
};

/**
 * Resolve a material ramp from a material name OR a custom hex color.
 * Always returns 5 cohesive hue-shifted stops: [outline, shadow, base, highlight, glint].
 * @param {string} materialOrHex
 * @returns {string[]}
 */
export function resolveRamp(materialOrHex) {
  if (!materialOrHex) return MATERIALS.steel.ramp;
  if (Array.isArray(materialOrHex)) {
    if (materialOrHex.length >= 5) return materialOrHex.slice(0, 5);
    return generateRamp(materialOrHex[0] || '#7684a3', 5);
  }
  const key = String(materialOrHex).toLowerCase();
  if (MATERIALS[key]) return MATERIALS[key].ramp;
  if (key.startsWith('#')) {
    const r = generateRamp(key, 5);
    r[0] = deriveOutlineColor(r[1], 0.56);
    return r;
  }
  return MATERIALS.steel.ramp;
}

/**
 * Build a convenient palette map { o, d, m, l, h } for a material or base color.
 */
export function rampChars(materialOrHex) {
  const [o, d, m, l, h] = resolveRamp(materialOrHex);
  return { o, d, m, l, h };
}

export function listMaterials() {
  return Object.entries(MATERIALS).map(([id, m]) => ({
    id,
    label: m.label,
    specular: m.specular,
    ramp: m.ramp,
  }));
}
