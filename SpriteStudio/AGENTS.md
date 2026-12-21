# Sprite Studio 3.0 — AI CLI quick index

## Rules
- Tool CLI không được tạo nháp hoặc export trong thư mục Sprite Studio. Chạy từ project game và để file trung gian trong `.sprite-work/`.
- Chỉ AI CLI thao tác tool; người dùng nhận asset cuối, không cần mở giao diện Sprite Studio.
- Ưu tiên ASCII grid cho pixel art; vector JSON chỉ khi cần gradient/VFX/nhiều layer. Animation: dùng rig + anim preset, KHÔNG vẽ lại từng frame; sprite ASCII thì frame sau copy frame trước, chỉ sửa phần chuyển động.
- Tool là AI CLI-only; không có giao diện người dùng hay HTML build. Sửa CLI/preset/docs thì kiểm tra lệnh liên quan.

## Read only what the task needs

| Task | Read |
|---|---|
| AI asset workflow / prompt / QA | `docs/ai-workflow.md` |
| Pixel-art art direction / polish / animation feel | `docs/ai-art-direction.md` |
| ASCII geometry/animation feedback | `node "$TOOL/sprite-ai.mjs" review file.ascii.json --json` |
| Pixel character starter | `presets/templates/ascii_hero_sample.json` |
| Shape, schema, skeleton, drawing commands | `docs/schema-commands.md` |
| Asset proportions / tree / foliage / tile | `docs/asset-guides/world.md` |
| UI / VFX | `docs/asset-guides/ui-vfx.md` |
| Character / animation | `docs/asset-guides/characters.md` |
| Modular / Asset Pack | `docs/asset-guides/modular-pack.md` |
| Rig parts, pivots, multi-angle | `docs/rig-workflow.md` + matching preset in `presets/rigs/` |
| Godot export | `docs/godot-export.md` |
| Advanced vector character | `presets/templates/char_alabaster_12bone.json` |

## CLI path

- Relative output paths are based on the folder where the CLI command is run, not on `$TOOL` or the input file's folder.
- Default one-command delivery: `node "$TOOL/sprite-ai.mjs" build .sprite-work/asset.ascii.json` (Godot 4 pack + animated GIF per clip under `./asset/`; use `--out assets/sprites/asset` to choose a different path).
- Manual split pipeline only for debugging: `ascii2sprite.mjs` → `sprite-check.mjs`.
- ASCII feedback before conversion: `node "$TOOL/sprite-ai.mjs" review .sprite-work/asset.ascii.json --json` (gợi ý + kiểm chuyển động: `FRAME_FROZEN/LOOP_DUP/FRAME_POP/FOOT_DRIFT...`, mỗi lỗi kèm cách sửa; sửa 1 nhóm mã/vòng).
- QA + preview: `node "$TOOL/sprite-check.mjs" .sprite-work/asset.json --json` and `--ascii 1 --png .sprite-work/sheet.png`
- Rig build: `rig-build.mjs --init` tạo `bundle.parts.json` (vẽ cả nhân vật trong 1 file), rồi build kèm `--anims`; ra GIF từng clip + `issues[]`. Giữ `--parts`/`--out` trong `.sprite-work/`.
- Sửa tool/preset xong chạy `node "$TOOL/sprite-ai.mjs" selftest` (phải ra `SELFTEST OK`). `--json` của mọi lệnh là 1 dòng nén, đọc `issues[]`.
- Inspect flags: `node "$TOOL/sprite-check.mjs" --help` · presets: `--list-presets`.

## Pixel-art quality gates

- ≥4px margin except UI/tile; no stray edge pixels; ΔL* ≥8 across shadow/base/highlight.
- Character feet touch `anchor.y`; keep animation frames aligned (không có `FOOT_DRIFT`/`LOOP_DUP`/`FRAME_FROZEN`). Tile must tile cleanly in 3×3.
- Character ≤24 colors; tree/rock/animal/clothing/prop ≤32; fishing rod/line ≤12. UI ≤40. Ignore limits for `semi-hd`, VFX, water, lighting.
- Open the PNG preview and inspect visually; zero checker errors does not replace visual review. Keep final assets/source only and remove `.sprite-work/`.
