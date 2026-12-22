# SpriteStudio — Export & Godot Handoff CLI

> **Tileset/icon/prop/UI 2D → `../Pixel CLI KIT/` (Pixel2D, xuất Godot 4 trực tiếp). Khung xương 3D/2.5D đa góc → `../Rig3D/`.**
> Toàn bộ phần vẽ sprite cũ (`make.mjs`, `ascii2sprite.mjs`, `presets/templates/`) và hệ thống rig cắt ghép 2D cũ (`rig-build.mjs`, `lib/rig.mjs`, `RigCharacter.gd`, `presets/rigs/`) đã được gỡ bỏ.
> `SpriteStudio` là toolkit export-only & QA: review ASCII JSON, xuất Godot 4 pack + GIF từ JSON `sprite-agent` hoặc `source.json` / `atlas.json` legacy `pixel-art-studio`; `Pixel2D` xem `../Pixel CLI KIT/SKILL.md`, rig 3D xoay góc tự động xem `../Rig3D/SKILL.md`.
> Lưu ý đầu vào `sprite-ai.mjs build`: chỉ nhận JSON `format: "sprite-agent"` hoặc `source.json` / `atlas.json` legacy `pixel-art-studio`; file `*.ascii.json` chỉ dùng được với `sprite-ai.mjs review` và layer ASCII của VideoStudio, **không** truyền trực tiếp vào `build`. Output của `../Pixel CLI KIT/` (`pixel2d.json` + `.tres`) không đi qua `build`.

## Rules
- Tool CLI không được tạo nháp hoặc export trong thư mục SpriteStudio. Chạy từ project game và để file trung gian trong `.sprite-work/`.
- Chỉ AI CLI thao tác tool; người dùng nhận asset cuối.
- Sửa tool xong chạy `node "$TOOL/sprite-ai.mjs" selftest` (phải ra `SELFTEST OK`).

## Read only what the task needs

| Task | Read |
|---|---|
| Export từ JSON `sprite-agent` hoặc `source.json`/`atlas.json` legacy sang Godot 4 + GIF | `node "$TOOL/sprite-ai.mjs" build <asset.json|source.json|atlas.json> --out <dir> [--scale N]` |
| Review ASCII JSON (không build) | `node "$TOOL/sprite-ai.mjs" review <file.ascii.json> [--json] [--full]` |
| Tileset/icon/prop/UI 2D xuất Godot 4 trực tiếp (Pixel2D) | `../Pixel CLI KIT/SKILL.md` |
| Dựng khung xương 3D → 2.5D pixel art đa hướng | `../Rig3D/SKILL.md` |
| Godot export | `docs/godot-export.md` |

## CLI path

- Relative output paths are based on the folder where the CLI command is run, not on `$TOOL` or the input file's folder.
- Default one-command delivery từ JSON `sprite-agent` (hoặc legacy `source.json`/`atlas.json`):
  `node "$TOOL/sprite-ai.mjs" build .sprite-work/hero.asset.json --out ./asset --scale 2`
- QA + preview: `node "$TOOL/sprite-check.mjs" .sprite-work/asset.json --json` and `--png .sprite-work/sheet.png`
- Selftest: `node "$TOOL/sprite-ai.mjs" selftest`
