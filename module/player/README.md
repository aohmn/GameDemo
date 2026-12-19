# Player Module

Nhân vật runtime là một farmer pixel-art 2D được billboard trong world 3D. Module tự quản lý di chuyển, hướng nhìn, animation và ngoại hình đang chọn; `GameRoot` chuyển trạng thái câu cá qua API `set_fishing_state(state)`.

## Điều khiển và animation

Hướng được lấy từ trục world: `south` là `+Z`, `north` là `-Z`, `east` là `+X`, `west` là `-X`. Joystick hoặc chạm đường đi đều đi qua cùng API di chuyển.

Mỗi hướng có ba animation:

| Animation | Frame mỗi hướng | Tốc độ |
|---|---:|---:|
| `idle_*` | 4 | 1.6 FPS |
| `walk_*` | 6 | 8 FPS |
| `fishing_*` | 6 | 3 FPS |

Khi trạng thái fishing là `waiting` hoặc `bite`, player giữ tư thế cầm cần. Di chuyển luôn ưu tiên animation `walk_*`; khi dừng, pose câu cá trở lại nếu state còn hoạt động.

## Sprite Studio

Mở `Sprite Studio/Sprite-Studio-3_0.html`, nhập `assets/player_farmer.source.json` để xem hoặc chỉnh source pixel art. Source dùng định dạng `sprite-agent`, palette 22 màu, viền ngoài màu mực và bóng đổ mềm trong từng frame.

Kiểm tra và xuất lại asset pack bằng CLI chuẩn của Sprite Studio 3.0:

```bash
node "Sprite Studio/sprite-check.mjs" module/player/assets/player_farmer.source.json --ascii 1 --png
node "Sprite Studio/sprite-check.mjs" module/player/assets/player_farmer.source.json --export-pack module/player/assets --cols 8 --pad 1
```

Các file runtime trong `assets/`:

- `player_farmer_sheet.png` — 64 frame, 8 cột × 8 hàng, mỗi ô `128×160`, đệm 1 px (ô `130×162`), nền trong suốt.
- `player_farmer.asset.json` — metadata `sprite-asset-pack` (anchor, clip, FPS, vùng va chạm, landmark).
- `player_farmer.tres` — `SpriteFrames` Godot 4 sinh kèm.
- `player_farmer.source.json` — JSON nguồn `sprite-agent` để sửa lại.
- `player_farmer_assetpack.zip` — gói chia sẻ gồm 4 file trên.

Thứ tự frame trong sheet: idle `0–15`, walk `16–39`, fishing `40–63`; trong mỗi animation, hướng lần lượt `S, E, N, W`. Điểm neo là `(64,158)`. `player_module.gd` dùng nearest filtering, billboard và `pixel_size = 0.0068`, giữ nguyên vị trí `Visual` hiện có trong `player.tscn`.
