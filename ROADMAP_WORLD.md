# ROADMAP_WORLD — MÔI TRƯỜNG, THỜI GIAN VÀ THỜI TIẾT

**Phạm vi:** Chu kỳ ngày/đêm, ánh sáng, thời tiết và tác động đến điều kiện câu cá.
**Không phụ trách:** Dữ liệu ngư trường (ROADMAP_MAP.md), bảng dữ liệu loài cá (ROADMAP_FISH.md).

## Checklist

- [ ] WORLD-01. Xây hệ thống thời gian ngày/đêm.
- [ ] WORLD-02. Thể hiện thay đổi ánh sáng và màu môi trường theo thời gian.
- [ ] WORLD-03. Xây dữ liệu các trạng thái thời tiết.
- [ ] WORLD-04. Thể hiện thời tiết bằng hiệu ứng nhẹ, phù hợp Android.
- [ ] WORLD-05. Liên kết thời gian với điều kiện xuất hiện của loài cá qua API/dữ liệu.
- [ ] WORLD-06. Liên kết thời tiết với điều kiện xuất hiện của loài cá.
- [ ] WORLD-07. Hiển thị thời gian và thời tiết trong HUD/bản đồ (phối hợp ROADMAP_UI.md).
- [ ] WORLD-08. Kiểm tra chuyển đổi môi trường và tính nhất quán bảng cá.

**Điều kiện hoàn tất:** Thời gian/thời tiết thay đổi diện mạo đại dương và tác động có chủ đích đến cơ hội câu cá.

## Nhật ký
- 2026-12-12: Khởi tạo module `modules/world/` với `api/sky_environment.tscn` (bầu trời ban ngày, mặt trời, ambient, sương mù, 14 đám mây voxel). Chưa kiểm tra trên Android.
- Chưa có task nào được xác nhận hoàn thành.
