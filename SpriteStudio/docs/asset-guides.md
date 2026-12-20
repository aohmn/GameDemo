# Bí quyết vẽ theo từng loại asset (`sprite-agent`)

Đọc file này khi đang thiết kế hình dáng, tỉ lệ hoặc animation cho một loại asset cụ thể (`tree`, `ui`, `vfx`, `tile`, `character`, `modular`).

## 1. Cây cối & Tán lá (`"kind": "tree"` hoặc `"foliage"`)
- **Dáng bất đối xứng tự nhiên**: không dùng 1 hình tròn đơn điệu; ghép thân chính + rễ bành bằng `capsule` (`points` thuôn dần), đặt gốc chạm `anchor`.
- **Tán lá nhiều tầng (3 lớp)**:
  1. Lớp bóng tán sau (`$leaf_dk`) bằng 3–5 `ellipse`/`path` xếp lệch cụm.
  2. Lớp tán chính (`$leaf_mid`) + `alphaLock` bóng râm góc dưới-phải.
  3. Lớp cụm lá & highlight đỉnh (`scatter` với `shape: "leaf"`, `seed` cố định, `cx/cy/rx/ry` ôm từng cụm tán, ưu tiên phần trên-trái đón sáng).
- Pixel art: `autoOutline: "#191324"`, `shade: false`, `groundShadow: true`. Semi-HD (`"style": "semi-hd"`): tắt `autoOutline` cứng hoặc dùng `celShade` + highlight `gradient: "smooth"`.

## 2. Giao diện UI Game (`"kind": "ui"`)
- Đặt `"autoOutline": false`, `"shade": false`, `"groundShadow": false`.
- **Khung/Nút/Thanh**: dùng `rect` có `r: 4..10`, `outline: "$border"`, `strokeWidth: 1..2`, và `bevel: {"light": "$hi", "dark": "$sh", "size": 1..2}` để tạo cạnh nổi 3D rõ nét; thêm highlight mảnh phía trên và bóng hắt bên trong.
- **9-slice**: khai báo `"designSpec": {"kind": "ui", "slice": [top, right, bottom, left]}` để dùng khung co giãn trong engine game và kiểm tra trực tiếp ở chế độ xem **Co giãn 9-slice (UI)** trong tool HTML.
- **Icon/Thanh máu/Huy hiệu**: dùng `ring`/`arc` cho thanh tròn/đồng hồ, `path` hoặc `ribbon` sắc nét cho biểu tượng kiếm/tim/khiên, xoay trực tiếp bằng `rotate`, căn mép theo bội số `16px`/`32px` khi cần ghép UI grid.

## 3. Hiệu ứng VFX (`"kind": "vfx"`)
- Đặt `"autoOutline": false`, `"shade": false`, `"groundShadow": false`, `"pixelPerfect": false`.
- Dùng nhiều frame (`fps: 12..16`) thể hiện rõ vòng đời: tụ lực -> bùng nổ/chém -> tàn dư tan biến.
- **Vệt chém / Vòng xung kích**: `arc`, `ring` hoặc `ribbon` thuôn nhọn với `startAngle` / `endAngle` trượt góc qua từng frame, kết hợp `"gradient": "smooth"` và `"stops"` RGBA tan dần về `#RRGGBB00`.
- **Phát sáng & Tia lửa**: tách layer ánh sáng riêng có `"blend": "add"` hoặc `"screen"`; rải tia sáng bằng `scatter` (`shape: "diamond"` hoặc `"plus"`, `angleRange`, `opacityRange: [0.3, 1]`).

## 4. Tilemap liền mạch & Dải viền (`"kind": "tile"` hoặc `"tilemap"`)
- Kích thước chuẩn `16×16`, `32×32`, `48×48`, hoặc `64×64`.
- Bắt buộc đặt `"tileable": true`, `"autoOutline": false`, `"shade": false`, `"groundShadow": false`.
- Phủ kín nền bằng `rect` toàn canvas (`x:0, y:0, w:W, h:H`, kết hợp `dither: "bayer4"`/`"bayer2"` hoặc `noise` `pattern: "speckle"|"stone"|"water"` để tạo bề mặt tự nhiên).
- Mọi chi tiết chạm hoặc gần mép (viên gạch, cỏ `scatter` `shape: "blade"`, sỏi `circle`, `noise`, rãnh nước `path`) tự động cuộn qua mép đối diện nhờ `"tileable": true`.
- Chạy `sprite-check` (kiểm tra cả alpha lẫn độ lệch màu RGB giữa 2 mép đối diện) phải không có cảnh báo `mép tile chưa khớp`, và kiểm tra lại trong HTML ở chế độ **Lặp Tile 3×3**.
- **Dải viền chuyển tiếp 1 cạnh (`edge_*`, `"tileMode": "x"`)**: tham khảo 3 mẫu sẵn trong `presets/templates/edge_grass_dirt.json`, `edge_grass_river.json`, `edge_grass_pond.json` (tự khớp trái–phải, chống cảm giác đường dán băng keo / bờ sông cắt thước kẻ).

