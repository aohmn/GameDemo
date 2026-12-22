/**
 * Pixel2D v2 — Crisp Beveled UI 9-Slice Kit + Preview Mockup Renderer.
 * Generates panels, buttons (normal/hover/pressed/disabled), inventory slots,
 * glossy gradient HP/MP/XP bars, and a pixel-font RPG HUD mockup.
 * Pure portable ESM module (zero dependencies).
 */

import { PixelGrid } from './grid.js';

export const UI_THEMES = {
  alabaster: {
    label: 'Alabaster Wood',
    outline: '#1e1926',
    bgDark: '#2c2536',
    bgMid: '#43384f',
    bevelLight: '#c4b199',
    bevelMid: '#8a735c',
    accent: '#e0a236',
  },
  midnight: {
    label: 'Midnight Slate',
    outline: '#121521',
    bgDark: '#1c2233',
    bgMid: '#2a334a',
    bevelLight: '#7b90b8',
    bevelMid: '#4b5c7d',
    accent: '#59b5e6',
  },
  forest: {
    label: 'Verdant Guild',
    outline: '#15211c',
    bgDark: '#20332a',
    bgMid: '#2e4a3b',
    bevelLight: '#9bc47e',
    bevelMid: '#588556',
    accent: '#e8bd4f',
  },
  ember: {
    label: 'Forge Brass',
    outline: '#1f1419',
    bgDark: '#302026',
    bgMid: '#472f33',
    bevelLight: '#e3a568',
    bevelMid: '#995c3d',
    accent: '#f06c3c',
  },
  royal: {
    label: 'Royal Velvet',
    outline: '#181326',
    bgDark: '#282040',
    bgMid: '#3b2e5e',
    bevelLight: '#d9c082',
    bevelMid: '#8c6f46',
    accent: '#d96ca8',
  },
};

/**
 * Tiny crisp 3×5 pixel bitmap font for UI mockups (uppercase + digits + punctuation).
 */
const FONT_3X5 = {
  A: ['010', '101', '111', '101', '101'],
  B: ['110', '101', '110', '101', '110'],
  C: ['011', '100', '100', '100', '011'],
  D: ['110', '101', '101', '101', '110'],
  E: ['111', '100', '110', '100', '111'],
  F: ['111', '100', '110', '100', '100'],
  G: ['011', '100', '101', '101', '011'],
  H: ['101', '101', '111', '101', '101'],
  I: ['111', '010', '010', '010', '111'],
  J: ['001', '001', '001', '101', '010'],
  K: ['101', '101', '110', '101', '101'],
  L: ['100', '100', '100', '100', '111'],
  M: ['101', '111', '111', '101', '101'],
  N: ['110', '101', '101', '101', '101'],
  O: ['010', '101', '101', '101', '010'],
  P: ['110', '101', '110', '100', '100'],
  Q: ['010', '101', '101', '111', '011'],
  R: ['110', '101', '110', '101', '101'],
  S: ['011', '100', '010', '001', '110'],
  T: ['111', '010', '010', '010', '010'],
  U: ['101', '101', '101', '101', '111'],
  V: ['101', '101', '101', '101', '010'],
  W: ['101', '101', '111', '111', '101'],
  X: ['101', '101', '010', '101', '101'],
  Y: ['101', '101', '010', '010', '010'],
  Z: ['111', '001', '010', '100', '111'],
  '0': ['111', '101', '101', '101', '111'],
  '1': ['010', '110', '010', '010', '111'],
  '2': ['110', '001', '010', '100', '111'],
  '3': ['110', '001', '010', '001', '110'],
  '4': ['101', '101', '111', '001', '001'],
  '5': ['111', '100', '110', '001', '110'],
  '6': ['011', '100', '111', '101', '111'],
  '7': ['111', '001', '010', '010', '010'],
  '8': ['111', '101', '111', '101', '111'],
  '9': ['111', '101', '111', '001', '110'],
  '/': ['001', '001', '010', '100', '100'],
  ':': ['000', '010', '000', '010', '000'],
  '-': ['000', '000', '111', '000', '000'],
  '?': ['110', '001', '010', '000', '010'],
  ' ': ['000', '000', '000', '000', '000'],
};

function drawPixelText(grid, text, x, y, color, shadowColor = null) {
  const s = String(text).toUpperCase();
  let cx = x;
  for (let i = 0; i < s.length; i++) {
    const glyph = FONT_3X5[s[i]] || FONT_3X5[' '];
    for (let gy = 0; gy < 5; gy++) {
      for (let gx = 0; gx < 3; gx++) {
        if (glyph[gy][gx] === '1') {
          if (shadowColor) grid.set(cx + gx, y + gy + 1, shadowColor);
          grid.set(cx + gx, y + gy, color);
        }
      }
    }
    cx += 4;
  }
}

/**
 * Draw a crisp 9-slice beveled panel onto a grid.
 */
