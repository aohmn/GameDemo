# ROADMAP_UI — GIAO DIỆN

Phạm vi: HUD, popup, menu, hướng dẫn, âm thanh, polish.
Nguyên tắc: UI chỉ gọi public API và nghe signal, không chứa luật gameplay.

## Luật chung
- Màn ngang 1280x720, neo theo góc, lề 24 px cộng vùng an toàn.
- Nút nhỏ nhất 88 px. Nền panel xanh đậm, chữ trắng, nút câu màu cam.
- Nút Back Android: đóng panel đang mở; ở HUD thì mở tạm dừng.

## HUD đi thuyền
- Dưới trái: joystick 200 px.
- Dưới phải: nút hành động 180 px, chữ đổi theo trạng thái (Thả câu, Giật, Giữ để kéo).
- Trên trái: xu, ngày/đêm.
- Trên phải: bản đồ nhỏ 200x140, chạm để mở bản đồ lớn.
- Dưới bản đồ nhỏ, xếp dọc: Sổ tay, Kho cá, Nhiệm vụ.

## HUD đấu cá
- Ẩn joystick, bản đồ nhỏ, 3 nút menu.
- Thanh căng dây dọc cạnh nút câu: xanh, vàng, đỏ. Đỏ thì rung nhẹ.
- Thanh HP cá ở giữa phía trên.

## Popup bắt được cá
- Tên, cỡ, độ hiếm, giá, nhãn "MỚI" nếu bắt lần đầu. Một nút "Tiếp tục".

## Checklist
- [ ] UI-01. Khung HUD, neo góc, vùng an toàn, nút hành động.
- [ ] UI-02. HUD đấu cá.
- [ ] UI-03. Popup bắt được cá và báo sổng cá.
- [ ] UI-04. Kho cá.
- [ ] UI-05. Sổ tay cá, loài chưa bắt hiện bóng đen.
- [ ] UI-06. Cửa hàng và bán cá ở Bến Cảng.
- [ ] UI-07. Nút mở bản đồ nhỏ/lớn (nội dung bản đồ thuộc MAP-05).
- [ ] UI-08. Nhiệm vụ và thông báo sự kiện.
- [ ] UI-09. Tạm dừng, cài đặt âm lượng, nút Back.
- [ ] UI-10. Hướng dẫn người mới: 3 bước thả, giật, kéo.
- [ ] UI-11. Âm thanh thả câu, cá cắn, đấu cá, bắt cá.
- [ ] UI-12. Hiệu ứng và chuyển camera trên/dưới nước.
- [ ] UI-13. Cấu hình export Android.


## Nhật ký

- Đã dựng HUD tối thiểu cho vòng lặp đầu tiên: nút hành động 180 px, thanh HP/căng dây, cảnh báo và popup kết quả; chờ chủ dự án xác nhận Android. Checklist vẫn giữ [ ].
- Thiết kế lại HUD đấu cá: dấu "!" bám phao, thanh tension ngang 60% với vùng 40–75, thanh tiến độ khoảng cách, nút giữ tròn 160 px và rung/cảnh báo khi gần đứt dây. Popup bắt cá dùng FishAPI để dựng voxel fish xoay trong SubViewport, glow cyan, độ hiếm, 1–5 sao và cân nặng theo công thức yêu cầu; chờ chủ dự án kiểm tra Android. Checklist giữ [ ].
