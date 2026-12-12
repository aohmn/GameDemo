# AGENTS — INPUT

## Vai trò
INPUT sở hữu các thành phần nhận đầu vào cảm ứng nguyên thủy có thể tái sử dụng giữa nhiều module. Godot 4.8, Android, touch-first.

## Phạm vi
- Cung cấp component joystick cảm ứng dùng chung.
- Joystick chỉ phát vector chuẩn hóa trong khoảng -1..1 và vector ZERO khi thả.
- Không xử lý logic đi bộ, lái thuyền, tốc độ gameplay, camera hoặc bố cục điều khiển tổng hợp.
- Không phụ thuộc BASE, PLAYER, SHIP, CONTROL hoặc MAP.
- Module tiêu thụ chỉ dùng scene/API công khai trong thư mục api.

## Quy tắc
- Không truy cập node tree hoặc implementation nội bộ của module khác.
- Không nhận diện chế độ gameplay; consumer tự diễn giải vector.
- Hỗ trợ cảm ứng đa điểm bằng cách khóa một touch index cho mỗi joystick instance.
- Mỗi file GDScript tối đa 149 dòng vật lý.
- Không tuyên bố runtime đã kiểm tra. Chủ dự án xác nhận trên Android.

## File sở hữu
- `api/touch_joystick.tscn`: scene công khai để module khác tạo joystick.
- `presentation/touch_joystick.gd`: xử lý cảm ứng và vẽ joystick procedural; cung cấp public API `reset() -> void` để xóa trạng thái chạm và phát `vector_changed(Vector2.ZERO)`.

## Roadmap
- ROADMAP_INPUT.md là nguồn checklist chính.
- CONTROL sử dụng public scene joystick để tổ chức bố cục và camera; INPUT không phụ thuộc CONTROL.
