# UI and VFX

## 2. Giao diện UI Game (`"kind": "ui"`)
- Đặt `"autoOutline": false`, `"shade": false`, `"groundShadow": false`.
- **Khung/Nút/Thanh**: dùng `rect` có `r: 4..10`, `outline: "$border"`, `strokeWidth: 1..2`, và `bevel: {"light": "$hi", "dark": "$sh", "size": 1..2}` để tạo cạnh nổi 3D rõ nét; thêm highlight mảnh phía trên và bóng hắt bên trong.
- **9-slice**: khai báo `"designSpec": {"kind": "ui", "slice": [top, right, bottom, left]}` để dùng khung co giãn trong engine game và dùng nó trong Godot khi render UI.
- **Icon/Thanh máu/Huy hiệu**: dùng `ring`/`arc` cho thanh tròn/đồng hồ, `path` hoặc `ribbon` sắc nét cho biểu tượng kiếm/tim/khiên, xoay trực tiếp bằng `rotate`, căn mép theo bội số `16px`/`32px` khi cần ghép UI grid.


## 3. Hiệu ứng VFX (`"kind": "vfx"`)
- Đặt `"autoOutline": false`, `"shade": false`, `"groundShadow": false`, `"pixelPerfect": false`.
- Dùng nhiều frame (`fps: 12..16`) thể hiện rõ vòng đời: tụ lực -> bùng nổ/chém -> tàn dư tan biến.
- **Vệt chém / Vòng xung kích**: `arc`, `ring` hoặc `ribbon` thuôn nhọn với `startAngle` / `endAngle` trượt góc qua từng frame, kết hợp `"gradient": "smooth"` và `"stops"` RGBA tan dần về `#RRGGBB00`.
- **Phát sáng & Tia lửa**: tách layer ánh sáng riêng có `"blend": "add"` hoặc `"screen"`; rải tia sáng bằng `scatter` (`shape: "diamond"` hoặc `"plus"`, `angleRange`, `opacityRange: [0.3, 1]`).

