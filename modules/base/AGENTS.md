# AGENTS — BASE

## Vai trò
BASE quản lý căn cứ là một hòn đảo tự nhiên cố định giữa đại dương. Công nghệ Godot 4.8, GDScript, Android, 3D Stud-Voxel.

## Phạm vi
- Sở hữu địa hình đảo, bờ biển, bãi cát, lối đi, khu vực ngoài trời và các điểm tương tác.
- Đảo là địa hình cố định; không có hình dáng tàu và không có cơ chế di chuyển đảo.
- Không sở hữu bản đồ/ngư trường, kinh tế, trang bị hoặc dữ liệu bộ sưu tập.
- Không thêm gameplay sinh tồn, thu gom tài nguyên, crafting sinh tồn hoặc xây dựng sandbox.

## Quy tắc di chuyển — BẮT BUỘC
- PLAYER chỉ được đi bộ trên phần đất liền có thể đi lại: đất, cỏ, cát, lối đi và cầu cảng có collision.
- PLAYER tuyệt đối không được đi, chạy, bơi hoặc tự di chuyển trên mặt nước. Không cho phép player đi xuyên mép đảo xuống biển.
- Nước là vùng di chuyển dành riêng cho thuyền. Chỉ phương tiện thuộc module SHIP được phép di chuyển trên mặt nước.
- Bờ đảo phải có địa hình/collision chặn player tại ranh giới đất-nước; không dùng mặt nước như mặt sàn hoặc đường đi của PLAYER.
- Lên/xuống thuyền chỉ qua điểm tương tác tại bến; logic sở hữu thuyền và chuyển trạng thái người lái thuộc SHIP. BASE chỉ cung cấp bến và điểm tiếp cận trên đất.
- Không triển khai bơi hoặc lặn cho PLAYER trừ khi chủ dự án thay đổi quy tắc này một cách rõ ràng.

## Quy tắc
- Chỉ giao tiếp module khác qua public API/signals và ID.
- Không truy cập node tree hoặc implementation của module khác.
- Ưu tiên mesh/material procedural và asset tự tạo; không dùng asset ngoài.
- Thiết kế touch-first, phù hợp Android; tránh chi phí render không cần thiết.
- Mỗi file GDScript tối đa 149 dòng vật lý.
- Không tuyên bố runtime đã kiểm tra. Chủ dự án xác nhận trên Android.

## Public API & Scene
- `res://modules/base/api/base_island_overview.tscn`: public scene đảo BASE.
- `res://modules/base/api/base_root.tscn`: public composition scene; root `BaseIslandRoot.get_public_api() -> BaseAPI` cung cấp facade cho GameRoot mà không truy cập node tree nội bộ.
- `api/base_api.gd` (`BaseAPI`, node `BaseAPI` trên `res://modules/base/api/base_island_overview.tscn`):
  - `signal boarding_requested(berth_id: StringName, dock_position: Vector3)`: phát yêu cầu lên thuyền tại bến; payload chỉ chứa berth ID và điểm xuống thuyền an toàn, không gửi Node reference.
  - `has_berth(berth_id: StringName) -> bool`: xác nhận berth có trong BASE.
  - `get_berth_world_position(berth_id: StringName) -> Vector3`: vị trí world-space của Marker3D neo thuyền.
  - `get_berth_heading_degrees(berth_id: StringName) -> float`: hướng world-space của berth.
  - `get_disembark_position(berth_id: StringName) -> Vector3`: điểm an toàn trên cầu cảng để PLAYER xuống thuyền.
  - `get_dock_position(berth_id: StringName) -> Vector3`: tương thích API cũ, trả điểm xuống thuyền.
  - `is_player_near_berth(berth_id: StringName) -> bool`: kiểm tra PLAYER trong bán kính tương tác 8 m.
  - `request_boarding(berth_id: StringName, dock_position: Vector3) -> bool`: chỉ phát signal nếu berth hợp lệ, dock position khớp điểm an toàn và PLAYER đang trong bán kính 8 m.
  - `set_player_handoff_active(active: bool) -> bool`: bật/tắt bàn giao nhân vật sang SHIP (dừng di chuyển, ẩn `PlayerVisual`, tắt collision và joystick khi active; khôi phục khi inactive).
  - `set_player_world_position(position: Vector3) -> bool`: đặt vị trí world-space cho `PlayerCharacter` và xóa vận tốc/input dư.
  - `get_player_world_position() -> Vector3`: lấy vị trí world-space hiện tại của `PlayerCharacter`. Module khác không được truy cập trực tiếp node `PlayerCharacter`.
  - `set_player_camera_active(active: bool) -> bool`: bật/tắt camera theo dõi của PLAYER để GameRoot bàn giao quyền camera giữa BASE và SHIP; trả `false` nếu player/controller chưa sẵn sàng.

