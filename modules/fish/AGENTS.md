# FISH — Module Guide

## Trách nhiệm
Sở hữu dữ liệu loài cá, tỷ lệ chọn cá và model voxel/animation. Không sở hữu luật đấu cá.

## Public API
- `roll_fish(bait_target_groups: Array[StringName] = [], attraction_bonus: float = 1.0) -> Dictionary`: snapshot ID, tên, `group` (`&"coastal"`, `&"open_water"`, `&"reef"`), HP, pull, behavior và khoảng kích thước. Mặc định giữ tỷ lệ 60/30/10; khi có `bait_target_groups` hợp lệ, nhân trọng số loài khớp nhóm với `attraction_bonus` (0.5–2.0, mặc định 1.0 nếu không hợp lệ) và chọn ngẫu nhiên theo trọng số.
- `get_profile(fish_id: String) -> Dictionary`: trả bản sao; ID không hợp lệ trả Dictionary rỗng.
- `mount_visual(parent: Node3D, fish_id: String) -> bool`: tự tạo model tại điểm trình bày được inject.
- `set_struggling(active: bool)`, `clear_visual()`: điều khiển/giải phóng model do Fish sở hữu.

## File
- `api/fish_api.gd`
- `presentation/fish_visual.gd`
- `presentation/den_ma/voxel_builder.gd`: voxel theo world units, studs trụ phẳng theo màu vật liệu.
- `presentation/den_ma/body.gd`: thân cá cần câu vực sâu thuôn dài, vỏ voxel bề mặt và hõm mặt phía +X.
- `presentation/den_ma/head.gd`: mặt lộ rõ, khoang miệng sâu, hàm dưới, răng kim và mắt cyan.
- `presentation/den_ma/fins.gd`: vây ngực xòe, vây lưng gai và đuôi chẻ nhô khỏi thân.
- `presentation/den_ma/lure.gd`: cần cong dạng vòm, 3 bóng cyan emissive và ánh sáng.
- `presentation/den_ma/animator.gd`: trạng thái ngủ/thức và chuyển động.
- `presentation/den_ma/den_ma.gd`: lắp ráp boss Đèn Ma, gai lưng và sinh trưởng rạn.
- `presentation/mackerel/palette.gd`: bảng màu, material dùng chung và bake voxel thành ArrayMesh ẩn mặt trong.
- `presentation/mackerel/shape.gd`: thân cá thu hình ngư lôi 20 cột, sọc gợn sóng, mắt vàng, miệng và mang.
- `presentation/mackerel/fins.gd`: vây lưng 1-2, vây hậu môn, 5 cặp vây phụ, vây ngực/bụng và đuôi chẻ sâu.
- `presentation/mackerel/animator.gd`: chuyển động bơi, vùng vẫy và blend 0.2s giữa hai trạng thái.
- `presentation/mackerel/mackerel.gd`: lắp ráp các đốt thân/vây ngực Cá thu và điều khiển animator.
- `presentation/grouper/palette.gd`: bảng màu nâu ô-liu/đốm loang, material dùng chung và bake voxel cho Cá mú.
- `presentation/grouper/shape.gd`: thân cá mú dày bầu dục 20 cột, đầu tù lớn, mắt vàng, miệng và mang.
- `presentation/grouper/fins.gd`: vây lưng rộng, vây hậu môn, vây ngực và đuôi quạt tròn.
- `presentation/grouper/animator.gd`: chuyển động bơi chậm nặng, vùng vẫy mạnh và blend 0.2s.
- `presentation/grouper/grouper.gd`: lắp ráp các đốt thân/vây ngực Cá mú và điều khiển animator.
- `presentation/anchovy/palette.gd`: bảng màu bạc-xanh, material dùng chung và bake voxel cho Cá cơm.
- `presentation/anchovy/shape.gd`: thân cá cơm thon dài 18 cột, đầu nhọn, sọc bạc và mắt lớn hai bên.
- `presentation/anchovy/fins.gd`: vây lưng nhỏ, vây hậu môn, vây ngực và đuôi chẻ.
- `presentation/anchovy/animator.gd`: chuyển động bơi nhanh nhẹn, vùng vẫy mạnh và blend 0.2s.
- `presentation/anchovy/anchovy.gd`: lắp ráp các đốt thân/vây ngực Cá cơm và điều khiển animator.

Đèn Ma là model presentation nội bộ của Fish; viewer chỉ dùng để trưng bày. Fishing chỉ gọi FishAPI, không truy cập script/model nội bộ. Checklist roadmap chỉ hoàn tất sau xác nhận Android của chủ dự án.
