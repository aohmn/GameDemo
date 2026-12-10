# AGENTS — OCEAN GAME

Tài liệu quy định dành cho AI Builder. Dự án dùng kiến trúc module độc lập theo ARCHITECTURE.md; ROADMAP.md là roadmap gốc điều phối, checklist chi tiết nằm trong roadmap chuyên biệt.

## 0. LUÔN ĐỌC GAMEDEMO/SKILL.md

## 1. PROJECT VISION

- **Working title:** OCEAN ODYSSEY (chưa chốt tên chính thức).
- **Genre:** 3D Ocean Fishing / Fish Collection / Boat Upgrade.
- **Platform:** Android, Godot 4.7, mobile-first.
- **Orientation:** Landscape (màn hình ngang).
- **Core fantasy:** Người chơi sở hữu một chiếc thuyền câu cá, tự do khám phá các vùng biển rộng lớn, tìm ngư trường, câu cá và săn những loài cá khổng lồ/hiếm. Trải nghiệm có không khí như phim khám phá đại dương: yên bình và thư giãn ở vùng biển an toàn, bí ẩn và căng thẳng khi đi xa hoặc xuống vùng nước sâu.
- **Gameplay focus:** CÂU CÁ là gameplay chính và trọng tâm duy nhất. Mọi hệ thống khác phải trực tiếp hỗ trợ việc câu cá, khám phá ngư trường, sưu tập cá hoặc nâng cấp thiết bị câu/thuyền.
- **Exploration:** Thế giới chia thành nhiều vùng biển; người chơi tự do di chuyển trong vùng và mở khóa vùng mới theo tiến trình.
- **Boat role:** Thuyền là phương tiện di chuyển và điểm xuất phát cho các chuyến câu cá; không phải căn cứ sinh tồn cần xây dựng.

## 2. CORE FISHING EXPERIENCE

- Điều khiển câu cá bằng **một nút hành động lớn ở phía bên phải màn hình**; không dùng joystick để điều khiển quá trình đấu cá.
- Nhịp câu cơ bản: thả phao → quan sát tín hiệu cá cắn → chạm đúng lúc để đóng cá → đấu cá → thu cá thành công.
- Đấu cá dùng thao tác **nhấn giữ và thả** trên cùng nút: giữ để tăng lực kéo/giảm HP cá; thả để giảm sức căng dây.
- Cá có HP, lực kéo, tốc độ, hành vi vùng vẫy và giới hạn chịu lực dây. Dây quá căng có thể đứt; cá hết HP thì được bắt.
- Camera có góc nhìn trên mặt biển và chuyển sang góc nhìn/mặt cắt dưới nước khi cần thể hiện cá đang chiến đấu. Chuyển cảnh phải rõ ràng, không làm mất thông tin điều khiển.
- Mỗi loài cá cần có hành vi và thông số riêng để tạo khác biệt khi câu.

## 3. GAMEPLAY SYSTEMS

Các hệ thống được phép phát triển vì chúng phục vụ trực tiếp game câu cá:

1. Câu cá một nút và mini-game đấu cá nhấn giữ/thả.
2. Cá 3D, AI bơi, hành vi cắn câu/vùng vẫy và phân cấp độ hiếm.
3. Ngư trường, bản đồ vùng biển, điều kiện xuất hiện cá.
4. Chu kỳ ngày/đêm và thời tiết ảnh hưởng đến ngư trường, loài cá và trải nghiệm câu.
5. Sổ tay/bộ sưu tập sinh vật biển, thành tích và nhiệm vụ câu cá.
6. Bán cá/phần thưởng và tiến trình mở khóa.
7. Nâng cấp cần câu, máy câu, dây câu, mồi và thuyền để mở rộng khả năng câu cá/khám phá.
8. Âm thanh, hiệu ứng và camera nhằm tăng cảm giác đại dương điện ảnh.

## 4. ART DIRECTION