## File sở hữu
- `api/base_api.gd`: facade công khai `BaseAPI` cung cấp berth transform, điểm xuống an toàn, kiểm tra vùng tương tác và phát tín hiệu yêu cầu lên thuyền; khóa tương tác bến khi player đang handoff.
- `api/base_root.gd`, `api/base_root.tscn`: composition wrapper công khai, trả `BaseAPI` qua `get_public_api()`.
- `MarinaBerth02Anchor` và `MarinaDisembarkPoint` trong `scenes/base_island_overview.tscn`: marker công khai nội bộ BASE xác định transform neo berth 02 và điểm đứng an toàn trên cầu cảng.
- `api/base_island_overview.tscn`: wrapper công khai của scene đảo.
- `scenes/base_island_overview.tscn`: scene chính BASE, gồm địa hình đảo mesh tam giác low-poly nhiều tầng cao độ, mặt cỏ đi bộ, sườn cát, vách đá phân lớp và nền đá ngập nước; lối đi trung tâm, bốn khu tiện ích ngoài trời, cầu dẫn xuống bến MARINA có ba vị trí neo trực quan, sàn câu cá FISHING PIER, cây trang trí, console và giao diện đài chỉ huy.
- `presentation/terrain/island_terrain_builder.gd`: dựng mesh địa hình đảo procedural có đường viền bất quy tắc, các mặt tam giác phẳng và màu theo lớp địa chất.
- `presentation/terrain/island_shallows_builder.gd`: dựng đáy biển nông-sâu, đá ngầm, cỏ biển và cụm cây ven đảo bằng mesh procedural.
- `presentation/terrain/island_terrain_material.tres`: vật liệu màu đỉnh cho mesh địa hình. Địa hình đi bộ chính là đỉnh đảo phẳng; bến có collision riêng.
- `presentation/bridge/bridge_console.gd`: giao diện chọn ngư trường qua public `MapAPI`; nút `RA KHƠI` và `LÊN THUYỀN` chỉ hiện khi `BaseAPI.is_player_near_berth()` xác nhận PLAYER trong vùng tương tác; thao tác lên thuyền lấy điểm cầu cảng từ `BaseAPI.get_disembark_position()` và gọi `BaseAPI.request_boarding()`, không hardcode tọa độ bến trong UI.
- `presentation/bridge/ocean_map_view.gd`: bản đồ đại dương vẽ procedural, hiển thị địa hình và điểm ngư trường, hỗ trợ chạm chọn.
- `scenes/player_character.tscn`: `CharacterBody3D`, collision, camera bám theo, instance joystick từ public scene `res://modules/input/api/touch_joystick.tscn` và instance hình ảnh nhân vật từ public scene `res://modules/player/api/player_visual.tscn`.
- `presentation/player/player_controller.gd`: điều khiển CharacterBody3D, nhận vector từ `TouchJoystick`, di chuyển theo hướng camera, theo dõi nhân vật và xoay camera bằng thao tác vuốt ở nửa phải màn hình. Public `set_camera_active(bool)` chỉ bật/tắt `FollowCamera.current`, không thay đổi trạng thái di chuyển.

## Phụ thuộc
- BASE sử dụng joystick qua scene/API công khai của INPUT; không preload script hoặc truy cập implementation nội bộ INPUT.
- BASE chịu trách nhiệm camera khám phá khi PLAYER đi bộ trên đảo; vuốt nửa phải màn hình xoay camera, joystick bên trái vẫn dành cho di chuyển.
- BASE chịu trách nhiệm mặt đất và ranh giới collision ngăn player đi xuống nước. SHIP sở hữu phương tiện và chuyển động trên nước; tích hợp qua public API.
- BASE sử dụng hình ảnh nhân vật chính qua public scene `res://modules/player/api/player_visual.tscn`; không sở hữu mesh/material nhân vật và không truy cập implementation nội bộ PLAYER.
- MAP có thể mở scene đảo qua public scene `res://modules/base/api/base_island_overview.tscn`; không preload implementation BASE.
- BASE sử dụng môi trường bầu trời, sương mù, ánh sáng và mây voxel qua public scene `res://modules/world/api/sky_environment.tscn` của WORLD; không preload script hoặc truy cập node nội bộ WORLD.

## Roadmap
- ROADMAP_BASE.md là nguồn checklist chính.
- BASE-01, BASE-02 và BASE-03 chỉ được đánh dấu [x] sau khi chủ dự án xác nhận kết quả trên Android.
