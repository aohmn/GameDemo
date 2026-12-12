# ROADMAP_ROD — THIẾT BỊ CÂU CÁ

**Phạm vi:** Cần câu, máy câu, dây câu, mồi và tác động của trang bị lên gameplay.
**Không phụ trách:** Nhịp đấu cá (ROADMAP_FISHING.md), tiền/cửa hàng (ROADMAP_PLAYER.md), giao diện trang bị (ROADMAP_UI.md).

## Checklist

- [ ] ROD-01. Chuẩn hóa dữ liệu cần câu, máy câu, dây câu và mồi.
- [ ] ROD-02. Xây chỉ số và giới hạn của từng loại thiết bị.
- [ ] ROD-03. Áp dụng chỉ số cần câu vào khả năng kiểm soát cá.
- [ ] ROD-04. Áp dụng máy câu vào lực kéo và khả năng xử lý cá.
- [ ] ROD-05. Áp dụng dây câu vào giới hạn chịu tải và nguy cơ đứt dây.
- [ ] ROD-06. Xây tác động của mồi đến nhóm cá có thể thu hút.
- [ ] ROD-07. Xây API trang bị/tháo trang bị và lưu lựa chọn hiện tại.
- [ ] ROD-08. Kiểm tra cân bằng thiết bị với các nhóm cá.

**Điều kiện hoàn tất:** Thay đổi trang bị tạo khác biệt đo được; lựa chọn trang bị được lưu và tải đúng.

## Nhật ký
- Hoàn thành lớp dữ liệu nền tảng ROD-01 (`RodData`, `ReelData`, `LineData`, `BaitData`), các file mẫu `.tres` và tài liệu `modules/rod/AGENTS.md`. Chưa kiểm tra trên Android; giữ nguyên checklist `[ ]`.
- Hoàn thành ROD-02: định nghĩa giới hạn chỉ số hợp lệ (`@export_range`), hàm `is_valid()` chặn ID/tên rỗng, giá trị ngoài dải, `NaN`/`INF`, và công thức `LineData.get_effective_break_threshold()`. Chưa kiểm tra trên Android; giữ nguyên checklist `[ ]`.
- Hoàn thành nền tảng API cho ROD-03 (`api/rod_api.gd` với `initialize()`, `is_initialized()`, `get_control_power()`). Tích hợp vào `FISHING` và kiểm tra trên Android vẫn chưa thực hiện; giữ nguyên checklist `[ ]`.
- Hoàn thành nền tảng API cho ROD-04A (`RodAPI` nạp/kiểm tra `starter_reel.tres` và mở `get_drag_force()`, `get_retrieve_speed()`). Tích hợp máy câu vào `FISHING` và kiểm tra trên Android vẫn chưa thực hiện; giữ nguyên checklist `[ ]`.
- Hoàn thành nền tảng API cho ROD-05A (`RodAPI` nạp/kiểm tra `nylon_line.tres` và mở `get_effective_break_threshold()`). Tích hợp dây câu vào `FISHING` và kiểm tra trên Android vẫn chưa thực hiện; giữ nguyên checklist `[ ]`.
- Hoàn thành tích hợp ROD-05B vào `FISHING` (`FishingAPI` truyền `get_effective_break_threshold()` vào `FishingController` để kiểm tra ngưỡng đứt dây liên tục 0.6 s). Chưa kiểm tra trên Android; giữ nguyên checklist `[ ]`.
- Hoàn thành nền tảng API cho ROD-06A (`RodAPI` nạp/kiểm tra `shrimp_bait.tres` và mở `get_target_fish_groups()`, `get_attraction_bonus()`). Tích hợp mồi vào `FISH`/`FISHING` và kiểm tra trên Android vẫn chưa thực hiện; giữ nguyên checklist `[ ]`.
- Hoàn thành ROD-07A: mở API chọn/tháo/truy vấn trang bị trong bộ nhớ (`equip_*`, `unequip_*`, `get_equipped_*_id`) trên `RodAPI` với giá trị an toàn khi tháo slot. Lưu/tải và kiểm tra trên Android vẫn chưa thực hiện; giữ nguyên checklist `[ ]`.
- Hoàn thành ROD-07B: thêm `save_equipment()` và `load_equipment()` trên `RodAPI` dùng `ConfigFile` (`user://rod_equipment.cfg`, `version = 1`), kiểm tra toàn vẹn trước khi áp dụng. Kiểm tra trên Android vẫn chưa thực hiện; giữ nguyên checklist `[ ]`.