- Phong cách **3D Stud-Voxel / 3D Pixel**, nhưng ánh sáng, màu sắc, bố cục và không khí phải có chất điện ảnh; tránh cảm giác đồ chơi quá trẻ con.
- Không phụ thuộc ảnh/asset bên ngoài chưa rõ quyền sử dụng. Ưu tiên dựng model bằng BoxMesh, StandardMaterial3D màu phẳng và công cụ procedural/VoxelModelBuilder sẵn có.
- Đại dương cần tạo cảm giác rộng, có chiều sâu và thay đổi theo vùng biển, thời gian, thời tiết.
- Cá, thuyền, dụng cụ và môi trường dùng chung ngôn ngữ tạo hình.
- Ưu tiên model, vật liệu và hoạt ảnh tái sử dụng; tối ưu Android.

## 5. OUT OF SCOPE — KHÔNG TỰ Ý THÊM

Đây là game chuyên câu cá, không phải game sinh tồn đại dương. Không tự ý xây dựng các vòng lặp sau:
- Thanh đói, khát, thể lực sinh tồn hoặc chết vì thiếu thức ăn/nước.
- Thu gom rác để sống sót, chế tạo vật dụng sinh tồn.
- Xây bè, xây căn cứ, mở rộng sàn bè hoặc quản lý căn cứ.
- Chiến đấu bằng vũ khí, săn quái kiểu action hoặc hệ thống combat độc lập.
- Lặn biển thành gameplay chính độc lập.
- Multiplayer, tài khoản hoặc tính năng online nếu chưa được giao rõ.

Không khí sinh tồn chỉ là **định hướng bối cảnh và cảm xúc**: biển khơi cô độc, thời tiết dữ dội, vùng nước sâu bí ẩn và sinh vật khổng lồ. Không biến nó thành hệ thống survival.

## 6. DEVELOPMENT PRINCIPLES

1. Phát triển theo vertical slice có thể chơi được; không xây toàn bộ game trong một lần.
2. Mỗi task chỉ tập trung một module hoặc tính năng nhỏ.
3. Trước khi sửa code, đọc AGENTS.md, ROADMAP.md và tài liệu module liên quan.
4. Không tự ý thay đổi thiết kế hoặc tạo tính năng ngoài phạm vi task.
5. Bắt buộc tuân thủ ARCHITECTURE.md: module tự sở hữu logic/dữ liệu/API; giao tiếp liên module chỉ qua public API, signals, Autoload hạ tầng và ID.
6. Không tạo hệ thống phức tạp khi gameplay chưa cần đến.
7. Không dùng asset có bản quyền không rõ ràng; ưu tiên asset procedural và model voxel tự dựng.
8. Mọi chức năng phải kiểm tra được trên Android.
9. Không duy trì song song hai vòng lặp gameplay chính. Câu cá là vòng lặp gameplay duy nhất; các hệ thống phụ phải củng cố vòng lặp này.

## 7. MOBILE PERFORMANCE RULES

- Android là nền tảng ưu tiên; touch-first, không phụ thuộc chuột/bàn phím.
- Thiết kế cho màn hình ngang; UI phải thích ứng nhiều tỷ lệ màn hình và vùng an toàn.
- Nút câu cá bên phải phải lớn, dễ chạm; thao tác nhấn giữ/thả phải ổn định và phản hồi rõ.
- Không yêu cầu joystick trong mini-game đấu cá. Điều khiển thuyền/di chuyển ngư trường phải được thiết kế riêng, đơn giản và không che nút câu.
- Giới hạn số cá và vật thể hoạt động đồng thời; tái sử dụng node khi cần.
- Tránh shader, particle, transparency và ánh sáng đắt đỏ.
- Không xử lý AI hoặc cập nhật toàn bộ ngư trường mỗi frame.
- Chỉ xác nhận hiệu năng sau khi đo trên thiết bị Android thật.

## 8. AI BUILDER WORKFLOW

Mỗi task phải:
1. Đọc AGENTS.md, ROADMAP.md và tài liệu module liên quan.
2. Xác định module sở hữu chức năng và kiểm tra public API/hợp đồng trong ARCHITECTURE.md.
3. Chỉ sửa module được giao; không truy cập implementation hoặc sửa chéo module.
4. Tự kiểm tra cú pháp, kiểu dữ liệu, đường dẫn, resource và kết nối signal.
5. Báo cáo file đã tạo/sửa, cách kiểm tra trên Android và rủi ro còn tồn tại.