export function drawBevelPanel(grid, x, y, w, h, theme) {
  const t = theme;
  // Soft rounded outer frame
  grid.fillRoundRect(x, y, w, h, 1, t.outline);
  grid.fillRoundRect(x + 1, y + 1, w - 2, h - 2, 1, t.bevelMid);
  // Top-left bright bevel rim
  grid.fillRect(x + 2, y + 1, w - 4, 1, t.bevelLight);
  grid.fillRect(x + 1, y + 2, 1, h - 4, t.bevelLight);
  // Inner recessed field
  grid.fillRect(x + 2, y + 2, w - 4, h - 4, t.bgDark);
  grid.fillRect(x + 3, y + 3, w - 6, h - 6, t.bgMid);
  // Subtle inner top shadow lip
  grid.fillRect(x + 2, y + 2, w - 4, 1, t.outline);
  // Corner gold rivets
  if (w >= 14 && h >= 14) {
    grid.set(x + 2, y + 2, t.bevelLight);
    grid.set(x + w - 3, y + 2, t.bevelLight);
    grid.set(x + 2, y + h - 3, t.bevelMid);
    grid.set(x + w - 3, y + h - 3, t.bevelMid);
  }
}

/**
 * Draw a crisp beveled button in normal | hover | pressed | disabled state.
 */
export function drawBevelButton(grid, x, y, w, h, state, theme, label = '') {
  const t = theme;
  const pressed = state === 'pressed';
  const hover = state === 'hover';
  const disabled = state === 'disabled';

  const outer = disabled ? '#282a33' : t.outline;
  const top = disabled ? '#4c5161' : hover ? '#fff0c2' : pressed ? t.bgDark : t.bevelLight;
  const fill = disabled ? '#393d4a' : hover ? t.accent : pressed ? t.bgDark : t.bevelMid;
  const bottom = disabled ? '#2e323d' : pressed ? t.bevelMid : t.bgDark;

  grid.fillRoundRect(x, y, w, h, 1, outer);
  grid.fillRect(x + 1, y + 1, w - 2, h - 2, fill);
  grid.fillRect(x + 2, y + 1, w - 4, 1, top);
  grid.fillRect(x + 1, y + h - 2, w - 2, 1, bottom);
  if (!pressed) {
    grid.fillRect(x + 1, y + 2, 1, h - 4, top);
  }
  if (label) {
    const tw = label.length * 4 - 1;
    const lx = x + Math.floor((w - tw) / 2);
    const ly = y + Math.floor((h - 5) / 2) + (pressed ? 1 : 0);
    drawPixelText(
      grid,
      label,
      lx,
      ly,
      disabled ? '#6f778a' : hover ? '#1d1624' : '#f7f2e8',
      hover ? null : outer
    );
  }
}

/**
 * Draw a recessed inventory slot (optional selected gold corner brackets).
 */
export function drawInventorySlot(grid, x, y, size, selected, theme) {
  grid.fillRoundRect(x, y, size, size, 1, theme.outline);
  grid.fillRect(x + 1, y + 1, size - 2, size - 2, theme.bgDark);
  grid.fillRect(x + 2, y + 2, size - 4, size - 4, theme.bgMid);
  // Recessed inner shade top-left
  grid.fillRect(x + 1, y + 1, size - 2, 1, theme.outline);
  grid.fillRect(x + 1, y + 1, 1, size - 2, theme.outline);
  // Highlight lip bottom-right
  grid.fillRect(x + 2, y + size - 2, size - 3, 1, theme.bevelMid);
  grid.fillRect(x + size - 2, y + 2, 1, size - 3, theme.bevelMid);

  if (selected) {
    const c = theme.accent;
    // Crisp corner brackets
    grid.fillRect(x, y, 3, 1, c); grid.fillRect(x, y, 1, 3, c);
    grid.fillRect(x + size - 3, y, 3, 1, c); grid.fillRect(x + size - 1, y, 1, 3, c);
    grid.fillRect(x, y + size - 1, 3, 1, c); grid.fillRect(x, y + size - 3, 1, 3, c);
    grid.fillRect(x + size - 3, y + size - 1, 3, 1, c); grid.fillRect(x + size - 1, y + size - 3, 1, 3, c);
  }
}

/**
 * Draw a glossy gradient cluster status bar (HP / MP / XP).
 */
export function drawStatusBar(grid, x, y, w, h, ratio, palette, outline) {
  const [dark, mid, light, shine] = palette;
  grid.fillRoundRect(x, y, w, h, 1, outline);
  grid.fillRect(x + 1, y + 1, w - 2, h - 2, '#1a1824');
  const innerW = Math.max(0, Math.round((w - 2) * Math.max(0, Math.min(1, ratio))));
  if (innerW > 0) {
    grid.fillRect(x + 1, y + 1, innerW, h - 2, mid);
    if (h >= 5) {
      grid.fillRect(x + 1, y + 1, innerW, 1, light);
      grid.fillRect(x + 1, y + h - 2, innerW, 1, dark);
    }
    if (h >= 6) {
      grid.fillRect(x + 2, y + 2, Math.max(1, innerW - 2), 1, shine);
    }
    // Crisp vertical leading highlight cap
    grid.fillRect(x + innerW, y + 1, 1, h - 2, light);
  }
}

