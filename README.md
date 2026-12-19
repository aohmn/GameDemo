# Bến Đò Cây Gạo

Prototype game câu cá mobile trên Godot 4.8, khóa ở hướng ngang và hỗ trợ xoay giữa hai chiều ngang bằng cảm biến. Map mở đầu dùng mesh và shader 3D, không dùng texture asset; player và cá dùng pixel art 2D, điều khiển bằng cảm ứng.

## Chạy thử

1. Mở Godot 4.8 và import `project.godot`.
2. Chạy project bằng F5. Game hiển thị màn hình tải rồi tự vào map `map_tan_thu`.
3. Dùng joystick ảo bên trái hoặc chạm vào mặt đất để di chuyển.
4. Nút cảm ứng dưới bên phải sẽ đưa nhân vật tới bến đò. Khi tới gần, chạm **QUĂNG CẦN**; chờ phao chìm rồi chạm **KÉO CẦN!**.
5. Chạm **SỔ TAY** ở góc trên bên phải để mở sổ cá, túi đồ, bản đồ và mục tiêu.

## Player

Player có idle, walk và fishing theo bốn hướng (`south`, `east`, `north`, `west`). Sprite sheet 64 frame được vẽ trong `Sprite Studio/`; source, PNG runtime, metadata và `.tres` nằm trong `module/player/assets/`. Khi đang chờ phao hoặc cá cắn, player giữ dáng câu; joystick vẫn ưu tiên dáng đi. Chi tiết pipeline nằm trong [module/player/README.md](module/player/README.md).

## Sổ tay trong game

Nút **SỔ TAY** mở bảng hub gồm sổ cá theo điểm câu, túi đồ, thông tin map và hướng dẫn nhiệm vụ. Danh sách cá lấy từ dữ liệu điểm câu hiện tại. Túi đồ có trạng thái trống cho tới khi module inventory được triển khai. Icon pixel art và metadata thuộc `module/ui/assets/`.

Trong hub, nút **CỬA HÀNG** mở bảng cửa hàng dụng cụ: nhóm **CẦN CÂU** (cần trúc) và **MỒI CÂU** (mồi cơ bản) lấy qua Fishing API. Người chơi chạm **MUA** để mua bằng ví thử nghiệm 120 xu trong `app/shop_bridge.gd`; ví và số lượng đồ sẽ chuyển sang module inventory khi module này được triển khai. Cần câu đã sở hữu không mua lặp lại. Icon cần trúc 64×64 được vẽ bằng Sprite Studio (`module/fishing/equipment/rods/assets/rod_truc.sprite.json`) và hiển thị qua trường `icon_path` của dữ liệu trang bị.

## Phạm vi prototype

- Màn hình tải đọc tiến trình tải scene thật.
- Map có cổng làng, sân đình, giếng, ruộng lúa, cây gạo, bến đò, thuyền nan và ao sen.
- Có một điểm câu đầu và vòng câu thử với cá rô đồng/cá diếc.
- Chưa có lưu game, inventory, trang bị chọn được, nhiệm vụ hoàn chỉnh, bản đồ thứ hai hoặc export Android. Cửa hàng đã mở từ hub và hiển thị cần trúc/mồi cơ bản nhưng dùng ví thử nghiệm, chưa tác động vào vòng câu.

Thiết kế chi tiết và mockup nằm trong `roadmap_1.md` và `design/`. Cấu trúc module được mô tả trong `module_structure.md`.
