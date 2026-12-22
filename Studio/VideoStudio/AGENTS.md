# Video Studio 2.0 — AI CLI quick index

## Rules
- **0 npm dependencies** — pure Node.js built-ins; runs on both **mobile (Termux)** and **PC**.
- Never write scratch/output files inside `VideoStudio/`. Use `.video-work/` and clean up after delivery.
- **`lang` defaults to `"en"`** (English). Use `--lang vi` for Vietnamese (full stacked diacritics supported in `lib/font.mjs`) or `--lang both` for bilingual stacked captions (`en` + `vi`).
- **Two-tool / 3-target pipeline**: Use `../bundle.mjs` for one-command **Godot + TikTok + YouTube** export. When building manually, run `../SpriteStudio/` (`sprite-ai.mjs`) or `../Rig3D/` (`rig3d.mjs`) first, then reference the real outputs in `VideoStudio/`.
- `ffmpeg` is optional: when present, exports `.mp4`/`.webm` with single-pass optional GIF capture, multi-track BGM/SFX mixing (`apad`/`atrim`, probed `fadeOut`, **never `-shortest`**) and `loudnorm=-14`; otherwise exports `.gif`, `_storyboard.png`, `vo_script.json/.md`, and `.report.json`.
- Use `--cache` when iterating on multi-shot videos: cache hashes only assets used by each shot and auto-prunes old `.bin.gz` files (`--cache-max-mb 256`).

## Format presets
`9_16_short` (`1080×1920@30`), `9_16_fast` (`540×960@15`), `16_9_1080p` (`1920×1080@30`), `16_9_720p` (`1280×720@24`), `16_9_360p_fast` (`640×360@15`), `1_1_square`, `pixel_4x`.

## Read only what the task needs
| Task | Read |
|---|---|
| End-to-end AI CLI workflow + VO muxing | `docs/ai-workflow.md` |
| Schema `*.video.json`, gameplay layers, audio, `lang` | `docs/schema-timeline.md` |
| SpriteStudio / Rig3D (`ascii`, `sheet`, `rig3d.json`) handoff | `docs/sprite-bridge.md` |
| AI-constructed gameplay stage template | `presets/templates/gameplay_stage.video.json` |
| Tool showcase template (bilingual EN/VI) | `presets/templates/showcase_tool.video.json` |

## CLI commands
- `node "$VTOOL/video-ai.mjs" review <file.video.json> [--lang en|vi|both] [--preset <fmt>] [--target tiktok|youtube] [--json]`
- `node "$VTOOL/video-ai.mjs" storyboard <file.video.json> [--lang en|vi|both] [--preset <fmt>] [--out .video-work/board.png]`
- `node "$VTOOL/video-ai.mjs" vo-script <file.video.json> [--lang en|vi|both] [--out ./dist-video]`
- `node "$VTOOL/video-ai.mjs" vo-pack <file.video.json> [--lang en|vi|both] [--out ./dist-video] [--lufs -14]`
- `node "$VTOOL/shot-render.mjs" <file.video.json> --shot s02 --out .video-work/s02.png`
- `node "$VTOOL/video-ai.mjs" build <file.video.json> --out ./dist-video --format auto [--preset <fmt>] [--target tiktok|youtube] [--no-gif] [--vo-pack] [--lang en|vi|both] [--cache] [--cache-max-mb 256]`
- `node "$VTOOL/video-ai.mjs" mux-vo video.mp4 voice.wav [--bgm bgm.wav] --out out_vo.mp4 --lufs -14`
- `node "$VTOOL/video-ai.mjs" selftest`
