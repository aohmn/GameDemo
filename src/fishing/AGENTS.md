# src/fishing/ — AGENTS.md

Quản lý toàn bộ **vòng lặp câu cá cốt lõi**: quăng phao → chờ cá → cá cắn (telegraph) → giật/kéo cá (cân bằng lực kéo & độ căng dây) → bắt được hoặc sổng cá.

## File trong module
- *(Chưa tạo)* `fishing_api.gd` — Entry `FishingAPI` (state machine câu cá)
- *(Chưa tạo)* `rod_data.gd` — `Resource` thông số cần câu (`max_tension`, `reel_power`, `cast_range_m`)
- *(Chưa tạo)* `bait_data.gd` — `Resource` thông số mồi (hệ số cắn, nhóm cá ưu tiên)
- *(Chưa tạo)* `bobber_visual.gd` — Phao nổi 2.5D + dây câu nối từ `rod_tip` tới phao
- *(Chưa tạo)* `fish_bite_resolver.gd` — Chọn cá ngẫu nhiên theo `spot_id`, `bait_id`, `time`

## Public API
- **`FishingAPI`**:
  - `enum Phase { IDLE, CHARGING, CASTING, WAITING, BITE, REELING, CAUGHT, ESCAPED }`
  - `func start_charge() -> bool` *(bắt đầu giữ lực quăng)*
  - `func release_cast() -> bool` *(thả tay quăng phao)*
  - `func set_reeling(active: bool) -> void` *(giữ/nhả nút kéo cá)*
  - `func cancel_cast() -> void`
  - `func get_phase() -> Phase`
  - `func get_tension_ratio() -> float` *(`0.0–1.0`, authoritative — không smooth)*
  - `func get_fish_progress() -> float` *(`0.0–1.0` tiến độ kéo cá vào bờ)*
  - Signal: `phase_changed(new_phase: int)`, `charge_changed(ratio: float)`, `tension_changed(ratio: float, warning: bool)`, `progress_changed(ratio: float)`, `fish_caught(fish_id: StringName, weight_g: int)`, `fish_escaped(reason: StringName)`

## Quy tắc riêng (QUAN TRỌNG)
- **Simulation chuẩn xác**: Lực kéo, độ căng dây (`tension`), đồng hồ quá tải (`overload_timer`) và thời gian cắn câu chạy trong **`_physics_process()`** (fixed step). Nếu cap `delta` để bảo vệ mobile, ghi rõ thời gian dư bị bỏ qua.
- **Không giấu ngưỡng nguy hiểm**: `tension_changed(ratio, warning)` luôn phát **giá trị thật (authoritative)**; không gửi giá trị đã lerp khiến thanh căng còn màu xanh trong khi dây đã quá tải.
- **Lấy dữ liệu qua API**: hỏi điểm câu qua `WorldAPI.query_fishing_spot_at()`, lấy cần/mồi đang trang bị qua `InventoryAPI`, lấy đầu cần qua `PlayerAPI.get_rod_tip_world_pos()`, kích hoạt anim/khóa di chuyển qua `PlayerAPI`.
- **Dây câu & phao**: vẽ bằng `ImmediateMesh` / ribbon đơn giản tối thiểu đỉnh, không shader nặng trên `GL Compatibility`. Phao/cá cắn luôn có telegraph rõ (gợn sóng + giật phao + rung haptic nhẹ).

## Roadmap
- [ ] `rod_data.gd` + `bait_data.gd` (`.tres` mẫu)
- [ ] State machine `FishingAPI` (`IDLE → CHARGING → CASTING → WAITING → BITE → REELING → CAUGHT/ESCAPED`)
- [ ] `bobber_visual.gd` + dây câu bám `@tip`
- [ ] `fish_bite_resolver.gd` (lấy pool cá theo `spot_id` qua `InventoryAPI`)
