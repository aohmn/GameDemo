# Xuất Asset Pack & tích hợp Godot 4 (HD-2D / Mobile)

Đọc file này khi xuất asset sang Godot 4, kiểm tra tỉ lệ `quad_size`, ghép thử scene map, khóa bảng màu chung hoặc kiểm tra parity HTML↔CLI.

## Headless CLI (không cần mở trình duyệt)
- **Xuất trọn gói Asset Pack + sheet trong suốt (+ Godot 4 `.tres` tùy chọn)**:
  `node sprite-check.mjs <file.json> --export-pack <thư-mục-assets> [--cols N] [--scale N] [--pad 1] [--dedupe] [--no-godot] [--tscn] [--export-icon [frame]] [--export-sockets] [--export-all-skins] [--max-colors N | --quantize] [--alpha-scissor] [--godot-only] [--no-zip] [--no-source] [--source-dir <dir>] [--res-path res://...]`
  Mặc định tạo: `<name>_sheet.png`, `<name>.asset.json`, `<name>.tres`, `<name>.source.json`, và `<name>_assetpack.zip` (nén deflate thật).
  Thêm **`--no-godot`** (hoặc chọn *Chung (PNG + JSON)* trong HTML) để xuất gói sạch cho **Unity / Phaser / GameMaker / Web** (bỏ `.tres`, `.tscn`, `_sockets.gd`, chỉ giữ PNG + `.asset.json` chuẩn + `_icon.png`).
- **Xuất mọi biến thể `skins`**: thêm `--export-all-skins` để tạo riêng `<name>_<skin>_sheet.png`, `<name>_<skin>.asset.json`, `<name>_<skin>.tres` (+ `_icon.png` / `_sockets.gd` / `.tscn` nếu bật).
- **Xuất icon sạch & sockets GDScript**:
  - `--export-icon [frame]` (mặc định frame `1`) xuất `<name>_icon.png` không đệm để UI/inventory dùng thẳng (không cắt cứng theo lưới sheet).
  - `--export-sockets` xuất `<name>_sockets.gd` với hằng `ANCHOR`, `SOCKETS`, `LANDMARKS`, `HAND_GRIP`, `HAND_POSITIONS`, `PIXEL_SIZE`, `QUAD_SIZE`, ghi vào `godot.socketsScript`.
- **Giảm màu & Alpha Scissor 0.5**:
  - `--max-colors <N>` (hoặc `--quantize` = `32` màu) chạy lượng tử hóa Median-Cut tất định khi xuất (rất hữu ích cho pixel art vượt ngưỡng màu).
  - `--alpha-scissor` cắt cứng alpha ngưỡng `0.5` khớp shader cutout trên mobile (HTML có ô **Alpha Scissor 0.5** để xem trước trực tiếp).
- **Xuất runtime sạch vào thư mục game** không lẫn zip/source: thêm `--godot-only` (hoặc `--source-dir <dir>` để tách file nguồn ra chỗ khác).
- **Xuất kèm scene mẫu `AnimatedSprite3D` (Godot 4)**: thêm `--tscn` (tự điền `pixel_size`, `offset`, `billboard = 1`, `texture_filter = 0`, không bịa `uid`).
- **Xuất từng frame PNG trong suốt rời** (không nhãn, không nền caro — thay thế hoàn toàn script cắt frame thủ công):
  `node sprite-check.mjs <file.json> --export-frames <thư-mục-đích> [--scale N]`
- **Kiểm tra đồng bộ hàm xuất giữa HTML và CLI**:
  `node sprite-check.mjs --verify-parity` (20/20 kiểm tra parity)

## Tối ưu Godot 4.8 & Mobile Android
- **Tự dò `res://`**: khi xuất vào bên trong project có `project.godot`, CLI tự ghi `path="res://..."` cho `.tres` và `.tscn` (ngoài project fallback `./...`). Ghi đè bằng `--res-path`.
- **`filter_clip = true` & gộp `AtlasTexture`**: mọi `AtlasTexture` trong `.tres` bật `filter_clip = true` và tự dùng chung `SubResource` nếu trùng vùng `(x, y, w, h)`.
- **Auto `--cols` ≤ 2048px**: khi bỏ trống `--cols` (hoặc bật *Tự chia cột gần vuông* trong HTML), sheet tự xếp gọn ≤ 2048px; CLI cảnh báo nếu kích thước vượt 2048px hoặc sheet nhiều frame còn để `pad=0`.
- **Dedupe frame trùng (`--dedupe` / checkbox *Khử frame trùng*)**: tự phát hiện frame trùng pixel, báo % VRAM tiết kiệm được và chỉ đóng gói các cell duy nhất vào PNG khi bật `--dedupe`.
- **Đệm ô / Edge-extrude (`--pad 1` hoặc ô *Đệm ô / Extrude* trong HTML)**: chèn viền đệm `pad` px và copy pixel mép ra đủ `pad` px để chống lem viền khi camera orthographic 3D (GL Compatibility) di chuyển trên mobile. Mặc định `0` để khớp lưới cố định.