/**
 * Generate the full UI 9-slice kit: individual spritesheet parts + live RPG mockup.
 */
export function renderUI9Slice(spec = {}) {
  const themeId = spec.theme && UI_THEMES[spec.theme] ? spec.theme : 'alabaster';
  const base = UI_THEMES[themeId];
  const theme = {
    outline: spec.colors?.outline || base.outline,
    bgDark: spec.colors?.bgDark || base.bgDark,
    bgMid: spec.colors?.bgMid || base.bgMid,
    bevelLight: spec.colors?.bevelLight || base.bevelLight,
    bevelMid: spec.colors?.bevelMid || base.bevelMid,
    accent: spec.colors?.accent || base.accent,
  };

  // Individual 9-slice master sheet (128×64)
  const atlas = new PixelGrid(128, 64);
  drawBevelPanel(atlas, 2, 2, 28, 28, theme);
  drawBevelButton(atlas, 34, 4, 28, 12, 'normal', theme, 'OK');
  drawBevelButton(atlas, 66, 4, 28, 12, 'hover', theme, 'OK');
  drawBevelButton(atlas, 34, 18, 28, 12, 'pressed', theme, 'OK');
  drawBevelButton(atlas, 66, 18, 28, 12, 'disabled', theme, 'OK');
  drawInventorySlot(atlas, 98, 2, 14, false, theme);
  drawInventorySlot(atlas, 98, 18, 14, true, theme);
  drawStatusBar(atlas, 4, 36, 54, 7, 0.78, ['#7d1e38', '#cf384a', '#f2726f', '#ffcfd1'], theme.outline);
  drawStatusBar(atlas, 4, 45, 54, 7, 0.62, ['#1e3e7d', '#347ec9', '#75c4f2', '#d6f5ff'], theme.outline);
  drawStatusBar(atlas, 4, 54, 54, 6, 0.85, ['#31612f', '#5ba64b', '#9ed669', '#e2fab1'], theme.outline);

  // Full RPG HUD & dialog mockup (160×104)
  const mockup = new PixelGrid(160, 104);
  mockup.fill('#131620');
  // Subtle dot grid wallpaper
  for (let y = 4; y < 104; y += 8) {
    for (let x = 4; x < 160; x += 8) mockup.set(x, y, '#1d2233');
  }

  // Top-left hero vitals panel
  drawBevelPanel(mockup, 4, 4, 90, 40, theme);
  drawPixelText(mockup, 'HP', 10, 10, '#f29e96', theme.outline);
  drawStatusBar(mockup, 21, 9, 66, 7, 0.82, ['#7d1e38', '#cf384a', '#f2726f', '#ffcfd1'], theme.outline);
  drawPixelText(mockup, 'MP', 10, 20, '#98d6f2', theme.outline);
  drawStatusBar(mockup, 21, 19, 66, 7, 0.58, ['#1e3e7d', '#347ec9', '#75c4f2', '#d6f5ff'], theme.outline);
  drawPixelText(mockup, 'XP', 10, 30, '#bce88b', theme.outline);
  drawStatusBar(mockup, 21, 29, 66, 6, 0.72, ['#31612f', '#5ba64b', '#9ed669', '#e2fab1'], theme.outline);

  // Top-right 2×2 inventory tray
  drawBevelPanel(mockup, 98, 4, 58, 40, theme);
  drawInventorySlot(mockup, 104, 10, 20, true, theme);
  drawInventorySlot(mockup, 128, 10, 20, false, theme);

  // Bottom dialog & action bar
  drawBevelPanel(mockup, 4, 48, 152, 52, theme);
  drawPixelText(mockup, 'ALABASTER INN', 12, 56, theme.accent, theme.outline);
  drawPixelText(mockup, 'REST BY THE FIRE?', 12, 66, '#f2ece1', theme.outline);
  drawBevelButton(mockup, 12, 79, 34, 13, 'hover', theme, 'REST');
  drawBevelButton(mockup, 50, 79, 34, 13, 'normal', theme, 'SHOP');
  drawBevelButton(mockup, 88, 79, 34, 13, 'pressed', theme, 'MAP');
  drawBevelButton(mockup, 126, 79, 22, 13, 'disabled', theme, 'NO');

  return {
    themeId,
    label: base.label,
    theme,
    atlas,
    mockup,
  };
}

export function listUIThemes() {
  return Object.entries(UI_THEMES).map(([id, t]) => ({
    id,
    label: t.label,
    colors: { ...t },
  }));
}
