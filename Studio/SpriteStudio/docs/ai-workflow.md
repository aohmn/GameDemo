# AI CLI workflow — tạo sprite ổn định, ít token

Tài liệu này hướng dẫn AI CLI làm việc trọn gói. Người dùng chỉ nhận Godot 4 pack và GIF preview; không cần mở giao diện Sprite Studio. `AGENTS.md` chỉ giữ chỉ mục để AI đọc đúng phần cần thiết.

## Chọn đường vẽ

- **Pixel art / dáng cần sửa nhanh:** dùng ASCII grid qua `ascii2sprite.mjs`. Mỗi ký tự là một vùng màu; giữ cùng palette và cùng kích thước giữa frame.
- **VFX, gradient, vật thể hữu cơ hoặc nhiều lớp:** dùng JSON vector theo `docs/schema-commands.md`.
- **Nhân vật có animation / nhiều góc:** dùng rig theo `docs/rig-workflow.md`, tránh vẽ lại toàn nhân vật ở từng frame.
- Mẫu character gọn: `presets/templates/ascii_hero_sample.json`. Mẫu cây/tile/UI: xem `docs/asset-guides.md` để chọn đúng file con trong `docs/asset-guides/`, rồi mở một template tương ứng.

## Luồng mặc định

Làm việc từ thư mục gốc game, không ghi asset tạm vào Sprite Studio:

```sh
mkdir -p .sprite-work
TOOL="/path/to/SpriteStudio"
```

Các đường dẫn đầu ra tương đối được tính từ thư mục đang chạy lệnh. `ascii2sprite.mjs` mặc định ghi JSON vào thư mục chạy lệnh; `sprite-ai.mjs build` mặc định ghi pack vào `./<tên-asset>/`. Có thể dùng `--out` để chọn đường dẫn khác.

1. Chốt brief trước khi vẽ: loại asset, kích thước, góc nhìn, silhouette, palette, anchor, số frame và clip. Nếu thiếu thông tin nhỏ, tự chọn mặc định hợp lý và ghi trong JSON.
2. Vẽ **silhouette một màu trước**, nhìn ở kích thước gốc; sau đó thêm khối màu, bóng/sáng, chi tiết cuối. Với ASCII, mỗi frame phải dùng grid cùng width/height.
3. Chạy feedback hình học trước khi convert để bắt silhouette sát mép, vùng rời, độ phủ và frame đứng yên:

```sh
node "$TOOL/sprite-ai.mjs" review .sprite-work/asset.ascii.json --json
```

Lệnh này chỉ đo và gợi ý, không tự sửa pixel. Sau đó chuyển ASCII và tạo PNG ngay:

```sh
node "$TOOL/ascii2sprite.mjs" .sprite-work/asset.ascii.json --out .sprite-work/asset.json --preview .sprite-work/asset.png --json
```

4. Kiểm tra tự động và tạo contact sheet:

```sh
node "$TOOL/sprite-check.mjs" .sprite-work/asset.json --json
node "$TOOL/sprite-check.mjs" .sprite-work/asset.json --ascii 1 --png .sprite-work/asset_sheet.png
```

5. Sửa theo lỗi checker trước, sau đó kiểm ảnh PNG ở kích thước gốc và phóng nearest-neighbor. Tối đa 5 vòng; mỗi vòng chỉ sửa một nhóm lỗi (silhouette, anatomy, palette, animation, polish) để biết thay đổi nào có tác dụng.
6. Khi đã duyệt preview, chạy một lệnh bàn giao:

```sh
node "$TOOL/sprite-ai.mjs" build .sprite-work/asset.ascii.json
```

Lệnh tự convert nếu là `.ascii.json`, chạy checker, xuất Godot 4 runtime pack (`.tres`, `.tscn`, sheet/metadata) vào `./asset/` trong thư mục chạy lệnh và tạo GIF riêng cho từng clip/góc có nhiều frame. Dùng `--out assets/sprites/asset` nếu muốn chọn thư mục cụ thể. GIỮ source trong project nếu cần sửa tiếp; dọn `.sprite-work/` sau bàn giao.

Với mục tiêu chất lượng/độ hoàn thiện cao, đọc thêm `docs/ai-art-direction.md`.

## Brief ngắn dùng cho AI

Ghi những mục này đầu task hoặc trong file brief, không cần viết prompt dài:

```text
kind/style: character / pixel-art
canvas: 48x48; anchor: [24, 46]
view: 3/4 front; facing: south
silhouette: đầu lớn, áo choàng ngắn, hai chân tách rõ
palette: fantasy_hd2d; tối đa 16 màu
frames: idle 2, walk 4; giữ canvas và anchor cố định
must: chừa lề 4px, chân chạm anchor, landmark bắt buộc
avoid: pixel rời, chi tiết 1px vô nghĩa, nền đặc
output: JSON nguồn + PNG preview + checker report
```

## Cách đọc checker như feedback

