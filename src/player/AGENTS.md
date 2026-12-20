# src/player/ — AGENTS.md

Quản lý nhân vật chính trên map 3D: di chuyển theo hướng cảm ứng, khóa trạng thái khi đang câu, camera 2.5D bám nhân vật và điều khiển rig 2.5D (`humanoid_15bone` từ `SpriteStudio/`).

## File trong module
- *(Chưa tạo)* `player_api.gd` — Entry/controller `PlayerAPI`
- *(Chưa tạo)* `player_controller.gd` — `CharacterBody3D` di chuyển, xoay hướng, vị trí cầm cần
- *(Chưa tạo)* `player_rig_adapter.gd` — Kết nối animation `idle/walk/fishing_*` với `RigAssembly.tscn`
- *(Chưa tạo)* `camera_rig.gd` — Camera `Perspective` FOV `32°–38°`, pitch `42°–48°`

## Public API
- **`PlayerAPI`**:
  - `func set_move_input(dir: Vector2) -> void` *(chuẩn hóa theo hướng camera XZ)*
  - `func set_locked(locked: bool) -> void` *(khóa đi lại khi đang quăng/kéo câu)*
  - `func play_action_anim(anim_name: StringName) -> void` *(`idle`, `walk`, `fishing_cast`, `fishing_idle`, `fishing_bite`, `fishing_reel`)*
  - `func get_world_position() -> Vector3`
  - `func get_facing_dir() -> Vector3`
  - `func get_rod_tip_world_pos() -> Vector3` *(để module `fishing` vẽ dây câu bám chặt đầu cần)*
  - `func teleport_to(pos: Vector3) -> void`
  - Signal: `moved(world_pos: Vector3)`, `facing_changed(dir: Vector3)`, `action_anim_finished(anim_name: StringName)`

## Quy tắc riêng
- Không đọc thẳng UI/joystick; nhận vector qua `set_move_input()` (do `ui` hoặc bridge gọi).
- Không chứa logic cắn câu, độ căng dây hay túi cá; chỉ cung cấp `get_rod_tip_world_pos()` và phát anim theo lệnh từ `fishing`.
- Di chuyển và va chạm đặt trong `_physics_process(delta)`.
- Rig `Sprite3D`: giữ `BILLBOARD_FIXED_Y`, `TEXTURE_FILTER_NEAREST`, **có bóng tròn tiếp đất** dưới chân.
- Camera không giật sub-pixel; dùng smooth nhẹ ở vị trí nhưng không che lệch độ cao.

## Roadmap
- [ ] `camera_rig.gd` (FOV hẹp `35°`, pitch `45°`)
- [ ] `player_controller.gd` + `PlayerAPI`
- [ ] Gắn rig `humanoid_15bone` + socket đầu cần (`@tip`)
