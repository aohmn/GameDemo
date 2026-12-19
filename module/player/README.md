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

`assets/player_farmer_assetpack.zip` là gói nguồn đầy đủ: giải nén ra thư mục tạm để mở `player_farmer.source.json` trong `Sprite Studio/Sprite-Studio-3_0.html` (định dạng `sprite-agent`, palette 22 màu, viền ngoài màu mực, bóng đổ mềm trong từng frame), hoặc để kiểm tra bằng CLI chuẩn của Sprite Studio 3.0:

```bash
mkdir -p /tmp/player_pack && unzip -o module/player/assets/player_farmer_assetpack.zip -d /tmp/player_pack
node "Sprite Studio/sprite-check.mjs" /tmp/player_pack/player_farmer.source.json --ascii 1 --png
```

Các file trong `assets/`:

- `player_farmer_sheet.png` — sheet runtime 64 frame, 8 cột × 8 hàng, mỗi ô `128×160`, đệm 1 px (ô `130×162`), nền trong suốt.
- `player_farmer_assetpack.zip` — Asset Pack gồm `player_farmer_sheet.png`, `player_farmer.asset.json` (metadata anchor/clip/FPS/vùng va chạm/landmark), `player_farmer.tres` (`SpriteFrames` Godot 4) và `player_farmer.source.json` (nguồn để sửa).

Khi xuất lại từ CLI, dùng `--export-pack` vào thư mục tạm rồi chỉ chép `player_farmer_assetpack.zip` và `player_farmer_sheet.png` vào `assets/` để tránh trùng lặp file rời.

Thứ tự frame trong sheet: idle `0–15`, walk `16–39`, fishing `40–63`; trong mỗi animation, hướng lần lượt `S, E, N, W`. Điểm neo là `(64,158)`. `player_module.gd` dùng nearest filtering, billboard và `pixel_size = 0.0068`, giữ nguyên vị trí `Visual` hiện có trong `player.tscn`.
