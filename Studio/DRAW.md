# Vẽ 128×128 (AI đọc file này + examples/knight.draw.json là đủ)
KHÔNG gõ grid ký tự. Viết `<tên>.draw.json`, tool tự đổ bóng (sáng trên-trái) và viền.
- `colors`: chỉ màu gốc, tối đa 15 (nên ≤6).
- `parts`: mỗi phần là list lệnh `[loại, màu, số...]`: `e` cx cy rx ry · `r` x y w h bo · `l` x1 y1 x2 y2 dày1 dày2 (tay/chân) · `p` x1 y1 x2 y2 x3 y3…
- Thêm `"m"` đầu lệnh = vẽ đối xứng. Màu `"!tên"` = phẳng (mắt, chi tiết). Màu `"-"` = khoét.
- `order`: sau xuống trước.
- `clips`: mỗi frame `{part:[dx,dy,độ,trục_x,trục_y]}`; `"*"` áp cho mọi part không ghi.
- Chừa mép ≥4px. Chân đứng ở y≈120.

Vòng làm việc:
1. `node make.mjs a.draw.json --preview` → MỞ XEM `dist/art/a.png`, sửa số, lặp tối đa 3 lần.
2. `node make.mjs a.draw.json b.draw.json --video --draft` → asset Godot + video nháp. Bỏ `--draft` để xuất bản đăng.
3. Giao game: `dist/godot_handoff/`. Đăng mxh: `dist/video/`.

## Nhiều hướng, nhiều cỡ
- `views`: `s` là bản gốc; thêm `e`, `n` (4 hướng) hoặc cả `se`, `ne` (8 hướng). Mỗi view chỉ ghi `parts`/`order`/`clips` KHÁC bản gốc. `w, sw, nw` tự lật, ánh sáng vẫn trên-trái. Animation tên `walk_e`, `idle_nw`…
- `--sizes 64,128`: cùng một bản vẽ ra `ten_64`, `ten_128` (cao bằng nhau trong world Godot).
- `"zoom":0.6`: thu nhân vật trong khung. `"shade":2`: chỉnh độ dày bóng.

## Khớp (mẫu chuẩn: examples/knight.draw.json)
- `joints`: `{part:[cha|null, x_khớp, y_khớp]}`; pose chỉ ghi độ: `{"armR":-30,"foreR":-20}` (hoặc `[dx,dy,độ]`). Cha xoay thì con đi theo (kiếm con của cẳng tay).
- `order` nhận nhóm `["thighL","shinL"]`: liền khối, không lộ đường nối ở khớp.
- `"floor":122,"feet":["shinL","shinR"]`: tự ghim chân xuống đất mỗi khung.
- Nhìn ngang (quay phải): đùi âm = đá ra trước, gối dương = gập, khuỷu âm = gập.
