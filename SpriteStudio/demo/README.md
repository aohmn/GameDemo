# Demo Sprite Studio 3.0

Thư mục demo minh hoạ 4 đường xuất của **Sprite Studio 3.0**.
Có thể xem ảnh trực tiếp để soi chất lượng, sau đó xoá cả thư mục `demo/` nếu không cần.

## Xem gì

| Ảnh | Nội dung |
|---|---|
| `out/hero_sheet.png` | Contact sheet nhân vật mẫu `char_alabaster_12bone` (8 frame chạy, 616×640) |
| `out/hero_pack/runner_alabaster_v2_sheet.png` | Sheet game-ready 128×256 (2×4) + `asset.json` + `.tres` + `_assetpack.zip` |
| `out/scene_hero.png` | Thử tỉ lệ cảnh 1280×720 (theme grass): nhân vật đứng trong map mẫu, có thước 1m/1.7m/3m |
| `out/tile_sheet.png` | Tile bờ `edge_grass_river` (lặp ngang liền mạch) |
| `out/rig_15bone/preview_assembly.png` | Ráp rig 15 xương, 8 góc (SW/W/NW gương tự động); chấm đỏ = pivot, dấu `+` xanh = anchor |
| `out/rig_15bone/preview_poses.png` | Xoay thử khớp theo pose |
| `out/rig_15bone/` | `atlas.png`, `rig.json`, `RigPartBillboard.gd`, `RigAssembly.tscn` (Godot 4) |

## Nguồn

- `src/hero_alabaster.json` — mẫu nhân vật HD-2D 8 frame chạy (bản sao từ `presets/templates/`).
- `src/tile_edge_grass_river.json` — tile bờ sông (bản sao từ `presets/templates/`).
- `src/rig_parts/*.json` — 15 mảnh rời (khối màu bo góc) cho rig 15 xương, để test pipeline ráp rig.

Kết quả kiểm tra tự động: `out/hero_check.json`, `out/rig_check.json` (đều `ok: true`, 0 lỗi / 0 issue).

## Lệnh tạo lại (chạy từ thư mục gốc Sprite Studio)

```bash
D=demo

node sprite-check.mjs $D/src/hero_alabaster.json --png $D/out/hero_sheet.png --json
node sprite-check.mjs $D/src/hero_alabaster.json --export-pack $D/out/hero_pack --json
node sprite-check.mjs $D/src/hero_alabaster.json --preview-scene $D/out/scene_hero.png --theme grass
node sprite-check.mjs $D/src/tile_edge_grass_river.json --png $D/out/tile_sheet.png --json
node rig-build.mjs --blueprint presets/rigs/humanoid_15bone.json \
  --parts $D/src/rig_parts --out $D/out/rig_15bone --godot --preview-pose --json
```

Lưu ý định dạng mảnh rig: lệnh vẽ phải nằm trong `frames[0].layers[0].commands`
(viết sai chỗ này sẽ báo `[EMPTY_PART] ... 0 pixel`).
