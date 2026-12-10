# ROADMAP_CONTROL — ĐIỀU KHIỂN CẢM ỨNG VÀ CAMERA

**Tầm nhìn:** Tách lớp điều khiển cảm ứng khỏi gameplay phương tiện; tái sử dụng joystick và camera orbit qua public API.

## Phạm vi sở hữu
- Joystick 360° được bố trí trong HUD.
- Nhận gesture vuốt nửa phải màn hình để xoay camera ngang/dọc.
- Camera world-space bám theo vị trí consumer cung cấp.
- Phát vector joystick và cung cấp yaw camera; không xử lý chuyển động gameplay.

## Checklist
- [ ] CONTROL-01. Public scene/API kết hợp joystick INPUT và camera orbit world-space; chờ chủ dự án xác nhận trên Android.
- [ ] CONTROL-02. Mở rộng preset/layout điều khiển cho consumer khác khi có task riêng.

## Điều kiện hoàn tất
- Joystick phát vector chuẩn hóa và ZERO khi tắt.
- Vuốt nửa phải xoay camera; vuốt lên ngẩng hơn, vuốt xuống chúi hơn.
- Camera bám theo mục tiêu nhưng không kế thừa rotation của consumer.
- Không có phụ thuộc vào SHIP hoặc MAP.

## Nhật ký
- Tạo CONTROL-01: đưa joystick và camera orbit ra khỏi SHIP; CONTROL dùng public joystick scene của INPUT. SHIP chỉ nhận vector, đọc camera yaw và cung cấp vị trí bám qua public API. Chưa kiểm tra runtime Android.
