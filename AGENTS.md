# AGENTS — OCEAN GAME

Quy định dành cho AI Builder. Kiến trúc module theo ARCHITECTURE.md; ROADMAP.md điều phối tổng, checklist chi tiết ở các roadmap chuyên biệt trong thư mục gốc.

## 1. PROJECT VISION
- **Working title:** OCEAN ODYSSEY (chưa chốt tên chính thức).
- **Genre:** 3D Ocean Fishing / Fish Collection / Boat Upgrade.
- **Platform:** Android, Godot 4.7, mobile-first; màn hình ngang.
- **Core fantasy:** Người chơi sở hữu thuyền câu, khám phá vùng biển, tìm ngư trường, câu cá và săn cá khổng lồ/hiếm. Không khí khám phá đại dương điện ảnh: yên bình ở vùng an toàn, bí ẩn/căng thẳng ở vùng xa hoặc nước sâu.
- **Gameplay focus:** CÂU CÁ là gameplay chính. Hệ thống khác phải hỗ trợ câu cá, khám phá ngư trường, sưu tập cá hoặc nâng cấp thiết bị/thuyền.
- **Exploration:** Nhiều vùng biển, di chuyển tự do trong vùng và mở khóa vùng mới.
- **Boat:** Phương tiện di chuyển và điểm xuất phát, không phải căn cứ sinh tồn.

## 2. CORE FISHING EXPERIENCE
- Một nút hành động lớn bên phải; không joystick trong đấu cá.
- Vòng lặp: thả phao → tín hiệu cá cắn → chạm đóng cá → đấu cá → bắt thành công.
- Đấu cá nhấn giữ/thả cùng nút: giữ tăng lực kéo/giảm HP cá; thả giảm sức căng dây.
- Cá có HP, lực kéo, tốc độ, hành vi vùng vẫy và giới hạn chịu lực dây. Dây quá căng có thể đứt; cá hết HP thì bắt được.
- Camera mặt biển chuyển sang góc/mặt cắt dưới nước khi đấu; chuyển cảnh rõ, không che thông tin điều khiển.
- Mỗi loài cá có hành vi/thông số riêng.

## 3. GAMEPLAY SYSTEMS
1. Câu cá một nút và mini-game nhấn giữ/thả.
2. Cá 3D, AI, hành vi cắn câu/vùng vẫy, độ hiếm.
3. Ngư trường, bản đồ vùng biển, điều kiện cá xuất hiện.
4. Ngày/đêm và thời tiết tác động ngư trường/loài cá.
5. Sổ tay, bộ sưu tập, thành tích, nhiệm vụ câu cá.
6. Bán cá, phần thưởng, mở khóa.
7. Nâng cấp cần, máy, dây, mồi, thuyền để câu cá/khám phá.
8. Âm thanh, VFX, camera tăng cảm giác đại dương điện ảnh.

## 4. ART DIRECTION
- 3D Stud-Voxel / 3D Pixel với ánh sáng, màu sắc, bố cục điện ảnh; tránh quá trẻ con.
- Không dùng asset ngoài không rõ quyền. Ưu tiên BoxMesh, StandardMaterial3D màu phẳng, procedural/VoxelModelBuilder.
- Đại dương rộng, có chiều sâu và thay đổi theo vùng/thời gian/thời tiết.
- Cá, thuyền, dụng cụ, môi trường chung ngôn ngữ tạo hình; ưu tiên tái sử dụng và tối ưu Android.

## 5. OUT OF SCOPE
Không tự thêm: đói/khát/thể lực sinh tồn; thu gom rác/chế tạo để sống; xây bè/căn cứ; combat vũ khí/độc lập; lặn biển thành gameplay chính; multiplayer/tài khoản/online nếu chưa giao rõ. Sinh tồn chỉ là bối cảnh/cảm xúc (biển cô độc, thời tiết dữ dội, nước sâu bí ẩn, cá khổng lồ), không phải hệ thống survival.

## 6. DEVELOPMENT PRINCIPLES
1. Phát triển vertical slice; không xây toàn game một lần.
2. Mỗi task tập trung một module hoặc tính năng nhỏ.
3. Đọc AGENTS.md, ARCHITECTURE.md index, tài liệu kiến trúc liên quan và roadmap chuyên biệt cần thiết.
4. Không đổi thiết kế/thêm tính năng ngoài task.
5. Tuân thủ module ownership; giao tiếp chỉ qua public API, signals, Autoload hạ tầng và ID.
6. Không tạo hệ thống phức tạp khi gameplay chưa cần.
7. Không dùng asset bản quyền không rõ; ưu tiên procedural/voxel tự dựng.
8. Mọi chức năng phải kiểm tra được Android.
9. Không có vòng gameplay chính thứ hai; hệ thống phụ củng cố câu cá.

