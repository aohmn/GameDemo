# Sprite Studio — Export & Godot Handoff CLI

> **Vẽ là `PixelArtStudio` → Xuất là `SpriteStudio`.**
> Toàn bộ phần vẽ sprite cũ (`make.mjs`, `ascii2sprite.mjs`, `presets/templates/`) đã được gỡ bỏ.
> Khâu vẽ thực hiện bằng `../PixelArtStudio/` (xem `../PixelArtStudio/SKILL.md`), sau đó đưa `source.json` hoặc `atlas.json` vào `SpriteStudio` để kiểm tra và xuất Godot 4 pack / GIF / rig.

## Rules
- Tool CLI không được tạo nháp hoặc export trong thư mục Sprite Studio. Chạy từ project game và để file trung gian trong `.sprite-work/`.
- Chỉ AI CLI thao tác tool; người dùng nhận asset cuối.
- Sửa tool xong chạy `node "$TOOL/sprite-ai.mjs" selftest` (phải ra `SELFTEST OK`).

## Read only what the task needs

| Task | Read |
|---|---|
| Export từ `pixel-art-studio` (`source.json` / `atlas.json`) sang Godot 4 + GIF | `node "$TOOL/sprite-ai.mjs" build <source.json|atlas.json> --out <dir> [--scale N]` |
| Rig parts, pivots, multi-angle | `docs/rig-workflow.md` + `presets/rigs/` |
| Godot export | `docs/godot-export.md` |

## CLI path

- Relative output paths are based on the folder where the CLI command is run, not on `$TOOL` or the input file's folder.
- Default one-command delivery từ `pixel-art-studio`:
  `node "$TOOL/sprite-ai.mjs" build .sprite-work/source.json --out ./asset --scale 2`
- QA + preview: `node "$TOOL/sprite-check.mjs" .sprite-work/asset.json --json` and `--png .sprite-work/sheet.png`
- Rig build: `rig-build.mjs --blueprint presets/rigs/humanoid_15bone.json --parts .sprite-work/parts --anims presets/rigs/humanoid_15bone.anims.json --out .sprite-work/rig_out --godot --json`
- Selftest: `node "$TOOL/sprite-ai.mjs" selftest`
