# AGENTS — ROD

## Vai trò
ROD sở hữu dữ liệu cấu hình và trạng thái trang bị câu cá (cần câu, máy câu, dây câu, mồi). Godot 4.8, GDScript, Android landscape.

## Phạm vi hiện tại (ROD-01..ROD-07B)
- Chuẩn hóa lớp dữ liệu Resource và giới hạn chỉ số hợp lệ cho 4 nhóm trang bị: `RodData`, `ReelData`, `LineData`, `BaitData`.
- Mở facade công khai `RodAPI` cung cấp thông số (`control_power`, `drag_force`, `retrieve_speed`, `effective_break_threshold`, `target_fish_groups`, `attraction_bonus`), chọn/tháo/truy vấn trang bị (`ROD-07A`) và lưu/tải trang bị (`ROD-07B`).
- Chưa triển khai cửa hàng hoặc UI.

## Danh sách file
- `api/rod_api.gd`: facade công khai `RodAPI` (`initialize()`, `is_initialized()`, `equip_*`, `unequip_*`, `get_equipped_*_id()`, `save_equipment()`, `load_equipment()`, `get_control_power()`, `get_drag_force()`, `get_retrieve_speed()`, `get_effective_break_threshold()`, `get_target_fish_groups()`, `get_attraction_bonus()`).
- `api/rod_visual.tscn`, `api/rod_visual.gd`: scene hiển thị cần câu công khai (`RodVisual`, gốc tay cầm tại `(0, 0, 0)`, thân hướng `-Z`, `setup(rod_id: StringName)`, phân biệt `bamboo_rod`, `carbon_rod`, `reef_rod`).
- `core/rod_equipment_store.gd`: helper nội bộ lưu/tải loadout bằng `ConfigFile` (`user://rod_equipment.cfg`, `version = 1`).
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

## Bảng cân bằng trang bị (ROD-08)
| Bộ trang bị | Nhóm cá mục tiêu | Cần (`control_power` / `max_cast_distance`) | Máy (`drag_force` / `retrieve_speed`) | Dây (`max_tension` × `break_tolerance` -> ngưỡng) | Mồi (`target_fish_groups` / `attraction_bonus`) | Điểm mạnh / Điểm yếu |
|---|---|---|---|---|---|---|
| Coastal Starter | `coastal` (Cá cơm: HP 20, pull 12) | `bamboo_rod` (1.0 / 12.0 m) | `starter_reel` (1.0 / 1.0) | `nylon_line` (100.0 × 1.0 -> 100.0) | `shrimp_bait` (`coastal`, `reef` / 1.15) | Cân bằng cơ bản, dễ dùng; thiếu lực kéo/kiểm soát khi gặp cá nặng. |
| Open-Water Specialist | `open_water` (Cá thu: HP 60, pull 25) | `carbon_rod` (1.15 / 17.5 m) | `swift_reel` (1.1 / 1.65) | `braid_line` (75.0 × 1.2 -> 90.0) | `minnow_bait` (`open_water` / 1.6) | Quăng xa, thu dây rất nhanh bắt kịp cá lao; ngưỡng đứt dây thấp hơn và kéo cá nặng kém hơn bộ Reef. |
| Reef Specialist | `reef` (Cá mú: HP 120, pull 32) | `reef_rod` (1.65 / 10.0 m) | `heavy_reel` (1.65 / 0.85) | `fluoro_line` (90.0 × 1.1 -> 99.0) | `crab_bait` (`reef` / 1.7) | Kiểm soát và kéo cá nặng vượt trội; tầm quăng ngắn và thu dây chậm. |

## Ranh giới công khai hiện tại
- `api/rod_api.gd` (`RodAPI`):
  - `initialize() -> bool`: nạp và kiểm tra `res://modules/rod/data/rods/bamboo_rod.tres` (`RodData.is_valid()`), `res://modules/rod/data/reels/starter_reel.tres` (`ReelData.is_valid()`), `res://modules/rod/data/lines/nylon_line.tres` (`LineData.is_valid()`) và `res://modules/rod/data/baits/shrimp_bait.tres` (`BaitData.is_valid()`). Chỉ đánh dấu đã khởi tạo khi cả bốn hợp lệ; trả `false` nếu nạp/ép kiểu/kiểm tra thất bại; gọi lặp lại khi đã khởi tạo không tạo trạng thái trùng.
  - `is_initialized() -> bool`: kiểm tra trạng thái đã khởi tạo hợp lệ.
  - `get_control_power() -> float`: trả về `control_power` của cần đang hoạt động (không trả về Resource `RodData`). Caller phải kiểm tra `is_initialized()` trước khi gọi.
  - `get_drag_force() -> float`: trả về `drag_force` của máy câu đang hoạt động (không trả về Resource `ReelData`). Caller phải kiểm tra `is_initialized()` trước khi gọi.
  - `get_retrieve_speed() -> float`: trả về `retrieve_speed` của máy câu đang hoạt động (không trả về Resource `ReelData`). Caller phải kiểm tra `is_initialized()` trước khi gọi.
  - `get_effective_break_threshold() -> float`: trả về `LineData.get_effective_break_threshold()` của dây câu đang hoạt động (trả `0.0` nếu chưa khởi tạo). Caller phải kiểm tra `is_initialized()` trước khi gọi.
  - `get_target_fish_groups() -> Array[StringName]`: trả về bản sao độc lập danh sách nhóm cá thu hút của mồi đang hoạt động (trả `[]` nếu chưa khởi tạo hoặc đã tháo mồi).
  - `get_attraction_bonus() -> float`: trả về `attraction_bonus` của mồi đang hoạt động (trả `0.0` nếu chưa khởi tạo, `1.0` nếu đã tháo mồi).
  - Chọn/tháo trang bị trong bộ nhớ (ROD-07A): `equip_rod(id)`, `equip_reel(id)`, `equip_line(id)`, `equip_bait(id)` trả `bool` (từ chối ID rỗng/không hợp lệ và giữ nguyên loadout hiện tại); `unequip_rod()`, `unequip_reel()`, `unequip_line()`, `unequip_bait()`; `get_equipped_rod_id()`, `get_equipped_reel_id()`, `get_equipped_line_id()`, `get_equipped_bait_id()`. Khi đã khởi tạo nhưng tháo slot: cần/máy trả `1.0`, dây trả fallback an toàn `100.0`, mồi trả `[]` và `1.0`.
- Lưu/tải trang bị (ROD-07B): `save_equipment() -> bool`, `load_equipment() -> bool` qua `user://rod_equipment.cfg` (section `equipment`, `version = 1`, các khóa `rod`, `reel`, `line`, `bait`). Khi tải, toàn bộ phiên bản, ID, đường dẫn, kiểu Resource và `is_valid()` được kiểm tra trước khi cập nhật loadout; nếu thiếu file hoặc lỗi dữ liệu thì trả `false` và giữ nguyên loadout hiện tại.
- Các module khác chỉ gọi `RodAPI`, không truy cập trực tiếp `data/` nội bộ của ROD.
- Mỗi file GDScript tối đa 149 dòng vật lý, dùng 4 spaces indentation.
- Không tuyên bố kiểm tra runtime trước khi chủ dự án xác nhận trên Android.