- Lỗi JSON/schema, grid không đều, ký tự thiếu palette: sửa trước khi render.
- Landmark/anchor: sửa vị trí chính của khối; không bù bằng cách dịch riêng chi tiết nhỏ.
- Màu vượt ngưỡng hoặc tương phản thấp: gộp màu gần nhau, tăng khoảng sáng tối; không thêm màu mới để vá từng pixel.
- Pixel rời: kiểm silhouette và phụ kiện; chỉ dùng `--clean-stray` khi pixel đó chắc chắn là bụi ngoài rìa.
- Rig có `CLIP_FLOATING`: xem preview góc/frame có lỗi, rồi chỉnh pivot hoặc thêm đệm khớp.
- Checker sạch không chứng minh asset đẹp. Soi silhouette, điểm đọc chính, khớp nối và nhịp animation trên PNG trước khi giao.

## Quy tắc chất lượng

- Nhân vật/vật thể: chừa lề tối thiểu 4px, không pixel đơn lẻ ngoài silhouette; nhân vật đứng có chân chạm `anchor.y`.
- Pixel art: giới hạn palette theo `AGENTS.md`; bóng/base/highlight có chênh sáng rõ (ΔL* ≥ 8).
- Animation: xem mục "Animation không lộn xộn" bên dưới.
- Tile: lặp 3×3 để soi mép; bật `tileable` khi cần.
- Modular: ground shadow chỉ ở `base_body`; slot dùng chung canvas/anchor/frame order.
- Godot: `quad_size = Vector2(width / ppu, height / ppu)`.

## Animation không lộn xộn

Lỗi gốc: AI vẽ lại cả nhân vật mỗi frame → đầu nhích, chân thụt, màu lệch. Làm theo thứ tự:
1. **Cần cử động nhiều/nhiều góc → dùng rig** (`docs/rig-workflow.md`): vẽ mảnh 1 lần, chuyển động là pose có sẵn (`presets/rigs/*.anims.json`), không thể lệch.
2. **Sprite nhỏ 2–4 frame (ASCII)**: frame sau COPY frame trước, chỉ sửa phần chuyển động (tay/chân/thân nhún ≤2px). Giữ nguyên lưới, palette, đầu, hàng chân. Không viết lại từ đầu.
3. **Vòng lặp**: frame cuối là bước ngay trước frame đầu; không lặp frame đầu ở cuối.
4. **Một clip mỗi lần**, một nhóm mã lỗi mỗi vòng sửa, rồi chạy lại.
5. Chốt trước số frame, canvas, anchor; không đổi giữa các frame.

Kiểm tự động (cả `review`, `build`, `rig-build`) trả mã lỗi kèm cách sửa:
`FRAME_FROZEN` (2 frame kề giống hệt) · `LOOP_DUP` (frame cuối = frame đầu → khựng) · `FRAME_POP` (đổi >60% pixel giữa 2 frame) · `LOOP_SEAM` (chỗ nối vòng giật) · `FOOT_DRIFT` (chân nhấp nhô, kèm số px cần dịch) · `FOOT_OFF_ANCHOR` · `BODY_JUMP` (tâm khối nhảy). Clip jump/fly/swim/fall/float/dash/death không kiểm chân. Sạch lỗi vẫn phải mở PNG/GIF xem bằng mắt.

## Tiết kiệm token

- `--json` của `sprite-ai`, `sprite-check`, `ascii2sprite`, `rig-build` đều in 1 dòng nén; `review` gộp gợi ý lặp ở nhiều frame thành 1 dòng (thêm `--full` mới in số đo từng frame).
- Chỉ đọc doc theo bảng trong `AGENTS.md`; rig: dùng `--init` + bundle 1 file thay vì 15–75 file.
- Không in lại file lớn: sửa bằng patch đúng dòng, rồi chạy `review`/`build` và đọc `issues[]`.

## Lệnh thường dùng

- Kiểm tra gọn: `node "$TOOL/sprite-check.mjs" .sprite-work/asset.json --json`
- Soi mọi skin: thêm `--all-skins`; palette: `--palette fantasy_hd2d`.
- So sánh clip/file: `--compare .sprite-work/other.json`.
- Scene preview: `--preview-scene` mặc định ghi `scene_preview.png` vào thư mục chạy lệnh; có thể đặt tên bằng `--preview-scene .sprite-work/scene.png --theme studio`.
- Pack + animated previews: `node "$TOOL/sprite-ai.mjs" build .sprite-work/asset.json` (mặc định `./asset/`).
- Rig: xem đúng `docs/rig-workflow.md`; đầu ra phải nằm trong `.sprite-work/`.
- Sau khi sửa tool: `node "$TOOL/sprite-ai.mjs" selftest`.

## Bàn giao mặc định: chỉ Godot + animation preview

Đầu ra chuẩn là `<asset>_sheet.png`, `<asset>.asset.json`, `<asset>.tres`, `<asset>.tscn` và `<asset>_<clip>_<direction>.gif` cho clip nhiều frame. Không xuất pack Unity/Web, source JSON nằm trong runtime pack, icon hoặc nhiều biến thể trừ khi task yêu cầu. GIF chỉ là preview cho người xem; Godot dùng PNG sheet cùng metadata/scene.
