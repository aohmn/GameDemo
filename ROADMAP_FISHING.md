# ROADMAP_FISHING — CƠ CHẾ CÂU CÁ

**Phạm vi:** Vòng lặp câu cá từ thả phao đến bắt cá/thất bại.
**Không phụ trách:** AI/dữ liệu loài cá (ROADMAP_FISH.md), thiết bị (ROADMAP_ROD.md), HUD/menu (ROADMAP_UI.md).

## Checklist
- [ ] FISHING-01. Trạng thái và luồng một lượt câu.
- [ ] FISHING-02. Tích lực khi giữ nút; thả để ném phao theo quỹ đạo đạn đạo 6–18 m.
- [ ] FISHING-03. Phao nổi bằng spring-damper; tín hiệu rung/chìm khi cá cắn.
- [ ] FISHING-04. Thao tác đúng thời điểm để đóng cá.
- [ ] FISHING-05. Dây Verlet 24 đoạn; chùng có võng, căng thì thẳng.
- [ ] FISHING-06. Cá có mass theo loài/kích thước, thrust, drag nước, đổi hướng và hành vi riêng.
- [ ] FISHING-07. Thu dây khi giữ; drag nhả dây khi thả; tension 0–100.
- [ ] FISHING-08. Đứt dây ở 100 trong 0.6 s; tuột lưỡi dưới 10 trong 2 s; bắt khi cách thuyền dưới 2 m.
- [ ] FISHING-09. Kiểm tra vòng lặp câu cá trên Android và sửa lỗi.

**Điều kiện hoàn tất:** Cast, phao nổi, đóng cá, đấu cá bằng vật lý dây/cá và bắt hoặc thất bại; thời gian mục tiêu cá cơm 8 s, cá thu 15 s, cá mú 25 s.

## Nhật ký
- Sửa định vị dấu cắn phao: đổi tọa độ viewport sang local bằng inverse canvas transform, không gọi `Control.to_local()` (API không tồn tại).
- Sửa lỗi khởi tạo SubViewport cá trong catch card: bỏ `Camera3D.look_at()` khi camera còn detached; camera mặc định đã hướng -Z đúng về gốc cảnh.
- Camera câu cá giữ góc mặt biển xuyên suốt; không tạo camera/môi trường dưới nước.
- Bóng cá voxel tối trên mặt biển bám phao, scale theo loài.
- Thay progress PERFECT cũ bằng tiến độ % khoảng cách cá đã thu về; signal fight_values_changed(progress, force) giữ nguyên hợp đồng.
- Thêm tích lực cast, quỹ đạo trọng lực, spring-damper phao và dây Verlet 24 đoạn.
- Thêm khối lượng theo loài/kích thước, lực đẩy, drag nước, đổi hướng; cá thu burst, cá mú dive và kéo nặng.
- Tách mô phỏng cá và dựng visuals phiên câu thành helper thuộc FISHING; gom thông số điều chỉnh vào fishing_config.gd.
- Nối tension từ FISHING sang public ShipVessel.set_rod_tension() để cần câu uốn theo tải.
- Thu dây khi giữ, nhả dây khi thả; tension dựa trên độ giãn và lực cá; ngưỡng snap/slip theo thời gian.
- Toàn bộ tham số gameplay/physics được gom trong config/fishing_config.gd.
- Sửa lỗi callback cast dùng biến target chưa khai báo: đồng bộ tham số _on_cast_started() với biến được sử dụng.
- Static review; chưa chạy Godot/editor; checklist vẫn chờ xác nhận Android.
- Tích hợp `RodAPI` vào `FishingAPI`, `FishingGame`, `FishingSession`, `FishingController` và `FishingFightPhysics`: nhân `control_power` vào lực kéo cá về thuyền. Chưa kiểm tra trên Android; `FISHING-09` vẫn chờ xác nhận Android.
- Tích hợp thông số máy câu (`drag_force`, `retrieve_speed`) từ `RodAPI` vào `FishingFightPhysics` (ROD-04B). Chưa kiểm tra trên Android; `FISHING-09` vẫn chờ xác nhận Android.
- Tích hợp ngưỡng đứt dây hiệu dụng (`get_effective_break_threshold()`) từ `RodAPI` vào `FishingController` (ROD-05B), giữ nguyên bộ đếm 0.6 s và fallback `Config.SNAP_TENSION`. Chưa kiểm tra trên Android; `FISHING-09` vẫn chờ xác nhận Android.
- Tích hợp dữ liệu mồi câu (`get_target_fish_groups()`, `get_attraction_bonus()`) từ `RodAPI` qua `FishingAPI`/`FishingController` vào `FishAPI.roll_fish()` (ROD-06C). Chưa kiểm tra trên Android; `FISHING-09` vẫn chờ xác nhận Android.

- Thiết lập hợp đồng `FishingAnglerSource` độc lập môi trường và adapter `ShipFishingAnglerSource`; FishingSession dùng hợp đồng này, giữ `setup(boat)` làm đường tương thích. Chưa kiểm tra Android.
