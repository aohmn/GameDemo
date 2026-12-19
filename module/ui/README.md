# UI Module

HUD cảm ứng cho khu câu cá hiện tại và bảng **Sổ tay làng quê**. Module hiển thị trạng thái được truyền từ `GameRoot`, phát `action_pressed` và `movement_input_changed`, không tự quản lý tiến trình hay vật phẩm.

## HUD và Sổ tay

- HUD hiển thị địa điểm, mục tiêu hiện tại, lời nhắc câu cá, joystick ảo bên trái và nút hành động bên phải.
- Nút **SỔ TAY** mở bốn mục: **Sổ cá**, **Túi đồ**, **Bản đồ** và **Nhiệm vụ**. Có thể đóng bảng bằng nút **ĐÓNG**.
- Sổ cá và bản đồ nhận tên loài, tên điểm câu và vùng từ `Fish API`/`Map API` qua `set_hub_context(map_info, fishing_spot, fish_catalog)`.
- Mỗi dòng Sổ cá và thẻ bắt cá lấy ảnh pixel-art trực tiếp từ `sprite_sheet_path`/`sprite_frames_path` của loài/biến thể (Boss có sheet riêng); `fish_icon.gd` cắt khung `swim` đầu tiên và tô sắc theo `skin`, chỉ dùng icon chung khi thiếu ảnh.
- Túi đồ hiển thị trạng thái trống cho tới khi module inventory cung cấp dữ liệu; UI không tự tạo hoặc lưu vật phẩm.
- Thẻ bắt cá có hình minh họa pixel, tên, độ hiếm và nút đóng để quay lại chơi ngay.

## Asset

`assets/hub_icons.sprite.json` là source pixel art được nhập vào `Sprite Studio/Sprite-Studio-2_5.html`. `hub_icons.png` là sheet 6 khung 32×32 xuất từ Sprite Studio ở scale 1x; `hub_icons.meta.json` mô tả từng khung. Icon runtime dùng lọc nearest.

## Mobile

Bố cục tuân theo vùng an toàn, co giãn theo viewport ngang và ẩn joystick/nút câu khi Sổ tay mở. Nút UI nhận chạm qua `input_devices/pointing/emulate_mouse_from_touch`; không có gameplay input bằng bàn phím, chuột hoặc tay cầm.
