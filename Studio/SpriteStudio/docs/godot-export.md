# Xuất Asset Pack & tích hợp Godot 4 (HD-2D / Mobile)

Đọc file này khi AI xuất asset Godot 4 và kiểm tra tỉ lệ `quad_size`, bảng màu, scene preview.

## Headless CLI (AI CLI, không cần giao diện)
- **Xuất Godot runtime pack + sheet trong suốt + GIF preview**:
  `node sprite-ai.mjs build <file.json> [--out <thư-mục-assets>] [--scale N]`
  (`<file.json>` = JSON `format: "sprite-agent"`, hoặc `source.json` / `atlas.json` legacy `pixel-art-studio`; `*.ascii.json` không được `build` trực tiếp — chỉ dùng với `sprite-ai.mjs review` hoặc layer ASCII của VideoStudio. Output của `Pixel CLI KIT` đã tự xuất Godot `.tres`, không đi qua `build`.)

  Lệnh này là đường bàn giao mặc định: checker + Godot runtime pack + GIF animation preview. Các cờ nâng cao của `sprite-check.mjs` vẫn sẵn cho AI khi cần debug hoặc tùy biến export.
  Mặc định xuất vào `./<name>/` trong thư mục chạy lệnh, tạo `<name>_sheet.png`, `<name>.asset.json`, `<name>.tres`, `<name>.tscn`; GIF preview được ghi cạnh pack theo clip/góc. Đường dẫn `--out` tương đối cũng tính từ thư mục chạy lệnh.
- **CLI nâng cao — xuất mọi biến thể `skins`**: thêm `--export-all-skins` để tạo riêng `<name>_<skin>_sheet.png`, `<name>_<skin>.asset.json`, `<name>_<skin>.tres` (+ `_icon.png` / `_sockets.gd` / `.tscn` nếu bật).
- **CLI nâng cao — xuất icon sạch & sockets GDScript**:
  - `--export-icon [frame]` (mặc định frame `1`) xuất `<name>_icon.png` không đệm để UI/inventory dùng thẳng (không cắt cứng theo lưới sheet).
  - `--export-sockets` xuất `<name>_sockets.gd` với hằng `ANCHOR`, `SOCKETS`, `LANDMARKS`, `HAND_GRIP`, `HAND_POSITIONS`, `PIXEL_SIZE`, `QUAD_SIZE`, ghi vào `godot.socketsScript`.
- **Giảm màu & Alpha Scissor 0.5**:
  - `--max-colors <N>` (hoặc `--quantize` = `32` màu) chạy lượng tử hóa Median-Cut tất định khi xuất (rất hữu ích cho pixel art vượt ngưỡng màu).
  - `--alpha-scissor` cắt cứng alpha ngưỡng `0.5` khớp shader cutout trên mobile.
- **Xuất runtime sạch vào thư mục game** không lẫn zip/source: thêm `--godot-only` (hoặc `--source-dir <dir>` để tách file nguồn ra chỗ khác).
- **Xuất kèm scene mẫu `AnimatedSprite3D` (Godot 4)**: thêm `--tscn` (tự điền `pixel_size`, `offset`, `billboard = 1`, `texture_filter = 0`, không bịa `uid`).
- **CLI nâng cao — xuất từng frame PNG trong suốt rời** (không nhãn, không nền caro; đường dẫn đích tương đối tính từ thư mục chạy lệnh):
  `node sprite-check.mjs <file.json> --export-frames <thư-mục-đích> [--scale N]`

