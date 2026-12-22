# SpriteStudio — Export & Godot Handoff CLI

> **Vẽ là `PixelArtStudio` → Xuất là `SpriteStudio` → Dựng khung xương 3D/2.5D đa góc là `Rig3D`.**
> Toàn bộ phần vẽ sprite cũ (`make.mjs`, `ascii2sprite.mjs`, `presets/templates/`) và hệ thống rig cắt ghép 2D cũ (`rig-build.mjs`, `lib/rig.mjs`, `RigCharacter.gd`, `presets/rigs/`) đã được gỡ bỏ.
> Khâu vẽ thực hiện bằng `../PixelArtStudio/` (xem `../PixelArtStudio/SKILL.md`), khâu rig 3D xoay góc tự động thực hiện bằng `../Rig3D/` (xem `../Rig3D/AGENTS.md`).
> Lưu ý đầu vào `sprite-ai.mjs build`: hiện hỗ trợ `source.json` / `atlas.json` của PixelArtStudio và JSON `format: "sprite-agent"` (kể cả vẽ vector cũ); file `*.ascii.json` chỉ dùng được với `sprite-ai.mjs review` và layer ASCII của VideoStudio, **không** truyền trực tiếp vào `build`.

## Rules
- Tool CLI không được tạo nháp hoặc export trong thư mục SpriteStudio. Chạy từ project game và để file trung gian trong `.sprite-work/`.
- Chỉ AI CLI thao tác tool; người dùng nhận asset cuối.
- Sửa tool xong chạy `node "$TOOL/sprite-ai.mjs" selftest` (phải ra `SELFTEST OK`).

## Read only what the task needs

| Task | Read |
|---|---|
| Export từ `pixel-art-studio` (`source.json` / `atlas.json`) hoặc JSON `sprite-agent` sang Godot 4 + GIF | `node "$TOOL/sprite-ai.mjs" build <source.json|atlas.json|asset.json> --out <dir> [--scale N]` |
| Review ASCII JSON (không build) | `node "$TOOL/sprite-ai.mjs" review <file.ascii.json> [--json] [--full]` |
| Dựng khung xương 3D → 2.5D pixel art đa hướng | `../Rig3D/AGENTS.md` |
| Godot export | `docs/godot-export.md` |

## CLI path

- Relative output paths are based on the folder where the CLI command is run, not on `$TOOL` or the input file's folder.
- Default one-command delivery từ `pixel-art-studio`:
  `node "$TOOL/sprite-ai.mjs" build .sprite-work/source.json --out ./asset --scale 2`
- QA + preview: `node "$TOOL/sprite-check.mjs" .sprite-work/asset.json --json` and `--png .sprite-work/sheet.png`
- Selftest: `node "$TOOL/sprite-ai.mjs" selftest`
