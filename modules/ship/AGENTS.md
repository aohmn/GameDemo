# AGENTS — SHIP

## Vai trò
SHIP sở hữu phương tiện thuyền: scene 3D, chuyển động, trạng thái lái và API công khai. Godot 4.7, Android landscape, touch-first.

## Phạm vi
- SHIP là nơi duy nhất sở hữu chuyển động thuyền trên mặt nước.
- Nhận vector joystick và camera yaw từ public API CONTROL; tự diễn giải thành hướng lái, tốc độ mục tiêu.
- Quy đổi hai trục joystick theo hướng nhìn camera; đọc camera yaw liên tục khi xử lý vật lý.
- Khi vector joystick về ZERO, thuyền giảm tốc từ từ theo quán tính.
- Không sở hữu joystick, gesture cảm ứng hoặc camera orbit.
- Camera/joystick do CONTROL sở hữu; SHIP chỉ cung cấp vị trí bám và đọc camera yaw qua API.
- Player không được di chuyển trên mặt nước; chỉ thuyền thuộc SHIP được đi trên biển.
- MAP sở hữu biển, vùng và địa danh; không sở hữu điều khiển thuyền hoặc camera.
- BASE sở hữu bến và lối đi trên đảo; SHIP nhận berth ID qua hợp đồng công khai khi tích hợp.
- Không sở hữu gameplay câu cá, dữ liệu vùng biển, tiền hoặc quyền mở khóa.

## Quy tắc
- Module khác chỉ dùng scene/API công khai trong `api/`; không truy cập node tree hoặc script presentation.
- Không phụ thuộc MAP hoặc BASE implementation.
- Dùng public scene/API `res://modules/control/api/control_rig.tscn` và kiểu `ControlRig`; không truy cập node con.
- Không tạo Autoload gameplay.
- GDScript typed, snake_case, mỗi file tối đa 149 dòng vật lý.
- Static review only; không chạy Godot/editor/binary và không tuyên bố đã test Android.
- Chỉ đánh dấu roadmap hoàn thành sau khi chủ dự án xác nhận trên Android.

## Public API
Scene công khai: `res://modules/ship/api/ship_vessel.tscn`.

Script/API công khai gắn ở root scene: `ShipVessel`.
- `set_controls_enabled(enabled: bool) -> void`: bật/tắt điều khiển qua CONTROL.
- `request_stop() -> void`: bỏ ga; thuyền giảm tốc theo quán tính.
- `get_position_snapshot() -> Vector3`: vị trí toàn cục hiện tại.
- `get_heading_degrees() -> float`: hướng mũi thuyền theo độ.
- `get_rod_tip_position() -> Vector3`: vị trí world của đầu cần câu, bao gồm chuyển động trình diễn của thuyền.
- Signal `controls_enabled_changed(enabled: bool)`.

Consumer chỉ gọi các method trên và dùng snapshot; không đọc biến nội bộ hoặc node con.

## File sở hữu
- `api/ship_vessel.tscn`: public CharacterBody3D, collision và instance public CONTROL rig + presentation.
- `api/ship_vessel.gd`: public ShipVessel, gia tốc, giảm tốc quán tính, hướng thuyền và API đầu cần câu; quy đổi joystick theo camera yaw qua API CONTROL.
- `presentation/ship_presentation.gd`: dựng thuyền voxel bằng 5 mesh vertex-color; bob/roll/nâng mũi chỉ tác động presentation.

## Phụ thuộc
- CONTROL: dùng public scene `res://modules/control/api/control_rig.tscn`; SHIP gửi vị trí bám, đọc camera yaw và nhận vector joystick qua signal.
- MAP instances public scene `ship_vessel.tscn`; BASE mở MAP và MAP có thể quay về BASE qua public scene. Berth ID, neo đậu tại bến, lên/xuống thuyền và quyền sở hữu vẫn chưa tích hợp.

## Roadmap
- `ROADMAP_SHIP.md` là checklist chính.
- Code prototype đầu tiên đã được thêm; mọi checklist vẫn chờ chủ dự án xác nhận trên Android.
