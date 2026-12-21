# World assets: trees and tiles

## 1. Cây cối & Tán lá (`"kind": "tree"` hoặc `"foliage"`)
- **Dáng bất đối xứng tự nhiên**: không dùng 1 hình tròn đơn điệu; ghép thân chính + rễ bành bằng `capsule` (`points` thuôn dần), đặt gốc chạm `anchor`.
- **Tán lá nhiều tầng (3 lớp)**:
  1. Lớp bóng tán sau (`$leaf_dk`) bằng 3–5 `ellipse`/`path` xếp lệch cụm.
  2. Lớp tán chính (`$leaf_mid`) + `alphaLock` bóng râm góc dưới-phải.
  3. Lớp cụm lá & highlight đỉnh (`scatter` với `shape: "leaf"`, `seed` cố định, `cx/cy/rx/ry` ôm từng cụm tán, ưu tiên phần trên-trái đón sáng).
- Pixel art: `autoOutline: "#191324"`, `shade: false`, `groundShadow: true`. Semi-HD (`"style": "semi-hd"`): tắt `autoOutline` cứng hoặc dùng `celShade` + highlight `gradient: "smooth"`.


## 4. Tilemap liền mạch & Dải viền (`"kind": "tile"` hoặc `"tilemap"`)
- Kích thước chuẩn `16×16`, `32×32`, `48×48`, hoặc `64×64`.
- Bắt buộc đặt `"tileable": true`, `"autoOutline": false`, `"shade": false`, `"groundShadow": false`.
- Phủ kín nền bằng `rect` toàn canvas (`x:0, y:0, w:W, h:H`, kết hợp `dither: "bayer4"`/`"bayer2"` hoặc `noise` `pattern: "speckle"|"stone"|"water"` để tạo bề mặt tự nhiên).
- Mọi chi tiết chạm hoặc gần mép (viên gạch, cỏ `scatter` `shape: "blade"`, sỏi `circle`, `noise`, rãnh nước `path`) tự động cuộn qua mép đối diện nhờ `"tileable": true`.
- Chạy `sprite-check` (kiểm tra cả alpha lẫn độ lệch màu RGB giữa 2 mép đối diện) phải không có cảnh báo `mép tile chưa khớp`; dùng checker để xác nhận alpha/độ lệch RGB mép tile.
- **Dải viền chuyển tiếp 1 cạnh (`edge_*`, `"tileMode": "x"`)**: tham khảo 3 mẫu sẵn trong `presets/templates/edge_grass_dirt.json`, `edge_grass_river.json`, `edge_grass_pond.json` (tự khớp trái–phải, chống cảm giác đường dán băng keo / bờ sông cắt thước kẻ).

