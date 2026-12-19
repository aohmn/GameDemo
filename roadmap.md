# Roadmap — Các bước đã hoàn thành

File này chỉ ghi nhận các bước đã thực sự hoàn thành. Tài liệu thiết kế không đồng nghĩa với tính năng đã được triển khai trong game; trạng thái đó được ghi rõ ở từng mục.

## Đã hoàn thành

- [x] 2026-12-17 — Thiết lập định hướng game mobile câu cá pixel 2D trong map 3D và nguyên tắc kỹ thuật trong `AGENTS.md`.
- [x] 2026-12-17 — Hoàn thành tài liệu thiết kế map mở đầu Bến Đò Cây Gạo trong `roadmap_1.md`; phần scene trong Godot được dựng ở các mục sau.
- [x] 2026-12-17 — Hoàn thành và điều chỉnh tài liệu `module_structure.md` theo cấu trúc mỗi hệ thống/mỗi map là module riêng, giao tiếp qua API. Prototype hiện có `fishing`, `player`, `fish`, `map_tan_thu`, `input` và `ui`; `inventory` cùng `map_ben_tau` vẫn ở mức thiết kế.
- [x] 2026-12-17 — Thiết kế mockup màn hình tải và map thuần Việt trong `design/`, sau đó dựng scene tải, map `map_tan_thu`, player pixel và vòng câu thử. **Prototype chưa được chạy kiểm tra trong Godot ở môi trường này; nội dung mở rộng và export Android còn thiếu.**
- [x] 2026-12-17 — Sửa hai lỗi suy luận kiểu trong `app/game_root.gd` và đổi tham số `position` gây shadow trong `map_module.gd` theo ảnh lỗi Godot 4.8. **Chờ chạy lại project để xác nhận runtime.**
- [x] 2026-12-17 — Dựng atlas pixel art 6 bề mặt map bằng Sprite Studio, tích hợp shader nearest-repeat cho cỏ, sông/ao sen, mái ngói đình, ván bến, đường đất và ruộng lúa trong map `Bến Đò Cây Gạo`. **Asset còn ở mức prototype; chưa chạy trong Godot tại môi trường này.**
- [x] 2026-12-18 — Chuyển vật liệu runtime của map sang shader thủ tục trên mesh; bỏ atlas và ảnh NPC khỏi tham chiếu runtime, dựng Bác Tư bằng mesh màu phẳng. Player và cá vẫn dùng sprite asset riêng. **Chưa thể chạy kiểm tra trong Godot vì môi trường hiện tại không có executable Godot.**
- [x] 2026-12-18 — Bổ sung joystick ảo trái vào module UI, nối vector di chuyển qua module input và giữ nút câu lớn bên phải trong vùng an toàn; co giãn bố cục cho màn hình ngang hẹp. **Chưa thể chạy thử cảm ứng trong Godot vì môi trường hiện tại không có executable Godot.**
- [x] 2026-12-18 — Gỡ polling bàn phím, xử lý chuột và thiết lập tay cầm khỏi gameplay; giữ màn hình chạm, joystick ảo và nút UI làm bộ điều khiển duy nhất. Đồng bộ hướng dẫn và tài liệu module. **Chưa chạy xác nhận trong Godot vì môi trường hiện tại không có executable Godot.**
- [x] 2026-12-18 — Vẽ lại player trong Sprite Studio với 36 frame idle/walk/fishing cho bốn hướng; xuất PNG 6×6 và metadata, nối pose fishing với state `waiting`/`bite`. **Chưa chạy scene Godot để kiểm tra runtime trong môi trường này.**
- [x] 2026-12-19 — Làm lại player HD-2D bằng Sprite Studio 3.0: 64 frame (idle 4, walk 6, fishing 6 cho mỗi hướng S/E/N/W), nguồn `sprite-agent` 22 màu có viền/bóng đổ, xuất Asset Pack `player_farmer_assetpack.zip` (kèm source, metadata và `player_farmer.tres`); cập nhật runtime sheet 8×8 đệm 1 px. **sprite-check báo OK; chưa chạy scene Godot để kiểm tra runtime trong môi trường này.**
- [x] 2026-12-19 — Vẽ icon pixel art **cần câu trúc** 64×64 bằng Sprite Studio (`rod_truc.sprite.json`, `sprite-check` OK, xuất PNG/`.tres`/metadata vào `module/fishing/equipment/rods/assets/`) và nối vào cửa hàng qua `icon_path` + `shop_item_row.gd`. **Chưa chạy Godot để kiểm tra hiển thị runtime.**
- [x] 2026-12-19 — Nối module `shop` vào `GameRoot` qua `app/shop_bridge.gd` (inject Fishing API, ví thử nghiệm 120 xu, sở hữu đồ tạm), thêm nút **CỬA HÀNG** trong hub và giao diện cửa hàng nhóm Cần câu/Mồi câu có mua bằng cảm ứng; tách `app/camera_director.gd` để giữ file dưới 150 dòng. **Chưa chạy Godot để kiểm tra runtime trong môi trường này.**
- [x] 2026-12-18 — Hoàn thiện HUD hub với Sổ cá, Túi đồ, Bản đồ, Nhiệm vụ và popup kết quả có hình cá; vẽ, xuất bộ icon nearest từ Sprite Studio và nối danh sách cá theo điểm câu. **Chưa chạy scene Godot để kiểm tra runtime trong lượt này.**

## Quy ước cập nhật

Chỉ thêm mục vào phần “Đã hoàn thành” sau khi công việc tương ứng đã được thực hiện. Ghi riêng trạng thái tài liệu thiết kế và trạng thái triển khai trong game để không nhầm bản thiết kế với tính năng đã chạy.
