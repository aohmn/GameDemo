# FISHING — Module Guide

## Trách nhiệm
Sở hữu lượt câu, ném phao, dây Verlet, vật lý cá, lực căng và kết quả.

## API và signals
- api/fishing_api.gd là facade: initialize(fish_api: FishAPI, rod_api: RodAPI, visual_root: Node3D) -> bool, cast_at(position), action_tap(), set_reeling(active), set_boat_position(position), continue_after_result().
- Public scene: api/fishing_session.tscn; FishingSession.setup(boat: ShipVessel), end_session().
- `FishingSession.setup_with_source(source: FishingAnglerSource)` nhận mọi nguồn người câu; `setup(boat: ShipVessel)` giữ tương thích và tạo ShipFishingAnglerSource.
- `FishingAnglerSource` là hợp đồng public của FISHING; nguồn khác kế thừa và triển khai API, không cần FISHING truy cập node tree.
- `FishingSession` public signals: `session_started`, `session_ended`, `phase_changed(phase: int, action_label: String)`, `cast_started(position: Vector3)`, `bite_signaled`, `fish_selected(fish_id: String)`, `fish_position_changed(position: Vector3)`, `fight_values_changed(progress: float, force: float)`, `warning_changed(active: bool)`, `result_ready(caught: bool, title: String, size_cm: float)`, `cast_reset`, `cast_charge_changed(ratio: float)` (chuẩn hóa 0.0–1.0 khi đang tích lực và phát giá trị cuối khi thả), `bobber_landed(position: Vector3)` (phát một lần khi phao chuyển từ bay sang chạm mặt nước).
- Signals: phase_changed, cast_started(position), bite_signaled, fish_selected(fish_id), fish_position_changed(position), fight_values_changed(progress, force), warning_changed, result_ready, cast_reset.
- fight_values_changed giữ hợp đồng: progress là % khoảng cách cá đã thu về; force là tension 0–100.
- FishingSession kiểm tra `ShipVessel.has_rod_tip()` trước khi lấy gốc dây qua `ShipVessel.get_rod_tip_position()`, lấy hướng ném từ `ShipVessel.get_player_facing_direction()` (chiếu phẳng ngang và chuẩn hóa), và gửi tension qua `ShipVessel.set_rod_tension()`; chỉ gọi public API SHIP.

## Luật gameplay
- Camera luôn giữ góc mặt biển; không tạo camera/môi trường dưới nước.
- Giữ nút ở READY để tích lực ném; thả nút mới cast. Khoảng ném 6–18 m theo hướng mặt world-space của nhân vật (`ShipVessel.get_player_facing_direction()`, không dùng hướng mũi thuyền local +Z); quỹ đạo chịu trọng lực.
- Phao nổi bằng spring-damper; tín hiệu rung/chìm khi cá cắn.
- Dây dùng Verlet 24 segments, có độ võng khi chùng và thẳng khi chịu lực.
- Giữ nút FIGHT thu dây; thả nút cho drag nhả dây.
- Tension lấy từ độ giãn dây và lực cá; vùng lý tưởng 40–75. Đứt khi tension 100 liên tục 0.6 s; tuột lưỡi khi dưới 10 liên tục 2 s.
- Cá có mass theo loài và kích thước, thrust, drag nước và đổi hướng. Cá thu burst; cá mú dive và kéo nặng.
- Bắt khi cá cách thuyền dưới 2 m; không dùng progress tích lũy theo vùng PERFECT cũ.
- Fish profile/model chỉ lấy qua FishAPI.
- Thông số trang bị (`control_power`, `drag_force`, `retrieve_speed`, `effective_break_threshold`, `target_fish_groups`, `attraction_bonus`) chỉ lấy qua public `RodAPI` sau khi kiểm tra `RodAPI.is_initialized()`; `FishingFightPhysics` nhân `control_power * drag_force` vào lực kéo cá về thuyền và nhân `retrieve_speed` vào tốc độ thu dây khi đang giữ nút; `FishingController` dùng ngưỡng đứt dây hiệu dụng (fallback `Config.SNAP_TENSION` nếu giá trị không hợp lệ) với bộ đếm quá tải 0.6 s, và truyền dữ liệu mồi câu sang `FishAPI.roll_fish()` khi chọn cá.

## File
- api/fishing_api.gd — facade gameplay.
- api/fishing_session.gd — tích lực cast, quỹ đạo phao, nổi phao và kết nối gameplay qua FishingAnglerSource.
- api/fishing_angler_source.gd — hợp đồng nguồn người câu: trạng thái sẵn sàng, đầu cần, hướng mặt, tension và hook pose/animation.
- api/ship_fishing_angler_source.gd — adapter tương thích SHIP, chỉ gọi public ShipVessel API.
- api/fishing_session.tscn
- config/fishing_config.gd — thông số cast, rope, bobber, fish physics, tension và fight duration.
- core/fishing_controller.gd — trạng thái và điều phối vật lý cá.
- core/fishing_fight_physics.gd — khối lượng, lực đẩy, drag, hướng bơi và lực căng.
- presentation/fishing_verlet_rope.gd — dây Verlet 24 đoạn.
- presentation/fishing_surface_shadow.gd
- presentation/fishing_world_builder.gd
- presentation/fishing_world.gd
- presentation/fishing_hud_factory.gd — HUD ngang, nút giữ, chỉ báo bite và popup bắt cá.
- presentation/fishing_catch_card_factory.gd — card bắt cá và SubViewport cá voxel.
- presentation/fishing_hud.gd — điều phối HUD, safe area, hiển thị card qua FishAPI.
- presentation/fishing_hud_bar.gd — thanh lực, vùng 40–75, tiến độ khoảng cách và icon reel/fish.
- presentation/fishing_game.gd

Static review only; không chạy Godot/editor. Checklist chờ chủ dự án kiểm tra Android.
