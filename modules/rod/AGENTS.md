# AGENTS — ROD

## Vai trò
ROD sở hữu dữ liệu cấu hình và trạng thái trang bị câu cá (cần câu, máy câu, dây câu, mồi). Godot 4.8, GDScript, Android landscape.

## Phạm vi hiện tại (ROD-01)
- Chuẩn hóa lớp dữ liệu Resource cho 4 nhóm trang bị: `RodData`, `ReelData`, `LineData`, `BaitData`.
- Chưa triển khai gameplay câu cá, vật lý dây/cần, cửa hàng, UI hoặc `RodAPI` (thuộc các task sau).

## Danh sách file
- `data/rod_data.gd`: Resource `RodData` (`id`, `display_name`, `description`, `control_power`, `max_cast_distance`).
- `data/reel_data.gd`: Resource `ReelData` (`id`, `display_name`, `description`, `drag_force`, `retrieve_speed`).
- `data/line_data.gd`: Resource `LineData` (`id`, `display_name`, `description`, `max_tension`, `break_tolerance`).
- `data/bait_data.gd`: Resource `BaitData` (`id`, `display_name`, `description`, `target_fish_groups`, `attraction_bonus`).
- `data/rods/bamboo_rod.tres`, `data/reels/starter_reel.tres`, `data/lines/nylon_line.tres`, `data/baits/shrimp_bait.tres`: dữ liệu mẫu `.tres`.

## Ý nghĩa các trường Resource
- `id: StringName`: định danh ổn định của trang bị.
- `display_name: String`: tên hiển thị.
- `description: String`: mô tả ngắn.
- `RodData`: `control_power` (khả năng kiểm soát cá), `max_cast_distance` (tầm quăng tối đa).
- `ReelData`: `drag_force` (lực kéo), `retrieve_speed` (tốc độ thu dây).
- `LineData`: `max_tension` (giới hạn chịu tải), `break_tolerance` (độ bền chống đứt dây).
- `BaitData`: `target_fish_groups` (nhóm cá thu hút), `attraction_bonus` (hệ số thu hút).

## Ranh giới công khai hiện tại
- Chưa mở `api/rod_api.gd`; các module khác không truy cập trực tiếp `data/` nội bộ của ROD.
- Mỗi file GDScript tối đa 149 dòng vật lý, dùng 4 spaces indentation.
- Không tuyên bố kiểm tra runtime trước khi chủ dự án xác nhận trên Android.