## Tốc độ, vòng lặp & thời lượng từng frame
- `clipFps`: `{"idle": 1.6, "walk": 8, "fishing": 3}` ở gốc JSON (hoặc `fps` trên từng frame).
- `clipLoop`: `{"cast": false, "bite": false}` (hoặc `loop: false` trên từng frame / `clipsMeta`) để xuất clip chạy 1 lần trong `.tres`.
- `duration`: khai báo trên từng frame (mặc định `1.0`) để giữ nhịp frame (hold frame) trong Godot.
- `clips` lưu mảng `frames: [...]` nên an toàn cả khi các frame cùng clip nằm không liền nhau.
- **Hướng rút gọn & đầy đủ**: hỗ trợ cả `_s / _e / _n / _w` lẫn `_south / _east / _north / _west`, tự ghi chú `; Mirror note (flip_h = true)` trong `.tres` khi `_west` phản chiếu từ `_east`.

## Khóa tỉ lệ, `quad_size` & `pixel_size`
- Đầu file `<name>.tres` và trường `godot` trong `<name>.asset.json` ghi sẵn:
  - `pixel_size = 1/(ppu × scale)` (scale = hệ số phóng của sheet khi xuất)
  - `offset = Vector2(frameW/2 - anchorX, anchorY - frameH/2)` kèm `texture_filter = NEAREST`
  - `quad_size = Vector2(w/ppu, h/ppu)` và `aspectRatio` (`; PropBillboard: quad_size = Vector2(...), aspect = ...`)
- **Quét GDScript bắt lỗi bóp lệch tỉ lệ >5%**:
  `node sprite-check.mjs --check-gd <đường-dẫn/file.gd>`

## Soi tỉ lệ cảnh, bảng màu & cấu hình dùng chung (`sprite-studio.config.json`)
- **Soi tỉ lệ cảnh (`--preview-scene` & nút *Soi tỉ lệ cảnh (1m Grid)* trong HTML)**:
  Hoạt động độc lập ở **mọi dự án** (không bắt buộc có thư mục map). Vẽ lưới 1m và vật chuẩn `1.0m` / `1.7m` / `3.0m` theo 5 chủ đề (`studio`, `grass`, `desert`, `dungeon`, `water`). Nếu truyền `--map-dir <dir>` có `assets/tiles_25d` hoặc `assets/props_25d`, tool tự quét và ghép thêm các tile/prop thật trong đó:
  `node sprite-check.mjs <sprite.json> --preview-scene out.png [--theme studio|grass|desert|dungeon|water] [--map-dir <dir>] [--ref-sprite hero.png]`
  *(Alias cũ `--preview-map` vẫn hoạt động.)*
- **Cảnh báo mảng đặc / bóng vuông**: tự động cảnh báo khi `kind: "tree" | "foliage" | "bush" | "plant" | "prop"` có độ đặc gần như khối chữ nhật hoặc cạnh thẳng cắt cụt quá dài.
- **Khóa bảng màu chung (`presets/`)**:
  - Liệt kê toàn bộ preset & template bằng `node sprite-check.mjs --list-presets`.
  - Preset đa thể loại sẵn có: `fantasy_hd2d`, `retro_16`, `cyber_neon` (và giữ `map_tan_thu` tương thích ngược).
  - Bật kiểm màu bằng `--palette fantasy_hd2d` (hoặc `"palette_preset": "fantasy_hd2d"` ngay trong JSON) — cảnh báo theo CIELAB ΔE kèm màu gần nhất.
  - 3 mẫu dải viền lặp ngang 1 cạnh: `presets/templates/edge_grass_dirt.json`, `edge_grass_river.json`, `edge_grass_pond.json`.
- **Cấu hình theo từng repo game (`sprite-studio.config.json`, tùy chọn)**:
  Đặt ở thư mục gốc dự án của bạn (CLI tự dò ngược từ file JSON đầu vào) hoặc truyền `--config <file>`:
  ```json
  {
    "engine": "generic",
    "defaultPalette": "fantasy_hd2d",
    "defaultPpu": 32,
    "defaultPad": 1,
    "previewTheme": "grass",
    "mapDir": "assets/maps/world_1",
    "refSprite": "assets/hero.png",
    "exportDir": "assets/sprites"
  }
  ```
