# AGENTS — WORLD

## Vai trò
Sở hữu bầu trời, ánh sáng mặt trời, ambient, sương mù đường chân trời và mây voxel ban ngày.

## Public API
- Public scene: `res://modules/world/api/sky_environment.tscn` (root `Node3D` gắn `api/sky_environment.gd`).
- `SkyEnvironment.get_sun_direction() -> Vector3`: hướng chuẩn hóa từ mặt đất về phía mặt trời.

## File sở hữu
- `api/sky_environment.tscn`, `api/sky_environment.gd`: scene bầu trời ban ngày công khai.
- `data/sky_config.gd`: cấu hình màu sắc, ánh sáng, sương mù và mây voxel.
- `presentation/voxel_clouds.gd`: 14 đám mây voxel trôi chậm trong một `MultiMeshInstance3D`.

## Quy tắc
- Chỉ sửa trong `modules/world/`; không phụ thuộc trực tiếp vào BASE hoặc MAP.
- GDScript typed, 4 spaces, mỗi file <= 149 dòng.
- Chỉ static review; không đánh dấu roadmap hoàn thành trước khi xác nhận trên Android.
