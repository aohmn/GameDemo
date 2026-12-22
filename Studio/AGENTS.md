# Studio — AI CLI Orchestration Guide

This folder contains **4 cooperating AI CLI toolkits + 1 unified 3-target bundler** (0 npm dependencies; runs on both **mobile Termux/Node.js** and **PC**, no Python/Pillow needed):

- **`bundle.mjs`**: One-command sequential exporter for **Godot 4 (`godot/`) + TikTok (`tiktok/`) + YouTube (`youtube/`)** from a single `project.video.json` (generates `cover.png`, `caption.txt`, `vo_script.json` with `cues`, `vo_script.md`, `add_vo.py`, and `bundle.report.json`). Godot target builds assets referenced as ASCII grid JSON (converted via `SpriteStudio`), `Rig3D` specs (`*.rig3d.json`), pre-built `Rig3D` outputs, or pre-built `SpriteStudio` packs (`*.asset.json`).
- **`Pixel CLI KIT/`** (Pixel2D v2, pure Node.js ESM): draws, critiques & exports 2D pixel art — 34 semantic recipes (19 icons 16×16, 15 props incl. animated), tileset autotile 16/47 for 7 surfaces + decals, 5 UI 9-slice themes, 6 palettes, custom `rows`/`shapes` specs up to 128×128, objective doctor/critic scoring, PNG slice/recolor. Renders `atlas.png`, previews, GIF and Godot 4 `.tres` (TileSet / SpriteFrames / StyleBoxTexture) with `pixel2d.mjs` + `pixel2d-doctor.mjs` (engine in `engine/`, examples in `examples/`, incl. 128×128 player `player_dawn_lamplighter.pixel2d.json`). (See `Pixel CLI KIT/SKILL.md`)
- **`SpriteStudio/`**: Export-only & QA toolkit — accepts JSON `format: "sprite-agent"` and legacy `pixel-art-studio` `source.json` / `atlas.json` in `sprite-ai.mjs build` (PNG sheets, GIFs, Godot 4 packs; old 2D cutout rig has been removed in favor of `Rig3D/`). `*.ascii.json` is accepted by `sprite-ai.mjs review` and VideoStudio ASCII layers, **not** by `sprite-ai.mjs build`. Pixel2D output does not go through `build` (it already exports Godot `.tres` itself). (See `SpriteStudio/AGENTS.md`)
- **`Rig3D/`**: Pure Node.js 3D FK skeleton → 2.5D Z-buffer cel-shaded pixel-art rasterizer (post-pass selective 1px outline, 8-dir turnaround, optional material ID masks, clip GIFs, atlas, and Godot 4 `.tres`/`.tscn`/`.asset.json`). The standard player character is `Rig3D/presets/player_wasteland_clean.rig3d.json`. (See `Rig3D/SKILL.md`)
- **`VideoStudio/`**: Builds declarative JSON videos & **AI-constructed gameplay stages** (`parallax`, `tilemap`, `particles`, `damage_text`, `hud`, `camera.follow`, `flash`), single-pass MP4+GIF encoding (`--no-gif` supported), multi-track audio (`BGM + SFX`, probed `fadeOut`, no `-shortest`), EN-default bilingual captions (`en` / `vi` / `both`), per-shot dependency caching with auto-pruning (`--cache`), `vo-pack` (`cues` + `add_vo.py`), and `mux-vo` (`-c:v copy` + ducking + `-14 LUFS`). (See `VideoStudio/AGENTS.md`)

## One-command 3-target export (`bundle.mjs`)
```sh
# Draft preview (fast on mobile / Termux):
node bundle.mjs .video-work/project.video.json --out ./dist --draft --cache --json

# Final export (Godot 4 + TikTok 1080x1920 + YouTube 1920x1080 + VO packs):
node bundle.mjs .video-work/project.video.json --out ./dist --targets godot,tiktok,youtube --no-gif --cache --json
```
Optional flags: `--yt-720p` (YouTube 1280×720 for lighter mobile export), `--lang en|vi|both`, `--lufs -14`, `--scale 2`.

Inside `project.video.json`, shots can use `"only": ["tiktok"]` or `"only": ["youtube"]` to skip/keep platform-specific shots, and optional `variants: { tiktok: { caption, hashtags }, youtube: { caption, hashtags } }` for `caption.txt`.

