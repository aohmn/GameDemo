# ROADMAP_UPDATE — THUYỀN ĐẬU BẾN, LÊN/XUỐNG VÀ CÂU CÁ TRÊN BỜ

**Trạng thái:** Thiết kế đã chốt, chưa triển khai đầy đủ.
**Mục tiêu:** Thuyền luôn có vị trí neo tại bến MARINA; người chơi chủ động lên/xuống thuyền bằng nút tương tác; câu cá được cả khi đứng trên bờ và khi ở trên thuyền.
**Nền tảng:** Godot 4.8, Android landscape, touch-first.

## Nhật ký bổ sung — PLAYER public visual API

- Bổ sung `PlayerVisual.get_rod_grip_world_position() -> Vector3`, trả về vị trí world-space hiện tại của `RodGripMarker`, bao gồm transform của tay phải.
- Cập nhật `modules/player/AGENTS.md` để ghi nhận hợp đồng public visual API.
- Đây là prerequisite cho UPDATE-07 BASE; chưa triển khai adapter BASE và không đánh dấu UPDATE-07 hoàn tất.
- Chưa kiểm tra trên Android; cần xác nhận điểm gắn cần di chuyển đúng theo pose tay khi tích hợp adapter.
