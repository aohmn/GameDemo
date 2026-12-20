# Sprite Studio 3.0 — Hướng dẫn nhanh cho AI (`sprite-agent`)

Tool được **tách mô-đun để tiết kiệm token CLI** — chỉ đọc đúng tài liệu cần cho tác vụ hiện tại, KHÔNG đọc `Sprite-Studio-3_0.html` trừ khi sửa engine vẽ.

## Quy tắc thư mục làm việc (KHÔNG xả rác vào tool)
**BẮT BUỘC** cho AI CLI khi chạy `ascii2sprite.mjs`, `sprite-check.mjs` hoặc `rig-build.mjs`:
- **KHÔNG** tạo file JSON nháp, `parts/`, `rig_out/`, `*_sheet.png`, `preview_*.png` hay thư mục export bên trong thư mục **Sprite Studio**. Thư mục tool chỉ để đọc code/docs/presets.
- Luôn `cd` vào **thư mục gốc dự án game**, tạo 1 thư mục làm việc riêng (ví dụ: `.sprite-work/` — nên thêm vào `.gitignore`) để chứa toàn bộ file trung gian:
  ```bash
  mkdir -p .sprite-work
  TOOL="/duong/dan/toi/Sprite Studio"
  ```
- Gọi tool bằng đường dẫn tuyệt đối (hoặc tương đối) tới `$TOOL`, luôn truyền đường dẫn xuất file vào `.sprite-work/` hoặc thư mục asset của dự án:
  - **Nhanh & đẹp nhất (ASCII → JSON + PNG soi ngay)**: `node "$TOOL/ascii2sprite.mjs" .sprite-work/hero.ascii.json --out .sprite-work/hero.json --preview .sprite-work/hero.png --json`
  - Kiểm tra + ảnh soi: `node "$TOOL/sprite-check.mjs" .sprite-work/hero.json --png .sprite-work/hero_sheet.png --json`
  - Xuất asset vào game: `node "$TOOL/sprite-check.mjs" .sprite-work/hero.json --export-pack assets/sprites/hero`
  - Soi tỉ lệ cảnh: `node "$TOOL/sprite-check.mjs" .sprite-work/hero.json --preview-scene .sprite-work/scene.png`
  - Dựng rig đa góc: `node "$TOOL/rig-build.mjs" --blueprint "$TOOL/presets/rigs/humanoid_15bone.json" --parts .sprite-work/parts --anims "$TOOL/presets/rigs/humanoid_15bone.anims.json" --out .sprite-work/rig_out --godot --json`
- Xong việc, giữ lại file sạch đã xuất trong `assets/` (và JSON gốc nếu cần sửa tiếp), rồi xóa gọn `.sprite-work/` để dự án không bị rác.

## Luồng vẽ nhanh cho AI CLI (tránh chậm & xấu)
- **Ưu tiên vẽ bằng lưới ký tự ASCII** (`ascii2sprite.mjs`) thay vì đoán tọa độ `ellipse`/`polygon`/`curve` mù trong JSON: AI nhìn thấy luôn dáng nhân vật ngay lúc gõ, token giảm mạnh và hết lỗi lệch mắt/hở khớp.
- Đọc mẫu gọn `presets/templates/ascii_hero_sample.json` (~65 dòng) thay vì đọc file vector lớn `char_alabaster_12bone.json` (1.520 dòng) trừ khi thực sự cần vẽ vector nhiều lớp.
- Khi cần animation mượt, **không vẽ lại từng frame**: chỉ vẽ 1 bộ mảnh rời theo `presets/rigs/humanoid_7bone.json` (NPC) hoặc `humanoid_15bone.json` (nhân vật chính), rồi áp bộ `.anims.json` làm sẵn qua `rig-build.mjs`.

