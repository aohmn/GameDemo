# Player Module

Nhân vật runtime là một farmer pixel-art 2D được billboard trong world 3D. Module tự quản lý di chuyển, hướng nhìn, animation và ngoại hình đang chọn; `GameRoot` chuyển trạng thái câu cá qua API `set_fishing_state(state)`.

## Điều khiển và animation

Hướng được lấy từ trục world: `south` là `+Z`, `north` là `-Z`, `east` là `+X`, `west` là `-X`. Joystick hoặc chạm đường đi đều đi qua cùng API di chuyển.

Mỗi hướng có ba animation:

| Animation | Frame mỗi hướng | Tốc độ |
|---|---:|---:|
| `idle_*` | 2 | 1.6 FPS |
| `walk_*` | 4 | 8 FPS |
| `fishing_*` | 3 | 3 FPS |

Khi trạng thái fishing là `waiting` hoặc `bite`, player giữ tư thế cầm cần. Di chuyển luôn ưu tiên animation `walk_*`; khi dừng, pose câu cá trở lại nếu state còn hoạt động.

## Sprite Studio

Dùng `Sprite Studio/Sprite-Studio-2_5.html` để mở `assets/player_farmer_sprite_studio.json` và chỉnh source. Xuất toàn bộ frame thành PNG với **Scale 1x, 6 cột**; giữ kích thước mỗi ô `128×160`, alpha trong suốt và điểm neo `(64,158)`. PNG runtime và metadata xuất từ Studio là:

- `assets/player_farmer_spritesheet.png`
- `assets/player_farmer_spritesheet.meta.json`

Thứ tự frame trong sheet: idle `0–7`, walk `8–23`, fishing `24–35`; trong mỗi animation, hướng lần lượt `S, E, N, W`. `player_module.gd` dùng nearest filtering và billboard để giữ cạnh pixel sắc nét.
