# ROADMAP_FISHING — CƠ CHẾ CÂU CÁ

**Phạm vi:** Vòng lặp câu cá từ thả phao đến bắt cá/thất bại. Đây là gameplay cốt lõi.
**Không phụ trách:** AI và dữ liệu loài cá (ROADMAP_FISH.md), thiết bị (ROADMAP_ROD.md), HUD/menu (ROADMAP_UI.md).

## Checklist

- [ ] FISHING-01. Xác định trạng thái và luồng chuyển đổi của một lượt câu.
- [ ] FISHING-02. Chạm vùng nước để chọn điểm và thả phao.
- [ ] FISHING-03. Tạo tín hiệu phao rung/chìm dễ nhận biết.
- [ ] FISHING-04. Xây thao tác chạm đúng thời điểm để đóng cá.
- [ ] FISHING-05. Xây minigame giữ/thả để điều chỉnh lực cho mọi loài cá.
- [ ] FISHING-06. Tạo vùng PERFECT, tiến độ bắt cá và ngưỡng đứt dây áp dụng cho mọi loài cá.
- [ ] FISHING-07. Hoàn thiện kết quả bắt thành công/thất bại và lượt câu tiếp theo.
- [ ] FISHING-08. Hoàn thiện HUD tối thiểu cho lượt câu (phối hợp ROADMAP_UI.md).
- [ ] FISHING-09. Kiểm tra vòng lặp câu cá trên Android và sửa lỗi.

**Điều kiện hoàn tất:** Người chơi liên tục thả câu, canh phao chìm, đóng cá, giữ lực trong vùng PERFECT với mọi loài cá, bắt cá hoặc thất bại và bắt đầu lượt mới.

## Nhật ký
- Người chơi chọn điểm câu bằng thao tác chạm mặt nước; phao bay đến tọa độ được chọn, không còn dùng điểm thả cố định.
- Sau khi đóng cá, mọi loài đều vào minigame vùng PERFECT; không còn bắt tức thì với behavior calm.
- Cá calm: không burst, biên độ lực kéo 8, tiến độ bắt 30 điểm/giây; runner và heavy giữ nguyên.
- Dây và phao chỉ hiển thị từ lúc bắt đầu cast đến trước khi hiện kết quả; ẩn khi setup và READY.
- Điểm gốc dây lấy từ ShipVessel.get_rod_tip_position() để khớp đầu cần câu trên thuyền voxel.
- Prototype cũ dùng HP cá và độ căng dây đã được thay bằng thao tác đóng cá + minigame vùng PERFECT.
- Dây câu trắng bán kính 0.03; phao đỏ bán kính 0.3, tăng độ rõ từ camera cao.
- Camera câu cá giữ góc mặt biển xuyên suốt; bỏ camera và môi trường dưới nước, không còn tín hiệu đổi camera.
- Trong FIGHT hiển thị bóng cá voxel tối trên mặt biển, di chuyển theo phao; kích thước phân biệt theo loài.
- Static review: chưa chạy Godot/editor; chờ chủ dự án kiểm tra trên Android. Checklist vẫn giữ [ ].
