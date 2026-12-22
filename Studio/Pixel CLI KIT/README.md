# Pixel2D v2 CLI Kit

Zero-dependency **Node.js 20+ ESM** pixel-art generator, critic and Godot 4 exporter. Built for Termux/Android and desktop workflows.

## Requirements
- Node.js 20+ (tested on Node.js 22+). No `npm install`, no Python, no Pillow.
- Self-contained layout inside `Studio/Pixel CLI KIT/`:
  - `pixel2d.mjs` — main CLI (`render`, `validate`, `doctor`, `fix`, `catalog`, `assemble`, `slice`, `recolor`, `selftest`)
  - `pixel2d-doctor.mjs` — standalone quality doctor (`node pixel2d-doctor.mjs <spec.pixel2d.json> --json`)
  - `engine/*.js` — portable pure-JS ESM engine (color, grid, materials, recipes, tiles, ui9slice, godot, validate, critic, render)
  - `lib/png.mjs`, `lib/gif.mjs` — pure Node PNG/GIF codecs
  - `examples/*.pixel2d.json` — ready specs, including the 128×128 player `player_dawn_lamplighter.pixel2d.json`

## Usage
```bash
# Discover all recipes, params, surfaces, palettes, themes
node pixel2d.mjs catalog --json

# Render a sprite, autotile, or UI 9-slice kit (plus Godot 4 .tres & critique)
node pixel2d.mjs render examples/campfire.pixel2d.json --out out/campfire --scale 4 --godot --critique --json

# Validate & critique without writing output files
node pixel2d.mjs doctor examples/sword.pixel2d.json --json

# Auto-fix orphan pixels, pure black ink, and edge touches
node pixel2d.mjs fix broken.pixel2d.json --out fixed.pixel2d.json --json

# Render the 128×128 player sprite
node pixel2d.mjs render examples/player_dawn_lamplighter.pixel2d.json --out out/player --scale 4 --godot --critique --json

# Verify the full engine, PNG encoder/decoder, and GIF encoder
node pixel2d.mjs selftest --json
```

## Outputs
- **Sprite**: `atlas.png`, `preview.png`, `preview.gif` (if animated), `pixel2d.json`, `sprite.tres` (`--godot`)
- **Autotile**: `atlas.png`, `preview_3x3.png`, `variants.png`, `pixel2d.json`, `tileset.tres` (`--godot`)
- **UI 9-Slice**: `atlas.png`, `preview_ui.png`, `pixel2d.json`, `stylebox.tres` (`--godot`)
