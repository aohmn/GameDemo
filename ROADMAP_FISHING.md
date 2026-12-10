# ROADMAP_FISHING — CƠ CHẾ CÂU CÁ

**Phạm vi:** Vòng lặp câu cá từ thả phao đến bắt cá/thất bại. Đây là gameplay cốt lõi.
**Không phụ trách:** AI và dữ liệu loài cá (ROADMAP_FISH.md), thiết bị (ROADMAP_ROD.md), HUD/menu (ROADMAP_UI.md).

## Checklist

- [ ] FISHING-01. Xác định trạng thái và luồng chuyển đổi của một lượt câu.
- [ ] FISHING-02. Xây thao tác thả phao bằng nút cảm ứng.
- [ ] FISHING-03. Tạo tín hiệu cá cắn câu dễ nhận biết bằng hình ảnh và âm thanh.
- [ ] FISHING-04. Xây thao tác chạm đúng thời điểm để đóng cá.
- [ ] FISHING-05. Xây đấu cá bằng nhấn giữ/thả trên một nút hành động.
- [ ] FISHING-06. Tạo HP cá, lực kéo và độ căng dây; dây có thể đứt khi quá tải.
- [ ] FISHING-07. Hoàn thiện kết quả bắt thành công/thất bại và lượt câu tiếp theo.
- [ ] FISHING-08. Hoàn thiện HUD tối thiểu cho lượt câu (phối hợp ROADMAP_UI.md).
- [ ] FISHING-09. Kiểm tra vòng lặp câu cá trên Android và sửa lỗi.

**Điều kiện hoàn tất:** Người chơi liên tục thả câu, đóng cá, đấu cá, bắt cá hoặc thất bại và bắt đầu lượt mới.

## Nhật ký
- Đã tạo prototype vòng lặp, luật đấu, cảnh 3D và HUD; chờ chủ dự án xác nhận Android. Checklist vẫn giữ [ ].
- Static review: sửa camera dưới nước liên tục hướng vào fish_anchor trong lúc chuyển cảnh; chưa xác nhận trên Android.
