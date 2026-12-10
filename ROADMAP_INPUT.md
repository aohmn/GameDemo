# ROADMAP_INPUT — ĐẦU VÀO CẢM ỨNG

**Tầm nhìn:** Cung cấp component điều khiển cảm ứng dùng chung, tách biệt khỏi logic gameplay.

## Phạm vi sở hữu
- Joystick cảm ứng có thể tái sử dụng bởi PLAYER/BASE và SHIP.
- Phát vector chuẩn hóa; tự reset về ZERO khi người dùng thả.
- Không sở hữu cách diễn giải vector hoặc chuyển động gameplay.

## Checklist
- [ ] INPUT-01. Tạo scene/API joystick công khai, nhận một touch index, phát vector chuẩn hóa và reset khi thả; chờ chủ dự án xác nhận trên Android.
- [ ] INPUT-02. Mở rộng các component cảm ứng dùng chung khác khi có task được giao.

## Điều kiện hoàn tất
- Joystick hoạt động bằng cảm ứng trên Android.
- Vector nằm trong miền -1..1 và trở về ZERO khi thả.
- Không phụ thuộc module gameplay.

## Nhật ký
- Tạo component joystick dùng chung; chưa tích hợp vào BASE hoặc SHIP. Chưa kiểm tra runtime.