Không tự tuyên bố game chạy tốt nếu chưa được kiểm tra trên thiết bị thật.

## 9. GIỚI HẠN KÍCH THƯỚC CODE — BẮT BUỘC

- Mỗi file script GDScript .gd tối đa **149 dòng vật lý**; tính cả dòng trống và comment.
- Không được tạo, sửa hoặc commit file .gd có từ 150 dòng trở lên.
- Nếu tính năng vượt giới hạn, phải tách thành nhiều script nhỏ theo trách nhiệm trong cùng module; controller chỉ điều phối, helper xử lý từng phần.
- Trước khi sửa một script có sẵn, kiểm tra số dòng. Nếu đã vượt giới hạn, tách/refactor trong task riêng trước khi thêm chức năng.
- Không né giới hạn bằng cách dồn code vào chuỗi, lambda dài, region hoặc file include. Mỗi script phải có một trách nhiệm rõ ràng và API typed.
- Scene .tscn, Resource .tres và tài liệu không tính là file code GDScript; vẫn phải giữ cấu trúc gọn và dễ kiểm tra.
- Checklist bắt buộc trước commit: đếm dòng tất cả file .gd được tạo/sửa; xác nhận từng file <=149 dòng. Nếu vượt, task chưa hoàn tất.

## 10. ROADMAP GOVERNANCE

- `ROADMAP.md` là roadmap gốc điều phối; checklist chi tiết nằm trong roadmap chuyên biệt. Kiến trúc module bắt buộc theo `ARCHITECTURE.md`.
- Checklist chi tiết được chia theo hệ thống trong các file chuyên biệt: `ROADMAP_FISHING.md`, `ROADMAP_FISH.md`, `ROADMAP_ROD.md`, `ROADMAP_PLAYER.md`, `ROADMAP_COLLECTION.md`, `ROADMAP_MAP.md`, `ROADMAP_WORLD.md`, `ROADMAP_QUESTS.md`, `ROADMAP_EVENTS.md`, `ROADMAP_UI.md`.
- Không tạo roadmap mới nếu chưa được người dùng duyệt. Khi cần hệ thống mới, trước tiên xác định có thể đưa vào roadmap hiện có hay không.
- Mỗi task chi tiết chỉ được có một roadmap sở hữu; file khác chỉ ghi chú phụ thuộc/phối hợp, không tạo checklist trùng.
- `ROADMAP.md` chỉ quản lý thứ tự ưu tiên, phase, roadmap sở hữu và trạng thái tổng hợp. Không chép checklist chi tiết từ roadmap con.
- Khi bắt đầu task, đọc `AGENTS.md`, `ARCHITECTURE.md`, `ROADMAP.md`, roadmap chuyên biệt và `AGENTS.md` của module sở hữu trước khi sửa code.
- Khi task hoàn tất và đã kiểm tra, đánh dấu `[x]` trong roadmap chuyên biệt, ghi kết quả/commit; tiếp đó cập nhật trạng thái tổng hợp trong `ROADMAP.md`.
- Chỉ đánh dấu hoàn thành khi có kết quả kiểm tra xác nhận. Không đánh dấu hoàn thành chỉ vì code đã được viết.
- Tuân thủ thứ tự phase trong `ROADMAP.md`, trừ khi người dùng duyệt thay đổi thứ tự hoặc ưu tiên.
- Module chỉ được giao tiếp qua public API, signals, Autoload hạ tầng và ID; cấm truy cập node tree/script/biến nội bộ module khác.
- Không tạo Autoload cho mọi module. Chỉ Autoload dịch vụ cấp ứng dụng; gameplay logic và dữ liệu thuộc module sở hữu.
- Không tạo phụ thuộc vòng tròn. Nếu cần thay đổi API module khác, dừng và đề xuất hợp đồng/ticket tích hợp riêng.
- Mỗi module phải duy trì tài liệu trách nhiệm, public API, signals, dependency và roadmap riêng theo ARCHITECTURE.md.