## 7. MOBILE PERFORMANCE
- Android, touch-first, landscape; UI thích ứng tỷ lệ màn hình/vùng an toàn.
- Nút câu bên phải lớn; nhấn giữ/thả ổn định, phản hồi rõ.
- Không joystick trong đấu cá; điều khiển thuyền đơn giản, không che nút câu.
- Giới hạn cá/vật thể hoạt động; tái sử dụng node khi cần.
- Tránh shader, particle, transparency, ánh sáng đắt đỏ.
- Không cập nhật toàn bộ AI/ngư trường mỗi frame.
- Chỉ xác nhận hiệu năng sau khi đo trên Android thật.

## 8. AI BUILDER WORKFLOW
1. Đọc AGENTS.md và ARCHITECTURE.md index trước.
2. Theo bảng task type trong index, chỉ đọc file kiến trúc liên quan trực tiếp; không đọc toàn bộ nếu không cần.
3. Đọc ROADMAP.md xác định roadmap sở hữu, rồi chỉ đọc roadmap chuyên biệt tương ứng (các roadmap luôn ở thư mục gốc).
4. Xác định module sở hữu và hợp đồng API liên quan.
5. Chỉ sửa module được giao; không truy cập implementation/sửa chéo module.
6. Kiểm tra cú pháp, kiểu, đường dẫn, resource, signal.
7. Báo cáo file tạo/sửa, cách test Android và rủi ro.
Không tuyên bố game chạy tốt nếu chưa test thiết bị thật.

## 9. GIỚI HẠN GDSCRIPT
- Mỗi file .gd tối đa **149 dòng vật lý**, tính cả dòng trống/comment.
- Không tạo/sửa/commit file từ 150 dòng.
- Nếu vượt, tách script theo trách nhiệm trong cùng module; controller chỉ điều phối.
- Không né giới hạn bằng chuỗi/lambda/region/include; mỗi script một trách nhiệm, API typed.
- Trước khi sửa script, kiểm tra số dòng; nếu đã quá giới hạn, tách/refactor trong task riêng.
- Trước commit, đếm mọi file .gd tạo/sửa; mỗi file phải <=149 dòng.

## 10. ROADMAP GOVERNANCE
- `ROADMAP.md` là roadmap gốc; checklist chi tiết ở các roadmap chuyên biệt thư mục gốc: `ROADMAP_FISHING.md`, `ROADMAP_FISH.md`, `ROADMAP_ROD.md`, `ROADMAP_PLAYER.md`, `ROADMAP_COLLECTION.md`, `ROADMAP_MAP.md`, `ROADMAP_WORLD.md`, `ROADMAP_QUESTS.md`, `ROADMAP_EVENTS.md`, `ROADMAP_UI.md`.
- Không tạo roadmap mới nếu chưa được duyệt; ưu tiên đưa task vào roadmap hiện có.
- Mỗi task có đúng một roadmap sở hữu; file khác chỉ ghi chú phụ thuộc, không trùng checklist.
- ROADMAP.md chỉ quản lý thứ tự, phase, roadmap sở hữu và trạng thái tổng hợp.
- Đầu task: đọc ARCHITECTURE.md index, chỉ file kiến trúc cần thiết và roadmap chuyên biệt tương ứng.
- Khi hoàn tất và kiểm tra đạt, đánh dấu [x] ở roadmap chuyên biệt, ghi kết quả/commit, sau đó cập nhật trạng thái tổng hợp trong ROADMAP.md.
- Chỉ đánh dấu hoàn thành khi có bằng chứng kiểm tra; tuân thủ phase trừ khi người dùng duyệt thay đổi.
- Module chỉ giao tiếp qua public API, signals, Autoload hạ tầng, ID; cấm truy cập node tree/script/biến nội bộ module khác.
- Chỉ Autoload dịch vụ cấp ứng dụng; không Autoload mọi module/gameplay.
- Không phụ thuộc vòng tròn. Nếu cần đổi API module khác, dừng và đề xuất hợp đồng/ticket tích hợp riêng.
- Mỗi module duy trì tài liệu trách nhiệm, API, signals, dependency và AGENTS riêng; roadmap chuyên biệt được quản lý ở thư mục gốc.
