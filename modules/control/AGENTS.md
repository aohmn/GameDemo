# AGENTS — CONTROL

## Vai trò
CONTROL sở hữu lớp điều khiển cảm ứng kết hợp cho các phương tiện: joystick và rig camera bám cố định theo mục tiêu. Godot 4.8, Android landscape, touch-first.

## Phạm vi
- Tổ chức component joystick dùng chung từ INPUT thành bộ điều khiển công khai.
- Nhận joystick 360°; không nhận gesture camera.
- Camera cố định world-space, chỉ bám theo vị trí mục tiêu; không kế thừa yaw của thuyền và không nhận gesture.
- Không sở hữu chuyển động, tốc độ, hướng hoặc gameplay của phương tiện.
- Không phụ thuộc SHIP hoặc MAP.

## Quy tắc
- Consumer chỉ dùng public scene/API trong `api/`.
- Joystick được lấy từ public scene INPUT; không truy cập implementation INPUT.
- GDScript typed, snake_case, spaces indentation; mỗi file tối đa 149 dòng vật lý.
- Không chạy Godot/game/editor/binary; chỉ static review. Không tuyên bố đã test Android.
- Chỉ đánh dấu roadmap hoàn thành sau khi chủ dự án xác nhận trên Android.

## Public API
Scene công khai: `res://modules/control/api/control_rig.tscn`.
Script công khai: `ControlRig`.
- Signal `joystick_changed(value: Vector2)`: vector chuẩn hóa trong miền -1..1, phát ZERO khi tắt điều khiển.
- `set_follow_position(ship_position: Vector3) -> void`: đặt camera pivot ở mục tiêu +34 m; camera cách pivot 18 m theo world -Z, yaw cố định, pitch -62°, FOV 45°.
- `get_camera_yaw() -> float`: góc yaw world-space để consumer quy chiếu hướng joystick.
- `set_controls_enabled(enabled: bool) -> void`: bật/tắt nhận input và hiển thị joystick.
- `set_camera_active(active: bool) -> void`: bật/tắt Camera3D của rig; GameRoot dùng để chuyển quyền camera giữa BASE và SHIP.

## File sở hữu
- `api/control_rig.gd`: public API, joystick relay và camera cố định.
- `api/control_rig.tscn`: camera, HUD và joystick instance từ INPUT.

## Phụ thuộc
- INPUT: dùng public scene `res://modules/input/api/touch_joystick.tscn`.
- Consumer như SHIP chỉ kết nối signal và gọi public methods; không truy cập node con hoặc biến nội bộ.