## 5. Nhân vật & Animation (`"kind": "character"`)
- **Tỷ lệ vàng theo kích thước canvas** (trong HTML có sẵn lưới **Tỉ lệ người: 3 đầu / 4 đầu / 6 đầu** kèm vạch Vai–Eo–Hông–Gối–Đáy chân; luôn chừa lề ≥ 4px mỗi phía, chân chạm đúng `anchor.y`):
  - **Chibi / Pixel Hero (`48×48` hoặc `64×64`, ~3 đầu)**: Đầu chiếm 33–40% chiều cao (rộng hơn thân để dễ đọc mặt & mắt ở kích thước nhỏ), Thân 30%, Chân 30%.
  - **Action / Semi-HD (`96×96` hoặc `128×128`, ~4 đầu)**: Đầu 22–25%, Cổ/Vai/Thân 35–38%, Chân 36–40% (tách rõ đùi + cẳng + giày bằng `capsule` + `rect`).
  - **Tỉ lệ chuẩn (`128×128` hoặc `256×256`, 6 đầu)**: Đầu 15–17%, Cổ–Vai–Eo ~35%, Hông–Gối–Bàn chân ~48%.
- **Thứ tự `z` chuẩn** (góc nhìn 3/4 hoặc ngang):
  `0: áo choàng/đuôi/tóc sau (ribbon)` → `1: chân sau` → `2: chân trước` → `3: thân/giáp` → `4: tay sau/khiên` → `5: đầu/tóc mái/mũ` → `6: tay trước/vũ khí`.
- **Tách khối & Ánh sáng**:
  - **Độ tương phản màu (`ΔL* >= 8`)**: các cặp màu shadow / base / highlight (ví dụ `$skin` & `$skin_sh`, `$armor` & `$armor2`, `$dk`/`$md`/`$hi`) cần cách nhau rõ độ sáng (`ΔL* >= 8`) và đúng thứ tự tối → vừa → sáng để không bị xỉn/bệt khi thu nhỏ (`sprite-check` tự động kiểm tra cho cả palette mặc định lẫn mọi `skins`). Có thể khai báo `"designSpec": {"materials": [{"name": "armor", "shadow": "$armor2", "base": "$armor", "highlight": "$hi", "skins": {"Crimson": {"highlight": "#ff9e8f"}}}]}` để tham chiếu `$token` linh hoạt và ghi đè theo từng skin.
  - Đặt `innerOutline: true` (hoặc `{opacity: 0.78}`) để tự tách đường viền giao nhau giữa đầu–cổ, tay–thân, tóc–mặt.
  - Pixel art hoặc line-art sắc nét nên dùng `"autoOutline": {"mode": "selective", "darken": 0.45, "hueShift": true}` + `rimLight` nhẹ; Semi-HD không viền thì tắt `autoOutline` và bật `celShade: {depth: 4, strength: 0.95}` + `rimLight`.
