---
name: rig3d
description: Dựng khung xương 3D FK và xuất sprite pixel art 2.5D đa góc (8 hướng, cel-shading 3 cấp, viền 1px hậu kỳ, 10 animation dùng chung, mask ID, GIF, atlas <= 4096, Godot 4) bằng Rig3D trong Studio (0 npm dependencies).
---
# Rig3D

Công cụ Node.js thuần (0 npm deps, chạy tốt trên Termux/Android & PC) dựng nhân vật từ khung xương **3D FK** rồi rasterize sang **2.5D pixel art** (Z-buffer + cel-shading 2–3 cấp + viền chọn lọc 1px vẽ sau khi ghép).

## Lệnh CLI
```sh
# Liệt kê clip (tiết kiệm token, khỏi đọc cả file preset)
node Rig3D/rig3d.mjs clips Rig3D/presets/fisherman_alabaster.rig3d.json --json
node Rig3D/rig3d.mjs clips --json   # chỉ xem 10 clip dùng chung

# Xuất đủ 8 hướng + clip + atlas (<= 4096×4096) + Godot 4 + ID mask
node Rig3D/rig3d.mjs render Rig3D/presets/fisherman_alabaster.rig3d.json \
  --out .sprite-work/fisherman_3d --size 64 --masks --godot --json

# Render nhanh 1 vài clip / hướng cụ thể
node Rig3D/rig3d.mjs render <spec.rig3d.json> --out .sprite-work/test \
  --clip walk,swing --clip-angles S,E --no-gif --json

# Tự kiểm tra
node Rig3D/rig3d.mjs selftest
```

### Tùy chọn chính
- `--size N`: kích thước ô frame (`64`, `96`, `128`; mặc định lấy từ `canvas.size`).
- `--pitch DEG`: góc camera nhìn xuống (mặc định `18`, khuyên dùng `15`–`22`).
- `--clip all|<a,b>`: xuất tất cả clip hoặc danh sách clip cụ thể (sai tên → báo lỗi exit `1`).
- `--clip-angles S,SE,...`: **mặc định đủ 8 hướng** `S,SE,E,NE,N,NW,W,SW` (sai tên → báo lỗi exit `1`).
- `--fps N`: ghi đè FPS xuất clip.
- `--no-shared-clips`: bỏ gộp 10 animation dùng chung.
- `--masks`: xuất thêm `preview_8dir_mask.png` (ID vật liệu phẳng để debug clipping/z-fighting).
- `--godot`: xuất thêm `<name>.tres`, `<name>.tscn`, `<name>.asset.json` tương thích `handoff.mjs`.
- `--no-gif`: bỏ tạo GIF xem trước (mặc định chỉ tạo GIF cho hướng `S` và `E` cho nhẹ máy).
- `--json`: in 1 dòng JSON gọn (`ok: true` hoặc `ok: false` kèm `error`/`errors`).

## Hệ hướng (khớp màn hình)
`S=0°` (trước/xuống), `SE=315°` (xuống-phải), `E=270°` (phải), `NE=225°` (lên-phải), `N=180°` (sau/lên), `NW=135°` (lên-trái), `W=90°` (trái), `SW=45°` (xuống-trái).

Trục cơ thể (`+Z` = mặt trước): **`-X` = bên PHẢI (`R`)**, **`+X` = bên TRÁI (`L`)**.

## 10 Animation dùng chung (`lib/shared_clips.json`)
Tự động gộp vào mọi spec (trừ khi `useSharedClips: false` hoặc `--no-shared-clips`); clip trong preset cùng tên sẽ ghi đè bản dùng chung:
- `idle` (đứng), `walk` (đi), `run` (chạy), `swing` (chém), `hit` (trúng đòn)
- `fall` (ngã), `pickup` (nhặt đồ), `sit` (ngồi), `fishing_cast` (quăng cần), `fishing_reel` (cuốn dây)

## Kiểm tra lỗi & Atlas
- **Báo lỗi chặt**: sai tên xương (`parent`, `shape.bone`, pose trong `spec.clips`), thiếu xương cho clip dùng chung, sai `shapes[].type` (vd `elipsoid`), vật liệu (`material`, `specMaterial`, `scleraMaterial`), clip (`--clip`), hoặc hướng (`--clip-angles`) đều **báo lỗi và thoát mã `1`**, không trả `OK`.
- **Atlas**: tự xếp lưới (row-major) sao cho **mỗi chiều không vượt quá `4096px`**; tọa độ từng frame lưu chính xác trong `rig3d.json` và `<name>.tres`. Quá giới hạn `4096×4096` sẽ báo lỗi rõ ràng.

## Quy chuẩn dựng & tích hợp
- Dùng cổ chân tách riêng (`footL`/`footR` mở mũi `±10°`) + `capsule` ống chân + `ellipsoid` gót/mũi ủng (không dùng `box` thô).
- Giữ khoảng hở trục `z` cho tóc/nón/balo để tránh z-fighting ở góc `N`, `NE`, `NW`.
- Không ghi file tạm vào `Rig3D/`; xuất ra `.sprite-work/` hoặc `$TMPDIR/agent-<task>/` (xong thì xoá).
- Bàn giao Godot 4: `node handoff.mjs pack .sprite-work/<name>_3d --out ./godot_handoff` (chỉ giao khi `"ok":true`).
- Tích hợp `bundle.mjs`: truyền `*.rig3d.json` trong `assets` của `project.video.json`.
