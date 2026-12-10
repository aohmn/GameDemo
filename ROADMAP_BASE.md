# ROADMAP_BASE — ĐẢO TÀU CĂN CỨ

**Tầm nhìn:** Một hòn đảo khổng lồ giữa đại dương, được kiến tạo với hình dáng một con tàu thám hiểm hiện đại. Đây là căn cứ cố định và trung tâm tiện ích của người chơi; tàu không di chuyển.

**Phạm vi BASE sở hữu:**
- Hình dáng tổng thể, thân tàu, boong, tầng, cầu thang, hành lang và kiến trúc.
- Bố trí, hình ảnh và tương tác tại các tiện ích trên đảo tàu.
- Không sở hữu bản đồ/ngư trường, kinh tế người chơi hoặc dữ liệu bộ sưu tập.

**Ranh giới module:**
- **BASE:** cấu trúc đảo tàu, không gian, phòng/khu chức năng và điểm tương tác.
- **MAP:** bản đồ đại dương, vùng biển, ngư trường và lựa chọn điểm câu. Không điều khiển di chuyển đảo tàu.
- **PLAYER:** tiền tệ, cấp độ, tiến trình, cửa hàng và chi phí nâng cấp.
- **COLLECTION:** dữ liệu cá đã bắt và bộ sưu tập; BASE chỉ trình bày dữ liệu qua API công khai.
- BASE không đọc implementation hoặc node tree nội bộ của module khác; tích hợp qua public API/signals theo kiến trúc chung.

## Checklist

- [ ] BASE-01. Thiết kế tổng thể đảo tàu khổng lồ, silhouette thân tàu và phân khu chức năng.
- [ ] BASE-02. Xây thân tàu, boong chính, các tầng, cầu thang, sàn và hành lang.
- [ ] BASE-03. Xây đài chỉ huy với tiện ích xem bản đồ và chọn ngư trường; không có điều khiển di chuyển tàu.
- [ ] BASE-04. Xây không gian đi bộ, camera khám phá và tương tác chạm với tiện ích.
- [ ] BASE-05. Xây khu câu cá trên boong, điểm đứng câu và giao diện bắt đầu phiên câu.
- [ ] BASE-06. Xây thủy cung trưng bày cá, kết nối dữ liệu từ COLLECTION qua API.
- [ ] BASE-07. Xây xưởng trang bị, hiển thị và truy cập chức năng nâng cấp thiết bị qua PLAYER/ROD.
- [ ] BASE-08. Xây khu sinh hoạt, hồ sơ, nhiệm vụ và cửa hàng; lấy dữ liệu từ module sở hữu tương ứng.
- [ ] BASE-09. Xây kho và phòng máy như khu tiện ích/trang trí; không thêm hệ thống nhiên liệu hoặc sinh tồn.
- [ ] BASE-10. Tích hợp các tiện ích BASE với MAP, PLAYER, COLLECTION và hệ thống lưu theo public API; không sở hữu dữ liệu nghiệp vụ của module khác.
- [ ] BASE-11. Hoàn thiện ánh sáng, âm thanh, hiệu ứng môi trường và tối ưu trên Android.

## Điều kiện hoàn tất

- Đảo tàu có hình dáng tàu khổng lồ, đứng cố định giữa đại dương.
- Người chơi có thể đi bộ và truy cập các khu tiện ích đã triển khai.
- Các tiện ích hiển thị/điều khiển đúng dữ liệu qua API của module sở hữu.
- Không có cơ chế di chuyển đảo tàu, sinh tồn, thu gom tài nguyên hoặc chế tạo để sống.

## Nhật ký

- Roadmap được tạo theo thiết kế đã được chủ dự án duyệt. Chưa có task triển khai nào được xác nhận hoàn thành.
