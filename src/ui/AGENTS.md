# src/ui/ — AGENTS.md

Quản lý toàn bộ giao diện mobile thuần: safe area, floating joystick, nút câu/kéo cảm ứng, thanh lực quăng, thanh độ căng dây, popup kết quả cá bắt được, giỏ cá và menu tạm dừng.

## File trong module
- *(Chưa tạo)* `hud_api.gd` — Entry `HudAPI`
- *(Chưa tạo)* `safe_area_margin.gd` — `MarginContainer` bám `DisplayServer.get_display_safe_area()`
- *(Chưa tạo)* `virtual_joystick.gd` — Joystick nổi bên trái (hỗ trợ multi-touch theo `event.index`)
- *(Chưa tạo)* `fishing_controls.gd` — Cụm nút phải (Quăng/Giật/Kéo, Hủy, Mở giỏ cá)
- *(Chưa tạo)* `tension_gauge.gd` — Thanh độ căng dây & tiến độ kéo cá
- *(Chưa tạo)* `catch_popup.gd` — Popup báo cá bắt được (tên, nặng, kỷ lục mới)

## Public API
- **`HudAPI`**:
  - `func set_fishing_mode(phase: int) -> void` *(chuyển nhãn/trạng thái nút theo `FishingAPI.Phase`)*
  - `func update_charge(ratio: float) -> void`
  - `func update_tension(ratio: float, warning: bool) -> void`
  - `func update_progress(ratio: float) -> void`
  - `func show_catch_popup(fish_name: String, weight_g: int, is_new: bool, is_record: bool) -> void`
  - `func show_toast(message: String) -> void`
  - `func toggle_pause_menu(visible: bool) -> void`
  - Signal: `move_changed(dir: Vector2)`, `cast_hold_started()`, `cast_hold_released()`, `reel_pressed()`, `reel_released()`, `cancel_pressed()`, `bag_requested()`, `pause_requested()`

## Quy tắc riêng (Mobile thuần)
- Toàn bộ UI chỉ **gửi signal intent** và **nhận state hiển thị** qua API; không giữ logic game, không tính damage/tension/drop.
- Dùng `Anchor` chuẩn trên viewport `1280×720` (`canvas_items` + `expand`). Cấm hardcode `position` tuyệt đối.
- Vùng chạm tối thiểu `72×72px` (nút câu/kéo chính `96–112px`), cách nhau `≥ 16px`, `focus_mode = FOCUS_NONE`.
- Theo dõi `event.index` để tay trái giữ joystick không xung đột tay phải giữ nút kéo cá.
- Khi `update_tension(ratio, warning)` báo `warning == true`, đổi màu cảnh báo **ngay lập tức** theo giá trị authoritative (không trễ theo lerp).
- Không dùng hiệu ứng blur nền nặng toàn màn hình trên `GL Compatibility`.

## Roadmap
- [ ] `safe_area_margin.gd` + `virtual_joystick.gd`
- [ ] `fishing_controls.gd` + `tension_gauge.gd`
- [ ] `catch_popup.gd` + menu pause/giỏ cá cơ bản