- **Quy tắc Animation có lực (không cứng đơ)**:
  - **Idle (4 frame)**: thân nhún `translate:[0,0]` → `[0,1]` (2px ở 96px), tay đối xứng ngược pha nhẹ `±4°`, áo choàng/tóc dùng `pose.cape.wavePhase` hoặc `autoWave: true`.
  - **Walk / Run (4–6 frame)**: chân trái/phải đánh đối nghịch `±22°..±32°`, tay vung ngược chiều chân để giữ thăng bằng, thân nhấp nhô `-1..+1px` khi bước qua điểm giữa. **Giữ chân chạm đất đúng `anchor.y`** (trừ clip nhảy `jump`/`fly`), không để lệch chân khi nối `idle` ↔ `walk` ↔ `attack`.
  - **Attack / Slash (4–6 frame)**: Chuẩn bị (giơ tay lùi `rotate: -25°`, `torso: -6°`) → Bùng nổ (vung mạnh `rotate: +55°..+85°` kèm `rigCommands` vẽ vệt cung `arc` / `ribbon` phát sáng) → Thu hồi.
  - **Trộn nhiều clip (`idle` + `walk` + `attack`) chung 1 JSON** (dùng chung `skeleton` để tỷ lệ & `footY` khớp tuyệt đối):
    ```json
    "frames": [
      { "clip": "idle", "pose": { "torso": { "translate": [0, 0] }, "cape": { "wavePhase": 0 } } },
      { "clip": "idle", "pose": { "torso": { "translate": [0, 1] }, "cape": { "wavePhase": 1.6 } } },
      { "clip": "walk", "pose": { "legL": { "rotate": 24 }, "legR": { "rotate": -24 }, "armR": { "rotate": 18 } } },
      { "clip": "walk", "pose": { "legL": { "rotate": -24 }, "legR": { "rotate": 24 }, "armR": { "rotate": -18 } } },
      { "clip": "attack", "pose": { "torso": { "rotate": -6 }, "armR": { "rotate": -32 } } },
      { "clip": "attack", "pose": { "torso": { "rotate": 8 }, "armR": { "rotate": 68 } },
        "rigCommands": { "armR": [{ "type": "arc", "cx": 42, "cy": 30, "rx": 16, "ry": 14, "startAngle": -50, "endAngle": 60, "thickness": 3, "color": "#fff4cc" }] } }
    ]
    ```
  - Khai báo `designSpec.hitbox`, `designSpec.hurtbox`, `designSpec.sockets` để xem khung va chạm trực tiếp trong tool HTML.

## 6. Chuẩn Modular / Paper-doll (ghép đồ rời trong engine)
Khi cần tách nhân vật thành nhiều mảnh trang phục rời để thay đồ/vũ khí động trong game, gắn `"slot"` trên từng xương/layer và bấm nút **Xuất Slots / Layers (ZIP)** trong HTML để xuất hàng loạt từng file `<tên>_<slot>.png` **cùng kích thước canvas, cùng scale, số cột/hàng và anchor** (không auto-trim lệch từng mảnh) kèm file `<tên>_slots.json` ghi thứ tự `z`.
- **Thứ tự `z` chuẩn giữa các slot** (từ dưới lên trên):
  `0: cape / back_hair` → `1: base_body` (thân, đầu, tay, chân trần/mặc định) → `2: pants` → `3: boots` → `4: shirt` → `5: armor` → `6: hair` (tóc trước/mái) → `7: hat` → `8: weapon / shield` → `9: fx`.
- **Quy tắc bóng chân**: **chỉ bật `"groundShadow": true` ở `base_body`**; luôn đặt `"groundShadow": false` ở tất cả slot đồ rời (`hair`, `shirt`, `pants`, `weapon`, `hat`...) để không bị chồng bóng đậm khi ghép trong engine. (Khi xuất ZIP, `GroundShadow` tự động gộp vào slot `base_body` nếu có.)
- **Đồng bộ khung**: mọi slot dùng chung `width`, `height`, `anchor`, `frames` và thứ tự `clip` để thả thẳng vào engine xếp chồng đúng khớp ở mọi frame.

## 7. Asset Pack (`sprite-asset-pack`)
Nút **Xuất Asset Pack (ZIP)** tạo `<name>_assetpack.zip` gồm: `<name>_sheet.png` (sprite sheet, lọc nearest), `<name>.asset.json` (định dạng `sprite-asset-pack`) và `<name>.source.json` (JSON nguồn để sửa lại). `asset.json` ghi: kích thước khung, scale, anchor/pivot (chân), `pixelsPerUnit`, kích thước thế giới, loại asset, tile liền mạch hay không, bóng vẽ sẵn, vùng chiếm chân, hướng nhìn, clip/animation, hitbox/hurtbox/sockets/landmarks.
Khai báo tuỳ chọn trong `designSpec` (hoặc gốc JSON với `ppu`): `ppu` (số pixel gốc = 1 đơn vị thế giới, mặc định **32**), `footprint` `[rộng, sâu]` theo pixel gốc (mặc định lấy bề rộng `hitbox`; tile lấy cả ô), `facing` (`"side"`, `"4-dir"`, `"none"`). Đặt `name` ở gốc JSON để đặt tên file gói.
