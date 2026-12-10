# FISHING — Module Guide

## Trách nhiệm
Sở hữu trạng thái lượt câu, thả phao, thời gian cá cắn, đóng cá, luật đấu, căng dây và kết quả.

## API và signals
- `api/fishing_api.gd` là facade công khai: `initialize(fish_api, visual_root)`, `action_tap()`, `set_reeling(active)`, `continue_after_result()`.
- Signals: `phase_changed`, `cast_started`, `bite_signaled`, `fish_hp_changed`, `warning_changed`, `underwater_requested`, `result_ready`, `cast_reset`.

## File
- `api/fishing_api.gd`
- `config/fishing_config.gd`
- `core/fishing_controller.gd`
- `presentation/fishing_world_builder.gd`
- `presentation/fishing_world.gd`
- `presentation/fishing_hud_factory.gd`
- `presentation/fishing_hud.gd`
- `presentation/fishing_game.gd`
- `scenes/fishing_game.tscn`

Fish data/model chỉ được lấy qua FishAPI. FishingWorld phải duy trì hướng nhìn camera vào fish_anchor trong toàn bộ chuyển cảnh dưới nước. Builder chỉ static-review; chủ dự án xác nhận gameplay trên Android trước khi đánh dấu roadmap.
