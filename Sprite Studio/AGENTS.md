# Vẽ sprite pixel art bằng JSON (Sprite Studio)

Folder này có: `Sprite-Studio-2_5.html` (tool vẽ, đừng sửa), `sprite-check.mjs` (kiểm tra JSON, đừng sửa).

## Quy trình bắt buộc
1. Viết MỘT file JSON `sprite-agent` vào `out/<tên>.json` (tạo folder `out` nếu chưa có). Không viết giải thích vào file.
2. Chạy: `node sprite-check.mjs out/<tên>.json --ascii 1 --html Sprite-Studio-2_5.html`
3. Nếu có dòng `LỖI`: sửa đúng lệnh được nêu (có ghi Frame, lớp, Lệnh #n) rồi chạy lại. Tối đa 5 vòng.
4. Xem bản ASCII: hình có đúng dáng không, có sát mép canvas không, màu có quá nhiều không. Chưa ổn thì sửa và chạy lại.
5. Khi in `OK, không có lỗi`: báo người dùng đường dẫn file. Họ mở bằng nút "Mở" hoặc dán JSON trong Sprite Studio.

## Khung JSON
```json
{"format":"sprite-agent","width":128,"height":128,"name":"walk","fps":8,
 "anchor":{"x":64,"y":124},
 "defs":{"arm":[ ...lệnh... ]},
 "frames":[{"clip":"walk","layers":[
   {"name":"Body","visible":true,"opacity":1,"commands":[ ...lệnh... ]}]}]}
```
Tọa độ là pixel, gốc ở góc trên trái. Màu `#RRGGBB` (hoặc tên màu CSS). Tùy chọn mỗi lệnh: `opacity` 0-1, `strokeWidth` 1-32.

## Lệnh vẽ
- `rect {x,y,w,h, fill?:false, outline?:"#.."}`
- `ellipse {cx,cy,rx,ry, fill?:false, outline?:"#.."}`
- `polygon {points:[[x,y],...], fill?:false, outline?:"#.."}`
- `path {d:"M10 10 C 20 0 40 0 50 10 L 50 40 Z", outline?:"#.."}` hình tô kín, cú pháp SVG (M L H V C S Q T A Z). Dùng cho thân, đầu, tóc, áo.
- `curve {from,control1,control2,to}` nét Bezier. `line {from,to}`. `pixel {x,y}`.
- `group {commands:[...], translate:[dx,dy], rotate:độ, scale:n, pivot:[x,y], flipX:true}`
- `use {ref:"tên trong defs", translate, rotate, pivot, scale, flipX}` dùng lại bộ phận đã định nghĩa.
- Thêm `"mirror":true` vào bất kỳ lệnh nào để lấy đối xứng qua trục dọc giữa canvas (`"axis":x` để đổi trục).

## Quy tắc vẽ
- Layer từ sau ra trước: Shadow, Body, Details, Outline (outline cuối).
- Vẽ khối lớn trước (path/ellipse/rect), chi tiết sau. Tối đa 12 màu, mỗi vật liệu 3 tông (tối/gốc/sáng), ánh sáng từ trên-trái.
- Chừa lề 4px quanh hình. Chân chạm đáy, gần anchor.
- Animation: định nghĩa tay/chân/đuôi MỘT LẦN trong `defs`, mỗi frame dùng `use` với `translate`/`rotate` nhỏ quanh khớp (`pivot`). Giữ nguyên bảng màu và thân.
- `pivot` đặt đúng tại khớp (vai, hông) của bộ phận trong defs, nếu không bộ phận sẽ xoay lệch.
- Ưu tiên ít lệnh nhưng đúng hình. JSON phải đóng đủ ngoặc.
