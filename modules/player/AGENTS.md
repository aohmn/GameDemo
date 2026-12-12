# PLAYER — HỒ SƠ VÀ TIẾN TRÌNH NGƯỜI CHƠI

## Trách nhiệm
- Sở hữu hồ sơ hiển thị của người chơi.
- Sở hữu ví và các đơn vị tiền tệ.
- Sở hữu thiết kế hình ảnh nhân vật chính: lưới thân, trang phục, phân cấp node hiển thị và public visual scene.
- Các giai đoạn sau mở rộng XP, cấp độ, phần thưởng, giao dịch và cửa hàng.
- Cung cấp snapshot dữ liệu qua PlayerAPI để SaveService điều phối lưu/tải.

## Không phụ trách
- `CharacterBody3D`, `CollisionShape3D`, vị trí thế giới, transform, di chuyển, camera bám theo và spawn nhân vật trên đảo: BASE sở hữu.
- Điều khiển nhân vật: CONTROL / BASE sở hữu.
- Trang bị câu cá: ROD sở hữu.
- Bộ sưu tập cá: COLLECTION sở hữu.
- Ghi file save trực tiếp: SaveService sở hữu IO.

## Public API
File: `api/player_api.gd`
- `initialize(config: PlayerConfig) -> bool`
- `get_display_name() -> String`
- `set_display_name(value: String) -> bool`
- `get_balance(currency_id: StringName) -> int`
- `add_currency(currency_id: StringName, amount: int) -> bool`
- `spend_currency(currency_id: StringName, amount: int) -> bool`
- `get_profile_snapshot() -> Dictionary`
- `get_wallet_snapshot() -> Dictionary`
- Signals: `profile_changed(display_name)`, `wallet_changed(currency_id, new_balance)`

## Public Visual Scene & Hợp đồng tích hợp (BASE <-> PLAYER)
File: `res://modules/player/api/player_visual.tscn`
- Root node: `Node3D` (`PlayerVisual`, script `api/player_visual.gd`) ổn định; cung cấp API animation thủ tục công khai:
  - `set_locomotion(speed_ratio: float)` (`0` đứng yên, `~0.5` đi bộ, `1.0` chạy)
  - `set_pose(pose: StringName)` (`&"idle"`, `&"charge"`, `&"wait"`, `&"reel"`)
  - `set_charge(ratio: float)` (`0..1`), `set_tension(value: float)` (`0..100`)
  - `play_once(name: StringName)` (`&"cast"`, `&"bite"`, `&"victory"`, `&"fail"`), signal `one_shot_finished(name: StringName)`
  - `look_at_world(point: Vector3)`, `clear_look()` (giới hạn yaw 50°, pitch 20°)
  - `get_rod_grip_world_position() -> Vector3`: trả vị trí world-space hiện tại của điểm gắn cần câu, có tính transform/pose của tay phải.
- Hướng mặt (forward): `-Z`.
- Gốc tọa độ & căn mặt đất: `(0, 0, 0)` nằm tại tâm mặt đất dưới chân nhân vật (`y = 0.0` là mặt sàn, thân nhân vật hướng lên `+Y`).
- Cách dùng: BASE instance trực tiếp `res://modules/player/api/player_visual.tscn` làm con của `CharacterBody3D` trong `modules/base/scenes/player_character.tscn`; chỉ gọi public methods, không truy cập node con hoặc implementation nội bộ của PLAYER.
- Phân cấp pivot chuẩn bị cho animation (Idle, Walking, Running, Fishing, Victory): `TorsoPivot` (gồm `HeadPivot`, `Torso`, `LeftArmPivot`, `RightArmPivot`, `Equipment`) và `Legs` (`LeftLegPivot`, `RightLegPivot`).
- Điểm gắn cần câu công khai (`Marker3D`): `TorsoPivot/RightArmPivot/RightArm/RodGripMarker` với local transform `(0.37, 0.82, -0.06)` (hướng `-Z` theo tay phải đang đưa nhẹ về trước `+35°` quanh trục X của `RightArmPivot`).

## Cấu trúc
- `api/player_api.gd`: facade công khai.
- `api/player_visual.tscn`: scene hiển thị nhân vật chính công khai.
- `api/player_visual.gd`: root script và public animation/rod-grip API cho `PlayerVisual`.
- `presentation/player_locomotion.gd`: animation đứng yên và di chuyển theo tốc độ.
- `presentation/player_fishing_poses.gd`: animation tư thế câu cá (`charge`, `wait`, `reel`).
- `presentation/player_one_shots.gd`: animation một lần (`cast`, `bite`, `victory`, `fail`).
- `core/player_profile.gd`: dữ liệu hồ sơ.
- `core/wallet.gd`: số dư và giao dịch cộng/trừ cơ bản.
- `data/player_config.gd`, `data/player_config.tres`: cấu hình mặc định.

## Quy tắc
- Module khác chỉ gọi PlayerAPI; với visual scene được tích hợp trực tiếp, chỉ gọi các public methods đã liệt kê, không truy cập node tree nội bộ.
- Currency ID là StringName ổn định; amount phải dương.
- Không cho phép chi tiêu vượt số dư.
- Snapshot là bản sao, consumer không được sửa ngược trạng thái.
- Mỗi file GDScript tối đa 149 dòng.
- Chưa triển khai save/load trong lát cắt này; không đánh dấu roadmap hoàn tất trước khi kiểm tra Android.
