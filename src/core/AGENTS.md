# src/core/ — AGENTS.md

Quản lý trạng thái toàn app, vòng đời mobile, lưu/tải dữ liệu cục bộ, âm thanh và rung haptic. **Không chứa logic gameplay câu cá hay UI.**

## File trong module
- `game_state.gd` — Autoload `GameState` (state app + lifecycle mobile)
- `save_manager.gd` — Autoload `SaveManager` (lưu/tải `user://`)
- `audio_manager.gd` — Autoload `AudioManager` (`.ogg` BGM + pool `.wav` SFX)
- `haptics.gd` — Autoload `Haptics` (bật/tắt rung `vibrate_handheld`)

## Public API
- **`GameState`**:
  - `enum AppState { TITLE, PLAYING, PAUSED }`
  - `func set_state(new_state: AppState) -> void`
  - `func get_state() -> AppState`
  - `func register_save_provider(key: StringName, saver: Callable) -> void`
  - Signal: `state_changed(new_state: int)`, `app_paused()`, `app_resumed()`, `back_requested()`
- **`SaveManager`**:
  - `func save_section(section: StringName, data: Dictionary) -> bool`
  - `func load_section(section: StringName, defaults: Dictionary) -> Dictionary`
  - `func flush_now() -> bool`
  - Signal: `save_completed(ok: bool)`
- **`AudioManager`**:
  - `func play_bgm(path: String, fade_sec: float = 0.4) -> void`
  - `func play_sfx(path: String, volume_db: float = 0.0, pitch_jitter: float = 0.0) -> void`
  - `func set_muted(channel: StringName, muted: bool) -> void`
  - Signal: `mute_changed(channel: StringName, muted: bool)`
- **`Haptics`**:
  - `func pulse(duration_ms: int = 20) -> void` *(tự chặn ngoài `10–60ms`)*
  - `func set_enabled(enabled: bool) -> void`
  - `func is_enabled() -> bool`

## Quy tắc riêng
- Bắt buộc xử lý `NOTIFICATION_APPLICATION_PAUSED` → emit `app_paused()` và gọi `SaveManager.flush_now()`.
- `NOTIFICATION_WM_GO_BACK_REQUEST` → chỉ emit `back_requested()`, không tự gọi `get_tree().quit()`.
- Mọi key load từ `user://` phải merge với `defaults` để không lỗi khi thêm dữ liệu mới.
- Không `preload()` trực tiếp scene/asset của module khác; nhận đường dẫn hoặc `StringName`.

## Roadmap
- [x] `Haptics` + `AudioManager`
- [x] `SaveManager` (versioned `ConfigFile` trong `user://`)
- [x] `GameState` + xử lý pause/resume/back trên Android
