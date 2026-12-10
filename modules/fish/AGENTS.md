# FISH — Module Guide

## Trách nhiệm
Sở hữu dữ liệu loài cá, tỷ lệ chọn cá và model voxel/animation. Không sở hữu luật đấu cá.

## Public API
- `roll_fish() -> Dictionary`: snapshot ID, tên, HP, pull, behavior và khoảng kích thước.
- `get_profile(fish_id: String) -> Dictionary`: trả bản sao; ID không hợp lệ trả Dictionary rỗng.
- `mount_visual(parent: Node3D, fish_id: String) -> bool`: tự tạo model tại điểm trình bày được inject.
- `set_struggling(active: bool)`, `clear_visual()`: điều khiển/giải phóng model do Fish sở hữu.

## File
- `api/fish_api.gd`
- `presentation/fish_visual.gd`
- `presentation/den_ma/voxel_builder.gd`: kích thước voxel theo world units, studs trụ phẳng theo màu vật liệu.
- `presentation/den_ma/body.gd`: thân đá rạn dạng vòm ellipsoid, vỏ voxel bề mặt và hõm mặt phía +X.
- `presentation/den_ma/head.gd`: mặt lộ ra ngoài thân, miệng rộng, môi, nanh và mắt hổ phách.
- `presentation/den_ma/fins.gd`: vây ngực và đuôi nhô khỏi thân tối thiểu 2.5 units.
- `presentation/den_ma/lure.gd`: cần san hô cao, 3 đèn hổ phách emissive và ánh sáng.
- `presentation/den_ma/animator.gd`: trạng thái ngủ/thức và chuyển động.
- `presentation/den_ma/den_ma.gd`: lắp ráp boss Đèn Ma.

Đèn Ma là model presentation nội bộ của Fish; viewer chỉ dùng để trưng bày. Fishing chỉ gọi FishAPI, không truy cập script/model nội bộ. Checklist roadmap chỉ hoàn tất sau xác nhận Android của chủ dự án.
