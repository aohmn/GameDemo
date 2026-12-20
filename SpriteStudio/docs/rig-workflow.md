# Quy trình vẽ bộ phận rời & dựng Rig (`rig-build.mjs`)

Thay vì bắt AI nhồi toàn bộ nhân vật + nhiều frame animation vào 1 file JSON khổng lồ, quy trình này chia nhỏ thành từng mảnh rời (học theo hướng quản lý bộ phận & tráo góc của *Alabaster Dawn* / *SpriteLoop*), nhẹ RAM trên Android CLI và dễ sửa từng khớp.

## Quy tắc thư mục (tránh xả rác vào tool)
- **KHÔNG** tạo `parts/` hay `rig_out/` bên trong thư mục **Sprite Studio**.
- Luôn chạy từ **thư mục gốc dự án game**, đặt toàn bộ file trung gian vào `.sprite-work/` (ví dụ `.sprite-work/parts/` và `.sprite-work/rig_out/`). Xong việc chuyển file cuối sang `assets/` rồi xóa `.sprite-work/`.

## Bộ xương chuẩn & Animation làm sẵn (`presets/rigs/`)
AI CLI không cần tự nghĩ tọa độ xương hay tự viết animation lại từ đầu — chỉ cần đọc đúng 1 blueprint, vẽ từng mảnh theo `drawHint`/`size`/`pivot`, rồi chạy `rig-build.mjs`:
- **`presets/rigs/humanoid_15bone.json`** + **`humanoid_15bone.anims.json`**: khung đầy đủ **15 khớp phân cấp** (tóc trước/sau, áo choàng 2 đoạn, váy, đùi–cẳng chân, tay trên–cẳng tay–vũ khí/khiên) cho nhân vật chính mượt kiểu 3D (`idle`, `walk`, `run`, `attack`, `jump`, `cast`, `fishing_cast`, `fishing_idle`, `fishing_bite`, `fishing_reel`).
- **`presets/rigs/humanoid_7bone.json`** + **`humanoid_7bone.anims.json`**: khung gọn **7 mảnh** cho NPC phụ/lính/dân làng (ít token: `idle`, `walk`, `run`, `attack`).
- **`presets/rig_blueprint_hd2d.json`**: mẫu rút gọn cũ vẫn giữ để tương thích ngược.

## 3 bước làm việc

1. **Chốt `blueprint.json`** (ưu tiên dùng sẵn trong `presets/rigs/`):
   - Khóa chung `palette`, kích thước `canvas`, điểm `anchor`, danh sách `parts` (`size`, `pivot`, `offset`, `z`, `parent`) và `angles` (`S`, `SE`, `E`, `NE`, `N` — tự lật thành `SW`, `W`, `NW`).
2. **Vẽ từng mảnh nhỏ rời** vào `.sprite-work/parts/` trong dự án game:
   - **Cách nhanh nhất (1 lệnh duy nhất)**: vẽ từng mảnh dạng lưới ký tự `.sprite-work/parts/<part>_<angle>.ascii.json` — `rig-build.mjs` **đọc trực tiếp** (tự kế thừa `palette` từ blueprint), KHÔNG cần gọi `ascii2sprite.mjs` từng mảnh!
   - Vẫn hỗ trợ viết trực tiếp **`.sprite-work/parts/<part>_<angle>.json`** (lệnh vẽ đặt trong `frames[0].layers[0].commands`) hoặc **`.sprite-work/parts/<part>_<angle>.png`**.
   - Nếu mới dựng tạo hình gốc, có thể vẽ trước `<part>.json` hoặc `<part>_S.json` rồi bổ sung dần các góc `SE/E/NE/N`.
3. **Chạy 1 lệnh đóng gói từ thư mục gốc dự án game**:
   ```bash
   TOOL="/duong/dan/toi/Sprite Studio"
   node "$TOOL/rig-build.mjs" \
     --blueprint "$TOOL/presets/rigs/humanoid_15bone.json" \
     --parts .sprite-work/parts \
     --out .sprite-work/rig_out \
     --preview-pose \
     --godot \
     --json
   ```

## File đầu ra trong `.sprite-work/rig_out/`
- **`atlas.png`**: ảnh texture atlas xếp gọn mọi mảnh bộ phận (tự `auto-trim` vùng rỗng và `dedupe` mảnh trùng pixel; tắt bằng `--no-trim` / `--no-dedupe`).
- **`rig.json`**: metadata `parts`, `pivot`, `trimOffset`, `offset`, `zByAngle`, `angleMap` và `region_rect` (v1.1).
- **`preview_assembly.png`**: bản lắp ráp hoàn chỉnh cả 8 hướng kèm nhãn hướng (`S/SE/E/NE/N/SW/W/NW`), **chấm đỏ `pivot` từng khớp** và **vạch xanh `anchor`** để soi trực quan bằng mắt.
- **`preview_poses.png`** (khi thêm `--preview-pose` hoặc `--poses <file.json>`): ảnh test xoay thử khớp (idle/step/swing) ở các góc chính để phát hiện hở khớp hoặc rách viền trước khi bàn giao.
- **`RigPartBillboard.gd`** (khi thêm `--godot`): script gắn lên `Sprite3D` tự tráo 8 hướng theo camera, giữ chuẩn `pivot`/`trimOffset` khi `flip_h` và tự đổi chiều sâu `sorting_offset` theo `zByAngle`.
- **`RigAssembly.tscn`** (khi thêm `--godot`): scene Godot 4 lắp sẵn cây xương cha–con (`parent→child`) với `pixel_size` và tự sinh `AnimationPlayer` khi truyền `--anims` (tùy chỉnh qua `--pixel-size`).

## Kiểm lỗi tự động cho AI CLI (`--json`)
Trình đóng gói trả về mảng `issues[]` kèm `suggestion` sửa đúng số:
- `EMPTY_PART`, `SIZE_MISMATCH`, `PIVOT_OUT_OF_BOUNDS`, `PIVOT_OFF_PIXEL`, `EDGE_CLIP`, `JOINT_GAP`.
