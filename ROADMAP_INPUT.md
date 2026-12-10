# ROADMAP_INPUT — ĐẦU VÀO CẢM ỨNG

**Tầm nhìn:** Cung cấp component nhận cảm ứng nguyên thủy, tách biệt khỏi logic gameplay và bố cục điều khiển.

## Phạm vi sở hữu
- Joystick cảm ứng có thể tái sử dụng bởi CONTROL và các module khác.
- Phát vector chuẩn hóa; tự reset về ZERO khi người dùng thả.
- Không sở hữu camera, bố cục HUD hoặc cách diễn giải vector.

## Checklist
- [ ] INPUT-01. Tạo scene/API joystick công khai, nhận một touch index, phát vector chuẩn hóa và reset khi thả; chờ chủ dự án xác nhận trên Android.
- [ ] INPUT-02. Mở rộng các component cảm ứng dùng chung khác khi có task được giao.

## Điều kiện hoàn tất
- Joystick hoạt động bằng cảm ứng trên Android.
- Vector nằm trong miền -1..1 và trở về ZERO khi thả.
- Không phụ thuộc module gameplay hoặc CONTROL.

## Nhật ký
- Component joystick dùng chung được CONTROL tích hợp qua public scene; INPUT vẫn chỉ sở hữu nhận cảm ứng và phát vector, không phụ thuộc CONTROL.
- Chưa kiểm tra runtime Android.