## Tối ưu Godot 4.8 & Mobile Android
- **Tự dò `res://`**: khi xuất vào bên trong project có `project.godot`, CLI tự ghi `path="res://..."` cho `.tres` và `.tscn` (ngoài project fallback `./...`). Ghi đè bằng `--res-path`.
- **`filter_clip = true` & gộp `AtlasTexture`**: mọi `AtlasTexture` trong `.tres` bật `filter_clip = true` và tự dùng chung `SubResource` nếu trùng vùng `(x, y, w, h)`.
- **Auto `--cols` ≤ 2048px**: khi bỏ trống `--cols`, sheet tự xếp gọn ≤ 2048px; CLI cảnh báo nếu kích thước vượt 2048px hoặc sheet nhiều frame còn để `pad=0`.
- **Dedupe frame trùng (`--dedupe`)**: tự phát hiện frame trùng pixel, báo % VRAM tiết kiệm được và chỉ đóng gói các cell duy nhất vào PNG khi bật `--dedupe`.
- **Đệm ô / Edge-extrude (`--pad 1`)**: chèn viền đệm `pad` px và copy pixel mép ra đủ `pad` px để chống lem viền khi camera orthographic 3D (GL Compatibility) di chuyển trên mobile. Mặc định `0` để khớp lưới cố định.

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
- **Soi tỉ lệ cảnh (`--preview-scene`)**:
  Hoạt động độc lập ở **mọi dự án** (không bắt buộc có thư mục map). Vẽ lưới 1m và vật chuẩn `1.0m` / `1.7m` / `3.0m` theo 5 chủ đề (`studio`, `grass`, `desert`, `dungeon`, `water`). Nếu truyền `--map-dir <dir>` có `assets/tiles_25d` hoặc `assets/props_25d`, tool tự quét và ghép thêm các tile/prop thật trong đó:
  `node sprite-check.mjs <sprite.json> --preview-scene out.png [--theme studio|grass|desert|dungeon|water] [--map-dir <dir>] [--ref-sprite hero.png]`
  *(Alias cũ `--preview-map` vẫn hoạt động.)*
- **Cảnh báo mảng đặc / bóng vuông**: tự động cảnh báo khi `kind: "tree" | "foliage" | "bush" | "plant" | "prop"` có độ đặc gần như khối chữ nhật hoặc cạnh thẳng cắt cụt quá dài.
- **Kiểm bảng màu (`--palette` / `palette_preset`)**:
  - Repo không còn thư mục `presets/` đi kèm; `--list-presets` vẫn chạy nhưng chỉ liệt kê những gì có trong `presets/` (hiện trống).
  - Truyền file palette JSON trực tiếp: `--palette <file.palette.json>` hoặc `"palette_preset": "<file.json>"` trong JSON. File nhận object màu `{ "tên": "#hex" }` hoặc `{ "palette": {...}, "outline": "#...", "defaultDeltaE": 12 }`; đường dẫn tương đối tính từ thư mục chạy lệnh. Cảnh báo theo CIELAB ΔE kèm màu gần nhất; không tìm thấy file thì CLI chỉ in cảnh báo "không tìm thấy bảng màu preset".
- **Cấu hình theo từng repo game (`sprite-studio.config.json`, tùy chọn)**:
  Đặt ở thư mục gốc dự án của bạn (CLI tự dò ngược từ thư mục file JSON đầu vào) hoặc truyền `--config <file>`:
  ```json
  {
    "engine": "godot",
    "defaultPalette": "palettes/my.palette.json",
    "defaultPpu": 32,
    "defaultPad": 1,
    "defaultScale": 2,
    "previewTheme": "grass",
    "mapDir": "assets/maps/world_1",
    "refSprite": "assets/hero.png",
    "exportDir": "assets/sprites",
    "sourceDir": "src/sprites",
    "maxColors": 32,
    "alphaScissor": true
  }
  ```
  - `"engine": "generic"` ép tắt xuất Godot (`--no-godot`); `exportDir` chỉ có tác dụng khi có cờ `--export-pack`; `defaultPalette` tính tương đối theo thư mục chạy lệnh.

## Lệnh bàn giao AI (Godot 4 + animation preview)

Dùng một lệnh cuối task, không cần người dùng mở giao diện hoặc tự ghép file:

```sh
node "$TOOL/sprite-ai.mjs" build .sprite-work/hero_source.json --out assets/sprites/hero
```

Input `source.json` / `atlas.json` legacy `pixel-art-studio` hoặc JSON `format: "sprite-agent"` đi thẳng vào checker. Output gồm Godot runtime `.tres`, scene `.tscn`, texture sheet và metadata `.asset.json`, cùng một GIF cho mỗi clip/góc có từ hai frame trở lên. Frame preview dùng nearest-neighbor; GIF giới hạn palette 256 màu theo định dạng.
