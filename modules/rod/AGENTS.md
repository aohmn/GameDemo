# AGENTS — ROD

## Vai trò
ROD sở hữu dữ liệu cấu hình và trạng thái trang bị câu cá (cần câu, máy câu, dây câu, mồi). Godot 4.8, GDScript, Android landscape.

## Phạm vi hiện tại (ROD-01, ROD-02)
- Chuẩn hóa lớp dữ liệu Resource và giới hạn chỉ số hợp lệ cho 4 nhóm trang bị: `RodData`, `ReelData`, `LineData`, `BaitData`.
- Chưa triển khai gameplay câu cá, vật lý dây/cần, cửa hàng, UI hoặc `RodAPI` (thuộc các task sau).

## Danh sách file
- `data/rod_data.gd`: Resource `RodData` và hàm kiểm tra `is_valid()`.
- `data/reel_data.gd`: Resource `ReelData` và hàm kiểm tra `is_valid()`.
- `data/line_data.gd`: Resource `LineData`, `get_effective_break_threshold()` và `is_valid()`.
- `data/bait_data.gd`: Resource `BaitData` và hàm kiểm tra `is_valid()`.
- `data/rods/bamboo_rod.tres`, `data/reels/starter_reel.tres`, `data/lines/nylon_line.tres`, `data/baits/shrimp_bait.tres`: dữ liệu mẫu `.tres`.

## Ý nghĩa chỉ số và giới hạn hợp lệ
- Chung cho cả 4 Resource: `id: StringName` (khác rỗng), `display_name: String` (khác rỗng sau `strip_edges()`), `description: String`. Mọi giá trị số phải hữu hạn (`is_finite()`), không chấp nhận `NaN` hoặc `INF`.
- `RodData`:
  - `control_power` (`0.5–2.0`, hệ số): khả năng kiểm soát cá; giá trị cao hơn giúp kiểm soát cá tốt hơn.
  - `max_cast_distance` (`6.0–18.0`, mét): tầm quăng phao tối đa, tương thích dải ném 6–18 m của `FISHING`.
- `ReelData`:
  - `drag_force` (`0.5–2.0`, hệ số): lực kéo; giá trị cao hơn cho khả năng kéo mạnh hơn.
  - `retrieve_speed` (`0.5–2.0`, hệ số): tốc độ thu dây; giá trị cao hơn giúp thu dây nhanh hơn.
- `LineData`:
  - `max_tension` (`40.0–100.0`, thang điểm 0–100): tải trọng cơ sở của dây trên thang tension 0–100 của `FISHING`.
  - `break_tolerance` (`1.0–1.5`, hệ số nhân): hệ số nhân áp dụng lên `max_tension` (không phải thời gian chịu quá tải).
  - Ngưỡng đứt dây hiệu dụng: `get_effective_break_threshold() = min(100.0, max_tension * break_tolerance)`.
  - `FISHING` tiếp tục sở hữu bộ đếm thời gian đứt dây và mô phỏng vật lý đứt dây.
- `BaitData`:
  - `target_fish_groups` (`Array[StringName]`): danh sách ID nhóm cá thu hút; mỗi phần tử phải là `StringName` hợp lệ, khác rỗng.
  - `attraction_bonus` (`0.5–2.0`, hệ số): mức độ thu hút đối với các nhóm cá tương thích.

## Ranh giới công khai hiện tại
- Chưa mở `api/rod_api.gd`; các module khác không truy cập trực tiếp `data/` nội bộ của ROD.
- Mỗi file GDScript tối đa 149 dòng vật lý, dùng 4 spaces indentation.
- Không tuyên bố kiểm tra runtime trước khi chủ dự án xác nhận trên Android.
