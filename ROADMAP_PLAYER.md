# ROADMAP_PLAYER — NGƯỜI CHƠI VÀ TIẾN TRÌNH

**Phạm vi:** Hồ sơ người chơi, hình ảnh nhân vật chính (`player_visual.tscn`), tiền tệ, XP/cấp độ, phần thưởng, bán cá, cửa hàng và nâng cấp thuyền.
**Không phụ trách:** Chỉ số thiết bị (ROADMAP_ROD.md), sổ tay cá (ROADMAP_COLLECTION.md), di chuyển vùng biển (ROADMAP_MAP.md).

## Checklist

- [ ] PLAYER-01. Xây dữ liệu ví tiền và đơn vị tiền tệ.
- [ ] PLAYER-02. Tạo kết quả thưởng sau mỗi lượt câu.
- [ ] PLAYER-03. Xây chức năng bán cá; tính giá theo loài/kích thước/độ hiếm.
- [ ] PLAYER-04. Xây cửa hàng thiết bị cơ bản.
- [ ] PLAYER-05. Xây mua thiết bị và kiểm tra điều kiện tiền.
- [ ] PLAYER-06. Xây cấp độ/ngưỡng tiến trình dựa trên hoạt động câu.
- [ ] PLAYER-07. Xây nâng cấp thuyền khi được mở trong thiết kế gameplay.
- [ ] PLAYER-08. Xây lưu/tải tiến trình bằng user://.
- [ ] PLAYER-09. Xử lý dữ liệu lưu có phiên bản và giá trị mặc định an toàn.
- [ ] PLAYER-10. Kiểm tra đóng/mở game và xác nhận tiến trình không mất.
- [ ] PLAYER-11. Thiết lập ranh giới sở hữu hình ảnh nhân vật chính và public scene `res://modules/player/api/player_visual.tscn`.
- [ ] PLAYER-12. Hoàn thiện/nâng cấp thiết kế hình ảnh nhân vật 3D Stud-Voxel và trang phục trong `player_visual.tscn`.

**Điều kiện hoàn tất:** Người chơi nhận thưởng, bán cá, mua/nâng cấp và tiếp tục tiến trình sau khi mở lại game.

## Nhật ký
- Khởi tạo module PLAYER: PlayerAPI, hồ sơ hiển thị, ví tiền, cấu hình mặc định và tài liệu quyền sở hữu. PLAYER-01 vẫn chờ kiểm tra tích hợp trên Android.
- Tách quyền sở hữu hình ảnh nhân vật chính từ BASE sang PLAYER qua public scene `res://modules/player/api/player_visual.tscn` (root `Node3D`, forward `-Z`, gốc tọa độ tại mặt đất). Chưa xác nhận trên Android.
