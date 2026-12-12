# ROADMAP_CONTROL — ĐIỀU KHIỂN CẢM ỨNG VÀ CAMERA

**Tầm nhìn:** Tách lớp điều khiển cảm ứng khỏi gameplay phương tiện; cung cấp joystick và camera bám cố định qua public API.

## Phạm vi sở hữu
- Joystick 360° được bố trí trong HUD.
- Không nhận gesture vuốt để xoay camera.
- Camera cố định: cao 34 m, lùi 18 m, pitch -62°, FOV 45°; bám theo vị trí consumer cung cấp.
- Phát vector joystick và cung cấp yaw camera; không xử lý chuyển động gameplay.

## Checklist
- [ ] CONTROL-01. Public scene/API kết hợp joystick INPUT và camera cố định bám theo vị trí/hướng mục tiêu; chờ chủ dự án xác nhận trên Android.
- [ ] CONTROL-02. Mở rộng preset/layout điều khiển cho consumer khác khi có task riêng.

## Điều kiện hoàn tất
- Joystick phát vector chuẩn hóa và ZERO khi tắt.
- Camera ở offset cao 34 m/lùi 18 m theo world -Z, yaw cố định, pitch -62°, FOV 45°; không có gesture orbit.
- Không có phụ thuộc vào SHIP hoặc MAP.

## Nhật ký
- Tạo CONTROL-01: đưa joystick và camera orbit ra khỏi SHIP; CONTROL dùng public joystick scene của INPUT. SHIP chỉ nhận vector, đọc camera yaw và cung cấp vị trí bám qua public API. Chưa kiểm tra runtime Android.

- CONTROL-01 cập nhật theo yêu cầu: bỏ gesture orbit, camera cố định cao 34 m và lùi 18 m, pitch -62°, FOV 45°; joystick giữ nguyên. Chờ chủ dự án kiểm tra trên Android.
- Rig camera dùng top-level world-space để không tạo vòng lặp yaw với điều khiển lái; camera theo vị trí thuyền, hướng nhìn cố định, không swipe.

- Bổ sung `ControlRig.set_camera_active(bool)` để GameRoot chuyển quyền camera BASE ↔ SHIP qua public API; CONTROL không phụ thuộc module gameplay. Chờ kiểm tra camera trên Android.
