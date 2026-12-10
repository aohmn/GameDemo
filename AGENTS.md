# AGENTS — OCEAN ODYSSEY

Quy định dành cho AI Builder. Kiến trúc module và giao tiếp theo `ARCHITECTURE.md`; roadmap tổng và roadmap chuyên biệt điều phối phạm vi phát triển.

## 1. TẦM NHÌN DỰ ÁN

- **Tên tạm:** OCEAN ODYSSEY.
- **Thể loại:** 3D Ocean Fishing / Fish Collection / Boat Upgrade.
- **Nền tảng:** Android, Godot 4.7, màn hình ngang, touch-first.
- **Trải nghiệm:** Sở hữu thuyền câu, khám phá vùng biển và ngư trường, câu cá thường lẫn cá khổng lồ/hiếm. Không khí đại dương điện ảnh: yên bình ở vùng an toàn, bí ẩn và căng thẳng ở vùng xa hoặc nước sâu.
- **Trọng tâm:** Câu cá là gameplay chính. Hệ thống khác hỗ trợ câu cá, khám phá, sưu tập hoặc nâng cấp.
- **Thuyền:** Phương tiện di chuyển và điểm xuất phát, không phải căn cứ sinh tồn.

## 2. TRẢI NGHIỆM CÂU CÁ CỐT LÕI

- Một nút hành động lớn bên phải; không joystick trong đấu cá.
- Vòng lặp: thả phao → cá cắn → đóng cá → đấu cá → bắt thành công.
- Đấu cá nhấn giữ/thả cùng nút: giữ tăng lực kéo và giảm HP cá; thả giảm sức căng dây.
- Cá có HP, lực kéo, tốc độ, hành vi vùng vẫy và giới hạn chịu lực dây. Dây quá căng có thể đứt; cá hết HP thì bắt được.
- Khi đấu, camera mặt biển chuyển sang góc/mặt cắt dưới nước; chuyển cảnh rõ và không che điều khiển.
- Mỗi loài cá có hành vi và thông số riêng.

## 3. HỆ THỐNG GAMEPLAY

1. Câu cá một nút và mini-game nhấn giữ/thả.
2. Cá 3D, AI, hành vi cắn câu/vùng vẫy và độ hiếm.
3. Ngư trường, bản đồ vùng biển và điều kiện cá xuất hiện.
4. Ngày/đêm, thời tiết ảnh hưởng ngư trường và loài cá.
5. Sổ tay, bộ sưu tập, thành tích và nhiệm vụ câu cá.
6. Bán cá, phần thưởng và mở khóa.
7. Nâng cấp cần, máy, dây, mồi và thuyền để câu cá/khám phá.
8. Âm thanh, VFX và camera tăng cảm giác đại dương điện ảnh.

## 4. ĐỊNH HƯỚNG HÌNH ẢNH

- 3D Stud-Voxel / 3D Pixel, ánh sáng, màu sắc và bố cục điện ảnh; tránh phong cách quá trẻ con.
- Không dùng asset ngoài không rõ quyền; ưu tiên BoxMesh, StandardMaterial3D màu phẳng và procedural/VoxelModelBuilder.
- Đại dương có chiều sâu, thay đổi theo vùng, thời gian và thời tiết.
- Chất lượng hình ảnh được ưu tiên trước; tối ưu hiệu năng thực hiện ở các task chuyên biệt sau.
- Glow, particles, lights, transparency và shaders đều được phép dùng khi giúp hình ảnh tốt hơn. Không tự loại bỏ chúng chỉ vì lo ngại hiệu năng.

## 5. NGOÀI PHẠM VI

Không tự thêm:
- Đói/khát/thể lực sinh tồn.
- Thu gom tài nguyên để sinh tồn, chế tạo để sống.
- Xây bè/căn cứ.
- Combat bằng vũ khí hoặc combat độc lập.
- Lặn biển thành gameplay chính.
- Multiplayer/tài khoản/online nếu chưa được giao rõ.

Bắt chai hoặc rương bằng dây câu là nội dung sưu tập, được phép và thuộc hệ thống Collection. Điều này không mở rộng thành scavenging để sinh tồn. Sinh tồn chỉ là bối cảnh/cảm xúc: biển cô độc, thời tiết dữ dội, nước sâu bí ẩn và cá khổng lồ.

## 6. QUY TRÌNH BUILDER VÀ NGHIỆM THU

- Trước khi sửa, luôn pull/fetch trạng thái mới nhất của nhánh `main`; không làm trên dữ liệu cũ.
- Chủ dự án không sử dụng Godot Editor. Project phải chạy được ngay khi mở/chạy: cung cấp đầy đủ nội dung `.tscn`, `.tres` và cấu hình cần thiết trong `project.godot`; không để chủ dự án phải thao tác bổ sung trong Editor.
- Thiết kế touch-first cho Android; không phụ thuộc chuột hoặc bàn phím.
- Chỉ sửa đúng phạm vi task được giao. Task trực tiếp từ chủ dự án được ưu tiên hơn thứ tự phase trong roadmap.
- Builder tự review bằng cách đọc code và tài nguyên. Không chạy game, Godot Editor, binary hoặc tự nhận đã test runtime.
- Chủ dự án là người chạy và kiểm tra trên Android. Chỉ đánh dấu `[x]` khi chủ dự án xác nhận task hoạt động đạt yêu cầu; trước đó giữ `[ ]`.
- Khi hoàn tất, commit và push lên `main`; báo cáo ngắn gọn các file đã tạo/sửa và nội dung thay đổi. Nêu rõ phần nào chưa được chủ dự án xác nhận trên Android.
- Roadmap chuyên biệt ghi checklist chi tiết; `ROADMAP.md` điều phối tổng. Không tự tạo roadmap mới nếu chưa được duyệt.

## 7. GIỚI HẠN GDSCRIPT

- Mỗi file `.gd` tối đa **149 dòng vật lý**, tính cả dòng trống và comment.
- Không tạo, sửa hoặc commit file từ 150 dòng trở lên.
- Nếu cần vượt giới hạn, tách script theo trách nhiệm trong cùng phạm vi task.
- Trước khi commit, đếm số dòng mọi file `.gd` được tạo/sửa; tất cả phải <=149.
