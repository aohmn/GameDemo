# FISHING — Module Guide

## Trách nhiệm
Sở hữu trạng thái lượt câu, thả phao, thời gian cá cắn, thao tác giật câu, minigame lực kéo cho cá lớn/hiếm và kết quả.

## API và signals
- `api/fishing_api.gd` là facade công khai: `initialize(fish_api, visual_root)`, `cast_at(position)`, `action_tap()`, `set_reeling(active)`, `continue_after_result()`.
- Public session scene: `api/fishing_session.tscn`; script `api/fishing_session.gd`, class `FishingSession`.
- `FishingSession.setup(boat: Node3D)` khởi tạo phiên câu trên thuyền; signals `session_started`, `session_ended`; `end_session()` kết thúc phiên.
- Signals FishingAPI: `phase_changed`, `cast_started(position)`, `bite_signaled`, `fight_values_changed(progress, force)`, `warning_changed`, `underwater_requested`, `result_ready`, `cast_reset`.
- `cast_at(position)`: nhận điểm chạm trên mặt nước và bắt đầu thả phao tại tọa độ đó khi READY.
- `action_tap()`: chỉ giật cá trong BITE; không tự thả câu.
- `set_reeling(active)`: giữ/thả nút để điều chỉnh lực trong FIGHT.

## Luật gameplay
- Người chơi chạm vùng nước để chọn điểm thả; phao bay từ rod tip.
- Phao rung/chìm; người chơi chạm nút trong cửa sổ BITE để đóng cá.
- Cá behavior `calm` được bắt ngay sau khi đóng cá.
- Cá `runner` và `heavy` vào minigame lực kéo; giữ/thả để giữ lực trong vùng PERFECT (42–58).
- Lực chạm 0 hoặc 100 làm đứt dây; tiến độ PERFECT đạt 100% thì bắt được cá.
- Chỉ minigame cá lớn/hiếm mới chuyển camera xuống dưới nước.
- Fish data/model chỉ được lấy qua FishAPI.

## File
- `api/fishing_api.gd`
- `api/fishing_session.gd`
- `api/fishing_session.tscn`
- `config/fishing_config.gd`
- `core/fishing_controller.gd`
- `presentation/fishing_world_builder.gd`
- `presentation/fishing_world.gd`
- `presentation/fishing_hud_factory.gd`
- `presentation/fishing_hud.gd`
- `presentation/fishing_game.gd`
- `scenes/fishing_game.tscn`

Builder chỉ static-review; chủ dự án xác nhận gameplay trên Android trước khi đánh dấu roadmap.
