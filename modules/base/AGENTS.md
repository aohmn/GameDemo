# AGENTS — BASE

## Vai trò
BASE quản lý căn cứ là một hòn đảo tự nhiên cố định giữa đại dương. Công nghệ Godot 4.7, GDScript, Android, 3D Stud-Voxel.

## Phạm vi
- Sở hữu địa hình đảo, bờ biển, bãi cát, lối đi, khu vực ngoài trời và các điểm tương tác.
- Đảo là địa hình cố định; không có hình dáng tàu và không có cơ chế di chuyển đảo.
- Không sở hữu bản đồ/ngư trường, kinh tế, trang bị hoặc dữ liệu bộ sưu tập.
- Không thêm gameplay sinh tồn, thu gom tài nguyên, crafting sinh tồn hoặc xây dựng sandbox.

## Quy tắc
- Chỉ giao tiếp module khác qua public API/signals và ID.
- Không truy cập node tree hoặc implementation của module khác.
- Ưu tiên mesh/material procedural và asset tự tạo; không dùng asset ngoài.
- Thiết kế touch-first, phù hợp Android; tránh chi phí render không cần thiết.
- Mỗi file GDScript tối đa 149 dòng vật lý.
- Không tuyên bố runtime đã kiểm tra. Chủ dự án xác nhận trên Android.

## File sở hữu
- `scenes/base_island_overview.tscn`: scene chính BASE, gồm địa hình đảo mesh tam giác low-poly nhiều tầng cao độ, mặt cỏ đi bộ, sườn cát, vách đá phân lớp và nền đá ngập nước; lối đi trung tâm, bốn khu tiện ích ngoài trời, cầu dẫn xuống bến MARINA có ba vị trí neo trực quan, sàn câu cá FISHING PIER, cây trang trí, console và giao diện đài chỉ huy.
- `presentation/terrain/island_terrain_builder.gd`: dựng mesh địa hình đảo procedural có đường viền bất quy tắc, các mặt tam giác phẳng và màu theo lớp địa chất.
- `presentation/terrain/island_terrain_material.tres`: vật liệu màu đỉnh cho mesh địa hình. Địa hình đi bộ chính là đỉnh đảo phẳng; bến có collision riêng.
- `presentation/bridge/bridge_console.gd`: giao diện đài chỉ huy, lấy danh sách và lựa chọn ngư trường qua public `MapAPI`.
- `presentation/bridge/ocean_map_view.gd`: bản đồ đại dương vẽ procedural, hiển thị địa hình và điểm ngư trường, hỗ trợ chạm chọn.
- `scenes/player_character.tscn`: nhân vật 3D Stud-Voxel, collision, camera bám theo và instance joystick từ public scene `res://modules/input/api/touch_joystick.tscn`.
- `presentation/player/player_controller.gd`: điều khiển CharacterBody3D, nhận vector từ `TouchJoystick`, di chuyển theo hướng camera và theo dõi nhân vật.

## Phụ thuộc
- BASE sử dụng joystick qua scene/API công khai của INPUT; không preload script hoặc truy cập implementation nội bộ INPUT.

## Roadmap
- ROADMAP_BASE.md là nguồn checklist chính.
- BASE-01, BASE-02 và BASE-03 chỉ được đánh dấu [x] sau khi chủ dự án xác nhận kết quả trên Android.
