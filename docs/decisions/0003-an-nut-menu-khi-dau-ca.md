# 0003 — Ẩn nút menu khi đang đấu cá (FIGHT)

## Bối cảnh
Khi giằng co cá (FIGHT), màn hình ngang Android cần không gian cho thanh HP/Sức/Nội Năng, Camera Dưới Nước, thanh Lực Căng và Joystick. 4 nút menu (Túi Cá, Trang Bị, Kỹ Năng, Cài Đặt) ở cạnh trên dễ bị chạm nhầm hoặc chồng lấn với HUD chiến đấu.

## Quyết định
Ẩn hoàn toàn 4 nút menu (`BtnToggleInventory`, `BtnToggleEquipment`, `BtnToggleSkills`, `BtnToggleSettings`) khi trạng thái chuyển sang `FIGHT`, và hiện lại khi kết thúc trận đấu (`IDLE`, `CAUGHT`, `FAILED`, `ESCAPED`).

## Hệ quả
- Không xảy ra chạm nhầm mở menu giữa lúc giằng co trên màn hình cảm ứng.
- Giải phóng vùng góc trên cho thanh trạng thái và Camera Dưới Nước.
- Khi thoát trạng thái `FIGHT`, các nút menu tự động hiện lại bình thường.
