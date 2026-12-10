# AGENTS — SHIP

## Vai trò
SHIP sở hữu phương tiện thuyền: scene 3D, điều khiển, trạng thái lái và API công khai. Godot 4.7, Android landscape, touch-first.

## Phạm vi
- SHIP là nơi duy nhất sở hữu chuyển động thuyền trên mặt nước.
- Joystick 360° điều khiển hướng tương đối theo trục màn hình/camera tại thời điểm chạm; độ đẩy quyết định tốc độ mục tiêu.
- Khi thả joystick, thuyền giảm tốc từ từ theo quán tính.
- Camera do SHIP sở hữu, bám theo vị trí thuyền nhưng dùng transform world-space độc lập; không kế thừa góc xoay của thuyền hoặc MAP. Vuốt nửa phải màn hình để xoay camera ngang/dọc, pitch giới hạn từ -15° đến -75°. Vuốt lên làm góc nhìn ngẩng hơn, vuốt xuống làm góc nhìn chúi xuống.
- Hướng joystick được quy chiếu theo góc camera tại thời điểm bắt đầu chạm.
- Player không được di chuyển trên mặt nước; chỉ thuyền thuộc SHIP được đi trên biển.
- MAP sở hữu biển, vùng và địa danh; không sở hữu camera điều khiển hoặc chuyển động thuyền.
- BASE sở hữu bến và lối đi trên đảo; SHIP nhận berth ID qua hợp đồng công khai khi tích hợp.
- Không sở hữu gameplay câu cá, dữ liệu vùng biển, tiền hoặc quyền mở khóa.

## Quy tắc
- Module khác chỉ dùng scene/API công khai trong `api/`; không truy cập node tree hoặc script presentation.
- Không phụ thuộc MAP hoặc BASE implementation.
- Joystick dùng scene công khai `res://modules/input/api/touch_joystick.tscn`.
- Không tạo Autoload gameplay.
- GDScript typed, snake_case, mỗi file tối đa 149 dòng vật lý.
- Static review only; không chạy Godot/editor/binary và không tuyên bố đã test Android.
- Chỉ đánh dấu roadmap hoàn thành sau khi chủ dự án xác nhận trên Android.

## Public API
Scene công khai: `res://modules/ship/api/ship_vessel.tscn`.

Script/API công khai gắn ở root scene: `ShipVessel`.
- `set_controls_enabled(enabled: bool) -> void`: bật/tắt joystick.
- `request_stop() -> void`: bỏ ga; thuyền giảm tốc theo quán tính.
- `get_position_snapshot() -> Vector3`: vị trí toàn cục hiện tại.
- `get_heading_degrees() -> float`: hướng mũi thuyền theo độ.
- Signal `controls_enabled_changed(enabled: bool)`.

Consumer chỉ gọi các method trên và dùng snapshot; không đọc biến nội bộ hoặc node con.

## File sở hữu
- `api/ship_vessel.tscn`: thuyền 3D placeholder, collision, camera orbit world-space do SHIP sở hữu và joystick.
- `api/ship_vessel.gd`: public ShipVessel, xử lý joystick, gia tốc, giảm tốc quán tính, hướng thuyền và camera orbit cảm ứng độc lập với góc xoay thuyền/MAP.

## Phụ thuộc
- INPUT: chỉ dùng public scene joystick; INPUT không xử lý tốc độ hoặc gameplay thuyền.
- MAP instances public scene `ship_vessel.tscn`; BASE mở MAP và MAP có thể quay về BASE qua public scene. Berth ID, neo đậu tại bến, lên/xuống thuyền và quyền sở hữu vẫn chưa tích hợp.

## Roadmap
- `ROADMAP_SHIP.md` là checklist chính.
- Code prototype đầu tiên đã được thêm; mọi checklist vẫn chờ chủ dự án xác nhận trên Android.