## Step-by-step workflow
1. **Option A — Pixel2D v2 2D assets (`Pixel CLI KIT/`)** (tilesets, icons, props, UI, custom rows):
   - Start from a built-in recipe (`sword`, `potion`, `campfire`, …) or a spec in `Pixel CLI KIT/examples/` (`kind`: `sprite` with `recipe` / `rows` / `shapes`, `autotile`, `ui9slice`). Discover recipes, params, palettes, themes:
   ```sh
   node "Pixel CLI KIT/pixel2d.mjs" catalog --json
   ```
   - Audit with `node "Pixel CLI KIT/pixel2d.mjs" doctor <spec.pixel2d.json> --json` (standalone: `pixel2d-doctor.mjs <spec.pixel2d.json> --json`), auto-fix with `pixel2d.mjs fix <spec> --out <fixed.json> --json`, assemble variants with `pixel2d.mjs assemble --template a.json --palette rpg_16bit --patch p.json --out out.json --json`.
   - Render + export Godot 4 into `./<name>/`:
   ```sh
   node "Pixel CLI KIT/pixel2d.mjs" render "Pixel CLI KIT/examples/campfire.pixel2d.json" --out .sprite-work/campfire --scale 4 --godot --critique --json
   ```
   Output: `atlas.png`, `preview.png` (or `preview_3x3.png` / `preview_ui.png`), `preview.gif` (animated), `variants.png` (autotile), `pixel2d.json`, and Godot 4 `sprite.tres` / `tileset.tres` / `stylebox.tres` (`--godot`). PNG/atlas outputs can be embedded directly in `VideoStudio` as static PNG or spritesheet assets. Example character: `Pixel CLI KIT/examples/player_dawn_lamplighter.pixel2d.json` (128×128, doctor 98/100 S) → rendered deliverable in `player_dawn_lamplighter/`.
2. **Option B — ASCII / legacy sprites (`SpriteStudio/`)**:
   - Review ASCII JSON (motion lint + hints; also usable directly as VideoStudio ASCII assets):
   ```sh
   node SpriteStudio/sprite-ai.mjs review .sprite-work/hero.ascii.json --json
   ```
   - Export Godot 4 pack + GIFs from JSON `format: "sprite-agent"` or legacy `pixel-art-studio` `source.json` / `atlas.json` (ASCII is not accepted by `build`):
   ```sh
   node SpriteStudio/sprite-ai.mjs build .sprite-work/hero.asset.json --out .video-work/hero_pack --scale 2
   ```
3. **Option C — Multi-angle 3D-to-2.5D character (`Rig3D/`)**:
   ```sh
   node Rig3D/rig3d.mjs render Rig3D/presets/fisherman_alabaster.rig3d.json --out .sprite-work/fisherman_3d --size 64 --masks --godot --json
   ```
4. **Step 2 (`VideoStudio/`)**: review, storyboard, and build:
   ```sh
   node VideoStudio/video-ai.mjs review .video-work/project.video.json --json
   node VideoStudio/video-ai.mjs storyboard .video-work/project.video.json --out .video-work/board.png
   node VideoStudio/video-ai.mjs build .video-work/project.video.json --out ./dist-video --format auto --vo-pack --cache
   ```
5. **Step 3 (optional VO mux)**: run `python3 add_vo.py` inside `dist/tiktok/` or `dist/youtube/` (auto `edge-tts` + `ffmpeg -c:v copy` ducking `-14 LUFS`), or:
   ```sh
   node VideoStudio/video-ai.mjs mux-vo ./dist-video/<name>.mp4 voiceover.wav --out ./dist-video/<name>_vo.mp4 --lufs -14
   ```
6. **Keep tool folders clean**: scratch files go in `.sprite-work/` / `.video-work/` and are removed after delivery.
7. **Device presets**:
   - Mobile / fast draft: `9_16_fast` (`540×960@15fps`), `16_9_360p_fast` (`640×360@15fps`), or `pixel_4x` (use `--cache` and `--no-gif` for faster MP4 builds).
   - PC / final export: `9_16_short` (`1080×1920@30fps`), `16_9_720p` (`1280×720@24fps`), or `16_9_1080p` (`1920×1080@30fps`).
8. **Visual inspection**: always inspect `preview_8dir.png` / `preview*.png` / `storyboard.png` (or `cover.png` / `shot-render.mjs`) before delivery.

## Kiểm tra sức khỏe toàn bộ Studio
Sau khi sửa bất kỳ tool/template/docs nào, chạy một lệnh và chỉ giao khi ra `SELFTEST OK`:
```sh
node selftest.mjs
```
Gồm: selftest của `Pixel CLI KIT` (`pixel2d.mjs`) + `SpriteStudio` + `Rig3D` + `VideoStudio`, review sạch mọi template video ở `en`/`vi`/`both`, và bundle thử (Godot + YouTube).

## Bàn giao asset cho agent làm game (bắt buộc)
- Agent video: `bundle.mjs ... --targets godot` tự tạo `<out>/godot_handoff/`. Làm tay: `node handoff.mjs pack <thư_mục_pack...> --out ./godot_handoff` (với `Rig3D` phải build bằng `rig3d.mjs render ... --godot`).
- Chỉ giao khi lệnh trả `"ok":true`. Giao nguyên thư mục `godot_handoff/`; không chép lẻ file từ `godot/`.
- Agent game: đọc `godot_handoff/GAME_AGENT.md`.