## Cấu trúc thư mục
- `AGENTS.md` — file chỉ mục ngắn (luôn đọc).
- `ascii2sprite.mjs` — CLI chuyển lưới ký tự ASCII (`.ascii.json`, hỗ trợ single/multi-layer/multi-frame) thành JSON `sprite-agent` nén RLE + PNG soi nhanh (0 dependency ngoài Node).
- `docs/schema-commands.md` — khung JSON chuẩn, hậu kỳ (`autoOutline`/`celShade`/`rimLight`), hệ xương `skeleton`/`pose`, toàn bộ lệnh vẽ & dither/gradient.
- `docs/asset-guides.md` — bí quyết vẽ theo loại (`tree`, `ui`, `vfx`, `tile`, `character`, `modular`) + định dạng Asset Pack.
- `docs/rig-workflow.md` — quy trình vẽ từng bộ phận rời + đóng gói `part-atlas` 5→8 góc (`rig-build.mjs`) + `RigPartBillboard.gd` cho Godot 4.
- `docs/godot-export.md` — xuất Godot 4 (`.tres`/`.tscn`/ZIP), `pixel_size`/`quad_size`, `--check-gd`, `--preview-map`, `--palette`, `--verify-parity`.
- `sprite-check.mjs` — CLI kiểm tra & xuất headless (chạy độc lập bằng `lib/renderer.js`, **không cần file HTML**).
- `rig-build.mjs` — CLI ghép bộ phận rời (`parts/<part>_<angle>.json|.png`) thành `atlas.png`, `rig.json`, `preview_assembly.png` (có chấm đỏ `pivot` từng khớp) và script Godot 4 tự tráo 8 góc.
- `lib/` — `renderer.js` (nhân vẽ dùng chung cho HTML & CLI), `png.mjs`, `checks.mjs`, `export.mjs`, `godot-tools.mjs`, `parity.mjs` (0 dependency ngoài Node).
- `presets/` — bảng màu dùng chung (`fantasy_hd2d`, `retro_16`, `cyber_neon`, kèm `map_tan_thu`), bộ xương chuẩn `rigs/humanoid_15bone*` & `rigs/humanoid_7bone*` (kèm `rig_blueprint_hd2d.json` cũ), mẫu ASCII gọn `templates/ascii_hero_sample.json`, mẫu vector 12 xương `templates/char_alabaster_12bone.json` & 3 mẫu dải viền `templates/edge_grass_*.json`. Xem danh sách bằng `--list-presets`.
- `build.mjs` — gộp HTML + `web/` + `lib/renderer.js` thành 1 file full `dist/Sprite-Studio-3_0-full.html` (người dùng mở file này trên điện thoại). File trong `dist/` là TỰ SINH: không đọc, không sửa tay.
- `Sprite-Studio-3_0.html` — giao diện trình duyệt đã rút gọn (~15 KB, mở offline trực tiếp `file://`, nạp `web/{style.css,godot-helpers.js,samples.js,app.js}` và `lib/renderer.js`).

## Đọc đúng tài liệu theo việc (tiết kiệm token)
| Việc đang làm | Chỉ đọc file |
|---|---|
| Vẽ pixel art nhanh, sắc nét (nhân vật, prop, icon, mảnh rig) | `presets/templates/ascii_hero_sample.json` + chạy `ascii2sprite.mjs` |
| Viết/sửa JSON vector, lệnh vẽ, `skeleton`, shader/dither | `docs/schema-commands.md` |
| Thiết kế dáng/tỉ lệ/animation cho cây, UI, VFX, tile, nhân vật, modular | `docs/asset-guides.md` |
| Vẽ từng mảnh rời, đóng gói `part-atlas` 5→8 góc, xuất script `Sprite3D` | `docs/rig-workflow.md` + `presets/rigs/humanoid_15bone.json` |
| Xuất Godot 4, kiểm `quad_size`, `--preview-map`, `--palette` | `docs/godot-export.md` |
| Vẽ nhân vật vector 2.5D/HD-2D nâng cao (nếu không dùng ASCII) | `presets/templates/char_alabaster_12bone.json` |
| Vẽ dải bờ/mép chuyển tiếp tileable 1 cạnh | 1 mẫu trong `presets/templates/edge_grass_*.json` |

