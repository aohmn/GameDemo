# GameDemo

GameDemo là game 3D mobile câu cá và tu tiên, đang phát triển theo vertical slice M1 trên Godot 4.7 (GL Compatibility).

[![Godot Check](https://github.com/aohmn/GameDemo/actions/workflows/godot-check.yml/badge.svg)](https://github.com/aohmn/GameDemo/actions/workflows/godot-check.yml)

## How to run M1 (3D)

1. Mở project bằng **Godot 4.7** (chọn thư mục chứa `project.godot`).
2. Nhấn **F6** để chạy scene `main.tscn`, hoặc **F5** để chạy project.
3. Player xuất hiện tại `(0, 1, 0)`; di chuyển về phía hồ nước màu xanh.
4. Khi vào vùng điểm câu, nút **Câu cá** xuất hiện. Nhấn nút để bắt đầu.
5. Chờ cá cắn câu (2–5 giây), sau đó chạm màn hình hoặc nhấn chuột trái trong lúc trạng thái BITE để kéo cá.
6. Khi bắt thành công, cá hiện lên cạnh hồ và thanh tu vi tăng. Tiến trình được lưu tại `user://save.cfg`.

### Điều khiển

- **Điện thoại:** joystick ảo bên trái để di chuyển; kéo bên phải để xoay camera; chạm màn hình khi cá cắn câu.
- **PC:** WASD để di chuyển; kéo chuột ở nửa phải màn hình để xoay camera; nhấn chuột trái khi cá cắn câu.

Hiện có 3 loài cá đã có model low-poly riêng: River Carp, Silver Minnow và Jade Catfish. Spirit Koi, Thunder Eel và Golden Dragonfish hiện vẫn dùng model sphere placeholder.
