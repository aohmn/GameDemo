# FISHING — Module Guide

## Trách nhiệm
Sở hữu lượt câu, ném phao, dây Verlet, vật lý cá, lực căng và kết quả.

## API và signals
- api/fishing_api.gd là facade: initialize(fish_api, visual_root), cast_at(position), action_tap(), set_reeling(active), set_boat_position(position), continue_after_result().
- Public scene: api/fishing_session.tscn; FishingSession.setup(boat: ShipVessel), end_session().
- Signals: phase_changed, cast_started(position), bite_signaled, fish_selected(fish_id), fish_position_changed(position), fight_values_changed(progress, force), warning_changed, result_ready, cast_reset.
- fight_values_changed giữ hợp đồng: progress là % khoảng cách cá đã thu về; force là tension 0–100.
- FishingSession lấy gốc dây qua ShipVessel.get_rod_tip_position() và gửi tension qua ShipVessel.set_rod_tension(); chỉ gọi public API SHIP.

## Luật gameplay
- Camera luôn giữ góc mặt biển; không tạo camera/môi trường dưới nước.
- Giữ nút ở READY để tích lực ném; thả nút mới cast. Khoảng ném 6–18 m theo hướng mũi thuyền local +Z; quỹ đạo chịu trọng lực.
- Phao nổi bằng spring-damper; các tham số gameplay/physics nằm trong config/fishing_config.gd.
- Dây dùng Verlet 24 segments, có độ võng khi chùng và thẳng khi chịu lực.
- Giữ nút FIGHT thu dây; thả nút cho drag nhả dây.
- Tension lấy từ độ giãn dây và lực cá; vùng lý tưởng 40–75. Đứt khi tension 100 liên tục 0.6 s; tuột lưỡi khi dưới 10 liên tục 2 s.
- Cá có mass theo loài và kích thước, thrust, drag nước và đổi hướng. Cá thu burst; cá mú dive theo nhịp và kéo nặng.
- Bắt khi cá cách thuyền dưới 2 m; không dùng progress tích lũy theo vùng PERFECT cũ.
- Thời gian mục tiêu: cá cơm 8 s, cá thu 15 s, cá mú 25 s.
- Trong FIGHT, bóng cá voxel tối trên mặt biển bám phao và phân biệt kích thước theo loài.
- Dây trắng bán kính 0.03; phao đỏ bán kính 0.3.
- Fish profile/model chỉ lấy qua FishAPI.

## File
- api/fishing_api.gd — facade gameplay, gồm signal fish_position_changed và set_boat_position().
- api/fishing_session.gd — tích lực cast, quỹ đạo phao, nổi phao và kết nối gameplay.
- api/fishing_session.tscn
- config/fishing_config.gd — toàn bộ thông số cast, rope, bobber, fish mass/thrust/drag, tension và fight duration.
- core/fishing_controller.gd — trạng thái và điều phối vật lý cá.\n- core/fishing_fight_physics.gd — khối lượng, lực đẩy, drag, hướng bơi, burst/dive và lực căng.
- presentation/fishing_verlet_rope.gd — dây Verlet 24 đoạn.\n- presentation/fishing_session_builder.gd — dựng HUD và visuals phiên câu.
- presentation/fishing_surface_shadow.gd
- presentation/fishing_world_builder.gd
- presentation/fishing_world.gd
- presentation/fishing_hud_factory.gd
- presentation/fishing_hud.gd — hiển thị tension 0–100 và vùng lý tưởng 40–75.
- presentation/fishing_game.gd
- scenes/fishing_game.tscn

Static review only; không chạy Godot/editor. Checklist chờ chủ dự án kiểm tra Android.