## Quy trình 5 bước (asset đơn & animation)
1. Tra bảng trên, chỉ mở đúng 1–2 file cần dùng.
2. Vẽ nhanh bằng `.sprite-work/<file>.ascii.json` → chạy `node "$TOOL/ascii2sprite.mjs" .sprite-work/<file>.ascii.json --out .sprite-work/<file>.json --preview .sprite-work/<file>.png --json` (hoặc viết JSON `sprite-agent` vector nếu cần hiệu ứng `gradient`/`semi-hd`). Không lưu vào thư mục tool.
3. Chạy kiểm tra từ thư mục gốc dự án game (Android/Termux ưu tiên `--json` ít token):
   - Nhanh cho AI CLI: `node "$TOOL/sprite-check.mjs" .sprite-work/<file.json> --json` (hoặc `--quiet` nếu đọc text)
   - Tự dọn bụi pixel 1–2px ngoài rìa: thêm `--clean-stray`
   - Giới hạn RAM mặc định an toàn cho Android (`32 MiB/240 frame/256 layer`); chỉ tắt khi thực sự cần bằng `--no-budget`
   - Kèm ảnh soi chi tiết: `node "$TOOL/sprite-check.mjs" .sprite-work/<file.json> --ascii 1 --png .sprite-work/<file>_sheet.png`
   - Soi mọi skin: thêm `--all-skins` · ép hậu kỳ: `--post` · tắt hậu kỳ: `--raw` · khóa màu preset: `--palette fantasy_hd2d` (hoặc `retro_16`, `cyber_neon`, file `.json`)
   - So sánh nhiều clip/file: `node "$TOOL/sprite-check.mjs" .sprite-work/idle.json .sprite-work/walk.json --compare .sprite-work/attack.json --png .sprite-work/compare.png`
   - Xuất Asset Pack đa engine: `node "$TOOL/sprite-check.mjs" .sprite-work/<file.json> --export-pack <dir> [--pad 1 --dedupe --no-godot | --tscn --godot-only]`
   - Xuất frame lẻ sạch: `node "$TOOL/sprite-check.mjs" .sprite-work/<file.json> --export-frames <dir> [--scale N]`
   - Tách mỗi animation thành 1 PNG riêng (`<name>_idle.png`, `<name>_walk.png` + `_clips.json`): `node "$TOOL/sprite-check.mjs" .sprite-work/<file.json> --split-clips assets/sprites/<name> [--scale N]`
   - Soi tỉ lệ cảnh (không cần project Godot): `node "$TOOL/sprite-check.mjs" .sprite-work/<file.json> --preview-scene .sprite-work/scene.png [--theme studio|grass|desert|dungeon|water --ref-sprite hero.png]`
   - Kiểm tra đồng bộ HTML↔CLI: `node "$TOOL/sprite-check.mjs" --verify-parity`
   - Cấu hình theo từng project game (tùy chọn): đặt `sprite-studio.config.json` ở thư mục gốc repo (xem `docs/godot-export.md`)
   - Xem toàn bộ cờ & preset: `node "$TOOL/sprite-check.mjs" --help` · `--list-presets`
4. Bắt buộc mở ảnh PNG/ASCII kiểm tra **bằng mắt** trước khi giao (soi mắt có điểm sáng không, tóc có nhiều lớp không, khớp gối/khuỷu không hở, dây câu/phụ kiện bám chặt `@tip`) rồi sửa theo lỗi + ảnh (tối đa 5 vòng). Đừng dừng chỉ vì JSON báo `0 lỗi`.
5. Khi `OK, không có lỗi`: giao file đã xuất sang thư mục asset của dự án (hoặc JSON sạch nếu cần sửa tiếp), và dọn gọn `.sprite-work/`.

