# FISHING — Module Guide

## Trách nhiệm
Sở hữu trạng thái lượt câu, thả phao, thời gian cá cắn, thao tác giật câu, minigame lực kéo cho cá lớn/hiếm và kết quả.

## API và signals
- `api/fishing_api.gd` là facade công khai: `initialize(fish_api, visual_root)`, `cast_at(position)`, `action_tap()`, `set_reeling(active)`, `continue_after_result()`.
- Public session scene: `api/fishing_session.tscn`; script `api/fishing_session.gd`, class `FishingSession`.
- `FishingSession.setup(boat: Node3D)` khởi tạo phiên câu trên thuyền; không phát signal lúc setup.
- `session_started` phát khi phao thực sự bắt đầu cast; `session_ended` phát khi lượt câu trở về READY (0), hoặc khi phiên đang chạy được kết thúc qua `end_session()`.
- `end_session()` kết thúc phiên công khai và khôi phục camera trước đó.
- Signals FishingAPI: `phase_changed`, `cast_started(position)`, `bite_signaled`, `fight_values_changed(progress, force)`, `warning_changed`, `underwater_requested`, `result_ready`, `cast_reset`.
- `cast_at(position)`: nhận tọa độ world của điểm thả; dùng khi READY.
- `action_tap()`: chỉ giật cá trong BITE; không tự thả câu.
- `set_reeling(active)`: giữ/thả nút để điều chỉnh lực trong FIGHT.

## Luật gameplay
- Phiên câu từ thuyền đặt mặt nước ở world y = -1; phao nhắm y = -0.85, cách thuyền 8 m theo hướng local +Z đã chuyển sang world.
- Điểm gốc dây nằm cao hơn world origin của thuyền 2.2 m.
- HUD phiên thuyền chỉ dùng nút hành động; không hiển thị gợi ý chạm mặt nước.
- Môi trường camera dưới nước dùng ambient màu xanh nhạt để giữ chi tiết cá.
- Người chơi chạm vùng nước để chọn điểm thả trong gameplay câu cá thường; phao bay đến tọa độ được chọn.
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
