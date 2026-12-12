# AGENTS — MAP

## Vai trò
MAP sở hữu bản đồ đại dương, vùng biển, địa danh và điểm câu. SHIP sở hữu thuyền và chuyển động; CONTROL sở hữu điều khiển cảm ứng và camera. Godot 4.8, Android landscape, touch-first, 3D Stud-Voxel.

## Phạm vi
- Sở hữu vùng biển, dữ liệu vùng/địa danh, hiển thị bản đồ, trang trí địa danh và ranh giới vùng nước.
- Hiển thị và bố trí thuyền bằng public scene/API của SHIP; không sở hữu chuyển động, joystick hoặc camera điều khiển.
- Không điều khiển đảo tàu BASE.
- Không sở hữu loài cá, đấu cá, ngày đêm/thời tiết hoặc kinh tế.
- Chỉ giao tiếp module khác qua public API, signals và ID.

## Quy tắc
- Public facade: `api/map_api.gd`; consumer không preload implementation hoặc truy cập node tree MAP.
- Dữ liệu cấu hình lưu bằng Resource `.tres`.
- Snapshot trả qua API phải độc lập, không cho consumer sửa dữ liệu nguồn.
- GDScript typed, snake_case, spaces indentation; mỗi file tối đa 149 dòng vật lý.
- Touch-first; không phụ thuộc chuột/bàn phím.
- Không chạy Godot/game/editor; chỉ static review. Không tuyên bố đã test Android.
- Chỉ đánh dấu roadmap hoàn thành sau khi chủ dự án xác nhận test trên Android.

## File sở hữu
- `api/map_api.gd`: facade truy vấn vùng/địa danh và chọn địa danh.
- `api/map_location_snapshot.gd`: snapshot độc lập cho consumer.
- `api/ocean_water.tscn`, `api/ocean_water.gd`: public scene mặt biển dùng chung (`configure(size, island_radius, island_center)`).
- `data/map_location_data.gd`, `data/map_region_data.gd`: Resource cấu hình.
- `data/locations/*.tres`, `data/regions/region_1.tres`: dữ liệu vùng 1 Đảo Nắng.
- `presentation/map_world.gd`: tạo cảnh đảo, ranh giới nước và marker; instance thuyền qua public API SHIP; kết nối FishingSession và khóa/mở điều khiển theo lifecycle phiên câu.
- `presentation/map_fishing_pose.gd`: helper nối sự kiện công khai của `FishingSession` tới API trình diễn nhân vật trên `ShipVessel`.
- `presentation/map_ocean_presentation.gd`, `presentation/ocean_water.gdshader`: shader biển deep/mid/shallow, bờ nông rộng 25 units với noise, seabed sand/rock procedural, caustic, hai dải foam và glint vuông; không đọc screen/depth texture.
- `presentation/map_ocean_effects.gd`: foam voxel dọc bờ đảo, 10 bóng cá chuyển động quanh điểm câu và wake cube fade 1.5 giây.
- `presentation/map_landmark_builder.gd`: dựng trang trí procedural riêng cho 8 địa danh bằng mesh nhẹ.
- `scenes/map_overview.tscn`: cảnh bản đồ độc lập.

## Public API
- Public scene `res://modules/map/api/map_overview.tscn`: điểm vào để mở bản đồ đại dương.
- Public scene `res://modules/map/api/ocean_water.tscn`: mặt biển tái sử dụng; gọi `configure(size: Vector2, island_radius: float, island_center: Vector2 = Vector2.ZERO)`.
- `MapAPI.get_region_id() -> String`
- `MapAPI.get_region_name() -> String`
- `MapAPI.get_region_size() -> Vector2`
- `MapAPI.get_island_radius() -> float`
- `MapAPI.get_locations() -> Array[MapLocationSnapshot]`
- `MapAPI.select_location(location_id: String) -> MapLocationSnapshot` (null nếu ID không hợp lệ)
- `MapAPI.get_selected_location_id() -> String`
- Signal `location_selected(location_id: String)`

## Phụ thuộc công khai
- SHIP: instance `res://modules/ship/api/ship_vessel.tscn` và dùng kiểu `ShipVessel`; gọi `set_controls_enabled(enabled: bool)`; không truy cập node con hoặc script nội bộ.
- FISHING: instance `res://modules/fishing/api/fishing_session.tscn`; kết nối `session_started` / `session_ended` trước khi gọi `setup(_ship)`; gọi `end_session()` khi MAP thoát.
- MAP không gửi input hoặc cập nhật vị trí thuyền; SHIP nhận input từ CONTROL và tự xử lý chuyển động.
- Quay về đảo: mở composition entry scene `res://scenes/game_root.tscn` để GameRoot lắp ghép lại BASE + SHIP; MAP không preload hoặc điều khiển implementation BASE.

## Roadmap
Nguồn checklist: `ROADMAP_MAP.md`. MAP-01/MAP-02 chưa được xác nhận hoàn thành trên Android.
