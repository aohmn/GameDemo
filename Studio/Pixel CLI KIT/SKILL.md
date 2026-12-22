# Pixel2D v2 — AI Agent Skill Guide

Pure Node.js 22 ESM, zero deps. Turn tiny JSON specs into crisp 16-bit pixel art + Godot 4 `.tres` + objective JSON critique.

## Golden Rules
1. **Pick a recipe first** (`sword`, `potion`, `campfire`, etc.) instead of typing ASCII rows. Override only `params`.
2. **Never use `#000000`**. Use cool dark-tinted ink (`#221c2c`, `#1b1629`). Recipes do this automatically.
3. **Keep a 1px transparent margin** around sprites (tilesets & UI sheets exempt).
4. **Stay within color budget**: ≤18 solid colors at 16×16, ≤22 at 24×24, ≤28 at larger canvases (e.g. 128×128).
5. **Always verify with `--critique --json`** and run `fix` if `ORPHAN_PIXEL` / `EDGE_TOUCH` / `PURE_BLACK` appear.

## Quick Commands
```bash
node pixel2d.mjs catalog --json
node pixel2d.mjs render examples/sword.pixel2d.json --out out/sword --scale 4 --godot --critique --json
node pixel2d.mjs doctor spec.pixel2d.json --json
node pixel2d.mjs fix spec.pixel2d.json --out spec.fixed.json --json
node pixel2d.mjs assemble --template base.json --palette rpg_16bit --patch tweak.json --out out.json --json
node pixel2d.mjs slice atlas.png --cell 16x16 --out frames/ --json
node pixel2d.mjs recolor icon.png --map '{"#7684a3":"#cf892b"}' --out gold_icon.png --json
node pixel2d.mjs selftest --json
```

## Smallest Working Specs
```json
{ "kind": "sprite", "recipe": "sword", "params": { "material": "gold", "gem": "gem_sapphire" } }
{ "kind": "sprite", "recipe": "potion", "params": { "liquid": "liquid_blue", "state": "half", "shape": "flask" } }
{ "kind": "sprite", "recipe": "campfire", "params": { "flame": "ember" } }
{ "kind": "autotile", "surface": "grass", "mode": 47, "tileSize": 16, "seed": 1337 }
{ "kind": "ui9slice", "theme": "alabaster" }
```

## Recipe Catalog Summary (34 built-in)
| Category | IDs |
| --- | --- |
| Icons (19, 16×16) | `sword`, `dagger`, `shield`, `coin`*, `heart`*, `gem`, `potion`, `chest`, `key`, `scroll`, `book`, `bomb`*, `lantern`*, `torch`*, `star`*, `arrow`, `ring`, `boots`, `helmet` |
| Props (15, 16–28px) | `campfire`*, `torch_wall`*, `lantern_post`*, `flag`*, `signpost`, `crate`, `barrel`, `bush`, `tree_stump`, `rock`, `fence`, `well`, `anvil`, `workbench`, `door` |
| Autotiles (7 surfaces) | `grass`, `dirt`, `stone`, `cobble`, `brick`, `water`, `wood` (mode `16` or `47`, + 3 variants + 5 decals) |
| UI 9-Slice (5 themes) | `alabaster`, `midnight`, `forest`, `ember`, `royal` |
| Palettes (6) | `alabaster_dawn`, `rpg_16bit`, `sea_mist`, `ember_hearth`, `verdant_vale`, `moonlit_crypt` |

`*` = animated multi-frame GIF + horizontal sprite atlas.

Custom character example: `examples/player_dawn_lamplighter.pixel2d.json` — 128×128 "Dawn Lamplighter" player, hand-authored `rows` grid with a 28-color palette (doctor 98/100, grade S). Render with `node pixel2d.mjs render examples/player_dawn_lamplighter.pixel2d.json --out out/player --scale 4 --godot --critique --json`.

## Common Doctor Warnings & Fixes
| Warning Code | Meaning | Fix |
| --- | --- | --- |
| `ORPHAN_PIXEL` | Isolated 1px speckle with no neighbors | Remove coord or run `pixel2d fix` |
| `EDGE_TOUCH` | Opaque pixel on border (`x=0/w-1`, `y=0/h-1`) | Shift sprite inward 1px or enlarge canvas |
| `PURE_BLACK` | Uses harsh `#000000` | Replace with `#221c2c` or run `pixel2d fix` |
| `COLOR_BUDGET` | Too many colors for resolution | Stick to 1–2 material ramps |
| `FLAT_RAMP` | Value-only shading without hue shift | Shift shadows cooler (indigo) & lights warmer |
| `LOW_CONTRAST` | Narrow luminance range (<34%) | Deepen outline/shadow + add 1px specular glint |
| `BANDING` | Parallel aligned flat stripes | Stagger shade clusters organically |
