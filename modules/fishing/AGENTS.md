# FISHING — Module Guide

## Trách nhiệm
Sở hữu trạng thái lượt câu, thả phao, thời gian cá cắn, thao tác giật câu, minigame lực kéo cho mọi loài cá và kết quả.

## API và signals
- api/fishing_api.gd là facade công khai: initialize(fish_api, visual_root), cast_at(position), action_tap(), set_reeling(active), continue_after_result().
- Public session scene: api/fishing_session.tscn; script api/fishing_session.gd, class FishingSession.
- FishingSession.setup(boat: ShipVessel) khởi tạo phiên câu trên thuyền; không phát signal lúc setup.
- session_started phát khi phao thực sự bắt đầu cast; session_ended phát khi lượt câu trở về READY (0), hoặc khi phiên đang chạy được kết thúc qua end_session().
- end_session() kết thúc phiên công khai; không thay đổi camera.
- Signals FishingAPI: phase_changed, cast_started(position), bite_signaled, fish_selected(fish_id), fight_values_changed(progress, force), warning_changed, result_ready, cast_reset.
- cast_at(position): nhận tọa độ world của điểm thả; dùng khi READY.
- action_tap(): chỉ giật cá trong BITE; không tự thả câu.
- set_reeling(active): giữ/thả nút để điều chỉnh lực trong FIGHT.

## Luật gameplay
- Camera câu cá luôn giữ nguyên góc nhìn mặt biển; FIGHT không chuyển camera và không tạo camera/môi trường dưới nước.
- Trong FIGHT hiển thị bóng cá voxel tối trên mặt nước, bám theo vị trí phao; kích thước phân biệt theo loài qua signal fish_selected.
- Phiên câu lấy điểm gốc dây trực tiếp từ public API ShipVessel.get_rod_tip_position(); không tự tính offset từ origin thuyền.
- Phao nhắm y = -0.85, cách thuyền 8 m theo hướng local +Z đã chuyển sang world.
- HUD phiên thuyền chỉ dùng nút hành động; không hiển thị gợi ý chạm mặt nước.
- Người chơi chạm vùng nước để chọn điểm thả trong gameplay câu cá thường; phao bay đến tọa độ được chọn.
- Phao rung/chìm; người chơi chạm nút trong cửa sổ BITE để đóng cá.
- Mọi cá (calm, runner, heavy) đều vào minigame lực kéo sau khi đóng cá; giữ/thả để giữ lực trong vùng PERFECT (42–58).
- Cá calm: không có burst, biên độ lực kéo 8 và tiến độ bắt 30 điểm/giây.
- Cá runner và heavy giữ nguyên thông số/nhịp đấu hiện tại.
- Lực chạm 0 hoặc 100 làm đứt dây; tiến độ PERFECT đạt 100% thì bắt được cá.
- Dây câu trắng bán kính 0.03; phao đỏ bán kính 0.3 để đọc rõ từ camera cao.
- Fish data/model chỉ được lấy qua FishAPI.

## File
- api/fishing_api.gd
- api/fishing_session.gd — bỏ camera riêng; dây trắng bán kính 0.03, phao đỏ bán kính 0.3; shadow mặt biển theo phao.
- api/fishing_session.tscn
- config/fishing_config.gd
- core/fishing_controller.gd
- presentation/fishing_surface_shadow.gd — bóng cá voxel theo loài, bám vị trí phao trong FIGHT.
- presentation/fishing_world_builder.gd — camera mặt biển cố định; không còn tia sáng dưới nước.
- presentation/fishing_world.gd
- presentation/fishing_hud_factory.gd
- presentation/fishing_hud.gd
- presentation/fishing_game.gd
- scenes/fishing_game.tscn

Builder chỉ static-review; chủ dự án xác nhận gameplay trên Android trước khi đánh dấu roadmap.
