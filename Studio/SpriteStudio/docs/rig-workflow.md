# Quy trình vẽ bộ phận rời & dựng Rig (`rig-build.mjs`)

Thay vì bắt AI nhồi toàn bộ nhân vật + nhiều frame animation vào 1 file JSON khổng lồ, quy trình này chia nhỏ thành từng mảnh rời (học theo hướng quản lý bộ phận & tráo góc của *Alabaster Dawn* / *SpriteLoop*), nhẹ RAM trên Android CLI và dễ sửa từng khớp.

## Quy tắc thư mục (tránh xả rác vào tool)
- **KHÔNG** tạo `parts/` hay `rig_out/` bên trong thư mục **Sprite Studio**.
- Luôn chạy từ **thư mục gốc dự án game**, đặt toàn bộ file trung gian vào `.sprite-work/` (ví dụ `.sprite-work/parts/` và `.sprite-work/rig_out/`). Xong việc chuyển file cuối sang `assets/` rồi xóa `.sprite-work/`.

## Bộ xương chuẩn & Animation làm sẵn (`presets/rigs/`)
AI CLI không cần tự nghĩ tọa độ xương hay tự viết animation lại từ đầu — chỉ cần đọc đúng 1 blueprint, vẽ từng mảnh theo `drawHint`/`size`/`pivot`, rồi chạy `rig-build.mjs`:
- **`presets/rigs/humanoid_15bone.json`** + **`humanoid_15bone.anims.json`**: khung đầy đủ **15 khớp phân cấp** (tóc trước/sau, áo choàng 2 đoạn, váy, đùi–cẳng chân, tay trên–cẳng tay–vũ khí/khiên) cho nhân vật chính mượt kiểu 3D (`idle`, `walk`, `run`, `attack`, `jump`, `cast`, `fishing_cast`, `fishing_idle`, `fishing_bite`, `fishing_reel`).
- **`presets/rigs/humanoid_7bone.json`** + **`humanoid_7bone.anims.json`**: khung gọn **7 mảnh** cho NPC phụ/lính/dân làng (ít token: `idle`, `walk`, `run`, `attack`).

## 3 bước làm việc

1. **Chốt `blueprint.json`** (ưu tiên dùng sẵn trong `presets/rigs/`):
   - Khóa chung `palette`, kích thước `canvas`, điểm `anchor`, danh sách `parts` (`size`, `pivot`, `offset`, `z`, `parent`) và `angles` (`S`, `SE`, `E`, `NE`, `N` — tự lật thành `SW`, `W`, `NW`).
2. **Vẽ từng mảnh nhỏ rời** vào `.sprite-work/parts/` trong dự án game:
   - **Rẻ token nhất — 1 file cho cả nhân vật**: chạy `node "$TOOL/rig-build.mjs" --blueprint <bp> --parts .sprite-work/parts --init` → tạo `bundle.parts.json` (khung trống đúng `size` từng mảnh) và in bảng `id size pivot cha | gợi ý vẽ` + bảng màu 1 ký tự. Chỉ cần điền `rows` (`.`=trong suốt) rồi chạy bước 3. Khóa `"<id>"` dùng chung mọi góc; thêm `"<id>_<góc>"` (vd `head_E`) để vẽ riêng góc đó. Vẽ góc `S` trước, xem ổn mới thêm góc khác.
   - Hoặc vẽ từng mảnh `.sprite-work/parts/<part>_<angle>.ascii.json` (đọc trực tiếp, tự kế thừa `palette`; ưu tiên: file riêng góc > bundle riêng góc > file chung > bundle chung).
   - Vẫn hỗ trợ viết trực tiếp **`.sprite-work/parts/<part>_<angle>.json`** (lệnh vẽ đặt trong `frames[0].layers[0].commands`) hoặc **`.sprite-work/parts/<part>_<angle>.png`**.
   - Nếu mới dựng tạo hình gốc, có thể vẽ trước `<part>.json` hoặc `<part>_S.json` rồi bổ sung dần các góc `SE/E/NE/N`.
3. **Chạy 1 lệnh đóng gói từ thư mục gốc dự án game**:
   ```bash
   TOOL="/duong/dan/toi/Sprite Studio"
   node "$TOOL/rig-build.mjs" \
     --blueprint "$TOOL/presets/rigs/humanoid_15bone.json" \
     --parts .sprite-work/parts \
     --anims "$TOOL/presets/rigs/humanoid_15bone.anims.json" \
     --out .sprite-work/rig_out \
     --godot \
     --json
   ```

## File đầu ra trong `.sprite-work/rig_out/`
- **`atlas.png`**: ảnh texture atlas xếp gọn mọi mảnh bộ phận (tự `auto-trim` vùng rỗng và `dedupe` mảnh trùng pixel; tắt bằng `--no-trim` / `--no-dedupe`).
- **`rig.json`** (v1.2): metadata `parts` (`parent`, `joint` = tọa độ khớp trên canvas, `pivot`, `trimOffset`, `offset`, `zByAngle`, `regions[góc].rect/joint/pivot/offset`), `order` (cha trước con), `angleMap`, `clips` (pose từng frame) và `sheets`.
- **`preview_assembly.png`**: bản lắp ráp hoàn chỉnh cả 8 hướng kèm nhãn hướng (`S/SE/E/NE/N/SW/W/NW`), **chấm đỏ `pivot` từng khớp** và **vạch xanh `anchor`** để soi trực quan bằng mắt.
- **`preview_poses.png`** (khi thêm `--preview-pose` hoặc `--poses <file.json>`): ảnh test xoay thử khớp (idle/step/swing) ở các góc chính để phát hiện hở khớp hoặc rách viền trước khi bàn giao. Ghép **xương cha→con thật**: xoay `thighL` thì `shinL` đi theo, xoay quanh đúng khớp của nó (giống engine `skeleton`/`pose`).
- **`RigPartBillboard.gd`** (khi thêm `--godot`): script gắn lên `Sprite3D` tự tráo 8 hướng theo camera, giữ chuẩn `pivot`/`trimOffset` khi `flip_h` và tự đổi chiều sâu `sorting_offset` theo `zByAngle`.
- **`RigAssembly.tscn`** (khi thêm `--godot`): scene Godot 4 lắp sẵn cây xương cha–con (`parent→child`) với `pixel_size` và tự sinh `AnimationPlayer` khi truyền `--anims` (tùy chỉnh qua `--pixel-size`).