## Quy trình vẽ rời & dựng Rig đa góc (`rig-build.mjs`)
1. Khóa bảng màu, kích thước mảnh, `pivot`, `offset`, `zByAngle` trong `blueprint.json` (ưu tiên `presets/rigs/humanoid_15bone.json` hoặc `humanoid_7bone.json`).
2. Vẽ riêng từng mảnh vào `.sprite-work/parts/<part>_<angle>.json` (vẽ thẳng `<part>_<angle>.ascii.json` — `rig-build.mjs` đọc trực tiếp, khỏi convert từng mảnh) trong thư mục dự án game.
3. Chạy đóng gói từ thư mục dự án game:
   `node "$TOOL/rig-build.mjs" --blueprint "$TOOL/presets/rigs/humanoid_15bone.json" --parts .sprite-work/parts --anims "$TOOL/presets/rigs/humanoid_15bone.anims.json" --out .sprite-work/rig_out --godot --json`
4. Mở `.sprite-work/rig_out/preview_assembly.png` soi **chấm đỏ `pivot`** từng khớp và **vạch xanh `anchor`**; lệch khớp nào sửa đúng 1 số trong blueprint rồi chạy lại.

## Build file full (BẮT BUỘC sau khi sửa giao diện/engine)
Người dùng chỉ có điện thoại, KHÔNG chạy được Node, nên chỉ mở file full trong `dist/`. Sau khi sửa `Sprite-Studio-3_0.html`, `web/*` hoặc `lib/renderer.js`:
1. Chạy `node build.mjs` (tự kiểm cú pháp từng file + parity; có lỗi thì dừng và nêu rõ file/dòng).
2. Chỉ cần kiểm còn mới không: `node build.mjs --check` (exit 0 = mới, 1 = cũ → build lại).
3. Báo người dùng lấy `dist/Sprite-Studio-3_0-full.html`. Sửa tài liệu `docs/*`, `presets/*` hoặc CLI (`ascii2sprite.mjs`, `sprite-check.mjs`, `rig-build.mjs`, `lib/*.mjs`) thì không cần build.

## Landmarks bắt buộc & ngưỡng màu mỗi frame
`designSpec.landmarks` là `{"tên": [x, y]}` (trong canvas, sai số ≤ 2px). Dùng chung giữa HTML và CLI:
- `character`: `head, torso, leftHand, rightHand, leftFoot, rightFoot` (≤ 24 màu)
- `tree`: `trunkBase, trunkTop, crown` · `foliage`: `trunkBase, crown` · `rock`: `center, edge` (≤ 32 màu)
- `vfx`: `origin, extent` · `water`: `surface, depth` · `terrain`: `topLeft, topRight, base`
- `prop`: `center, top, bottom` · `animal`: `head, bodyCenter, tailBase` (≤ 32 màu)
- `shirt`/`clothing`: `neckline, leftShoulder, rightShoulder, hem` · `pants`: `waistband, leftLeg, rightLeg, leftCuff, rightCuff` (≤ 32 màu)
- `fishing_rod`: `handle, grip, tip` · `fishing_line`: `start, end` (≤ 12 màu)
- `ui` (≤ 40 màu), `tile`, `tilemap`: không cần landmark. (Bỏ qua ngưỡng màu với `style: "semi-hd"`, `vfx`, `water`, `lighting`.)

## Checklist chất lượng trước khi bàn giao
- Chừa lề ≥ 4px (trừ UI/Tile), không pixel rác 1–2px ngoài rìa, `ΔL* >= 8` giữa shadow/base/highlight (cả `skins`).
- Nhân vật giữ chân chạm `anchor.y`; `modular` chỉ bật `groundShadow: true` ở `base_body`; layer `screen`/`add` không viền đen.
- Tilemap `tileable: true`, không gãy mép khi lặp 3×3 (`edge_*` dùng `"tileMode": "x"`).
- Cây/tán lá/prop không biến thành khối chữ nhật đặc; luôn ghi đúng `quad_size = Vector2(w/ppu, h/ppu)` khi đưa vào Godot.
- JSON đóng đủ ngoặc, không dư dấu phẩy cuối.
- Thư mục **Sprite Studio** sạch 100%, không còn file tạm/nháp; dự án game chỉ giữ file cuối (đã dọn `.sprite-work/`).