## Kiểm lỗi tự động cho AI CLI (`--json`)
`--json` in **1 dòng JSON nén**: `{ok, parts, clips, files, issueCount, issues[]}`; mỗi issue là chuỗi ngắn `W MÃ mảnh góc: lỗi -> cách sửa bằng số` (cắt 12 dòng đầu, thêm `--full` để xem đủ). Mã lỗi:
- Mảnh: `EMPTY_PART`, `SIZE_MISMATCH`, `PIVOT_OUT_OF_BOUNDS`, `PIVOT_OFF_PIXEL`, `EDGE_CLIP`, `JOINT_GAP`.
- Clip (kiểm chuyển động, mỗi góc xem thử): `CLIP_FLOATING` (mảnh tách rời lúc xoay), `FOOT_DRIFT` (chân nhấp nhô/trượt — kèm số px cần dịch `torso translate y`), `FOOT_OFF_ANCHOR`, `BODY_JUMP`, `FRAME_FROZEN`, `LOOP_DUP`.
Sửa đúng 1 nhóm mã mỗi vòng rồi chạy lại.

## Animation & preview (ghép xương thật)
`--anims <file.anims.json>` không chỉ xuất `AnimationPlayer` mà còn **nướng thành frame** (`--fps N`, mặc định 12) để xem ngay trên điện thoại, không cần Godot:
- `preview_<clip>.png`: mỗi clip 1 ảnh, hàng = góc `--anim-angles` (mặc định `S,E`), cột = frame. Con luôn bám cha, xoay quanh khớp.
- `--sheets` → `sheet_<clip>.png`: hàng = 8 góc (SW/W/NW tự lật gương), cột = frame — dùng thẳng như sprite sheet 2D nếu muốn.
- `preview_<clip>_<góc>.gif` (mặc định, tắt bằng `--no-gif`): ảnh động chạy thật cho người xem; AI nên xem `preview_<clip>.png` (dãy frame) và đọc `issues[]`.
- Vẽ đệm khớp tròn (ellipse r≈3) quanh pivot của mảnh con và chồng mảnh 2–3px để khỏi `CLIP_FLOATING`.
- Sửa tool/preset xong: `node "$TOOL/sprite-ai.mjs" selftest` (7 phép thử, in `SELFTEST OK`).

Định dạng clip chấp nhận được:
- `.anims.json` có sẵn (`keyframes` hoặc `tracks`+`fn`).
- Hoặc ghi `clips` ngay trong blueprint theo cú pháp pose của engine: `{"walk": {"fps": 8, "loop": true, "frames": [{"pose": {"thighL": 28, "torso": {"translate": [0,1]}}}]}}` hoặc `"keys": [{"t":0,"pose":{...}}, ...]` + `"length": 8` (tự nội suy giữa các key). Tên `walk@S` / `walk@N` = bản riêng cho góc đó (chính diện/quay lưng thường nhấc chân thay vì xoay chân).

## Khớp khác chỗ theo góc nhìn (`byAngle`)
Ở góc nghiêng (E/NE) vai và hông không nằm cùng vị trí với góc chính diện. Thêm vào mảnh trong blueprint: `"byAngle": {"E": {"offset": [25,23], "pivot": [7,3]}}` — chỉ đè `offset`/`pivot` cho góc đó; `JOINT_GAP`, preview và Godot đều dùng giá trị theo góc.

## Godot 4: dùng `RigCharacter.gd` (khuyên dùng)
`--godot` xuất thêm `RigCharacter.gd`: gắn lên 1 `Node3D`, đặt `rig_json_path = res://rig.json` (để `atlas.png` cạnh `rig.json`; thêm `*.json` vào Export → Resources → Filters). Script tự dựng cây xương `Node3D` + `Sprite3D` từ `rig.json`, tự chọn 8 góc theo camera, chạy clip (`play("walk")`), lật gương đúng cho W/SW/NW (vị trí khớp và chiều xoay cùng lật), không dùng billboard trên từng mảnh nên xoay khớp không bị méo. Thấy trái/phải bị ngược thì bật `swap_sides`.
- `RigAssembly.tscn` + `RigPartBillboard.gd` là bản cũ: mỗi `Sprite3D` bật billboard nên xoay khớp có thể méo, và ở góc W/SW/NW chỉ lật ảnh từng mảnh (không lật vị trí/chiều xoay xương con). Chỉ dùng cho rig tĩnh.
- Lưu ý: `RigCharacter.gd` đã qua kiểm cú pháp GDScript nhưng chưa chạy thử trong Godot — chạy thử 1 clip ở 2–3 góc trước khi dùng rộng.
