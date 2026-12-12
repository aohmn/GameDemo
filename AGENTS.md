# AGENTS — OCEAN ODYSSEY

Quy định cho AI Builder. Kiến trúc và giao tiếp module theo `ARCHITECTURE.md`; roadmap điều phối nội dung phát triển.

## 1. TẦM NHÌN

- **Tên:** OCEAN ODYSSEY. **Thể loại:** 3D Ocean Fishing / Fish Collection / Island Hub.
- **Nền tảng:** Godot 4.8, Android, màn hình ngang, touch-first.
- Người chơi khám phá đại dương và ngư trường, câu cá thường, cá hiếm và cá khổng lồ.
- Căn cứ trung tâm là một hòn đảo tự nhiên giữa đại dương; không còn thiết kế hình dáng tàu thám hiểm.
- Người chơi đi bộ trên địa hình đảo, các lối đi ngoài trời và khu tiện ích.
- Không khí đại dương điện ảnh: yên bình ở vùng an toàn, bí ẩn và căng thẳng ở vùng xa hoặc nước sâu.
- Câu cá là gameplay chính; các hệ thống khác hỗ trợ câu cá, khám phá, sưu tập và nâng cấp.

## 2. CÂU CÁ CỐT LÕI

- Một nút hành động lớn bên phải; không joystick trong đấu cá.
- Vòng lặp: thả phao → cá cắn → đóng cá → đấu cá → bắt thành công.
- Đấu cá dùng thao tác nhấn giữ/thả: giữ tăng lực kéo và giảm HP cá; thả giảm sức căng dây.
- Cá có HP, lực kéo, tốc độ, hành vi vùng vẫy và giới hạn chịu lực dây. Dây quá căng có thể đứt; cá hết HP thì bắt được.
- Khi đấu, camera chuyển từ mặt biển xuống góc/mặt cắt dưới nước; không che điều khiển.
- Mỗi loài cá có hành vi và thông số riêng.

## 3. HỆ THỐNG GAMEPLAY

1. Câu cá một nút và mini-game nhấn giữ/thả.
2. Cá 3D, AI, hành vi cắn câu/vùng vẫy và độ hiếm.
3. Ngư trường, bản đồ vùng biển và điều kiện cá xuất hiện.
4. Ngày/đêm, thời tiết ảnh hưởng ngư trường và loài cá.
5. Sổ tay, bộ sưu tập, thành tích và nhiệm vụ câu cá.
6. Bán cá, phần thưởng và mở khóa.
7. Nâng cấp cần, máy, dây, mồi và các tiện ích/cơ sở trên đảo tàu để hỗ trợ câu cá và khám phá.
8. Âm thanh, VFX và camera tạo cảm giác đại dương điện ảnh.

## 4. HÌNH ẢNH

- Phong cách 3D Stud-Voxel / 3D Pixel, màu sắc và bố cục điện ảnh; tránh quá trẻ con.
- Hòn đảo có địa hình tự nhiên, bờ biển và các khu tiện ích ngoài trời theo phong cách đại dương.
- Không dùng asset ngoài không rõ quyền; ưu tiên hình khối/procedural và tài nguyên tự tạo.
- **Ưu tiên chất lượng hình ảnh trước, tối ưu hiệu năng ở task chuyên biệt sau.** Glow, particles, lights, transparency và shaders được phép khi cải thiện hình ảnh; không tự cấm hoặc hạn chế chúng.

## 5. NGOÀI PHẠM VI

Không tự thêm:
- Đói/khát/thể lực sinh tồn.
- Thu gom tài nguyên để sinh tồn hoặc chế tạo để sống.
- Xây dựng tự do kiểu sandbox hoặc xây căn cứ sinh tồn. Địa hình đảo và các tiện ích được thiết kế/triển khai theo ROADMAP_BASE.
- Cơ chế điều khiển hoặc di chuyển hòn đảo.
- Combat bằng vũ khí hoặc combat độc lập.
- Lặn biển thành gameplay chính.
- Multiplayer/tài khoản/online nếu chưa được giao rõ.

Bắt chai hoặc rương bằng dây câu là nội dung sưu tập thuộc Collection và được phép. Điều này không bao gồm scavenging để sinh tồn. Sinh tồn chỉ là bối cảnh/cảm xúc: biển cô độc, thời tiết dữ dội, nước sâu bí ẩn và cá khổng lồ.

## 6. QUY TẮC BUILDER

- Trước khi sửa, pull/fetch phiên bản mới nhất của `main`.
- Chủ dự án không dùng Godot Editor. Project phải chạy ngay, không cần thao tác Editor: cung cấp đầy đủ `.tscn`, `.tres` và cấu hình trong `project.godot`.
- Điều khiển phải touch-only, phù hợp Android.
- Chỉ sửa đúng phạm vi task. Task trực tiếp từ chủ dự án được ưu tiên hơn thứ tự phase trong roadmap.
- Builder chỉ review bằng cách đọc code/tài nguyên; không chạy game, Godot Editor, binary hoặc tự nhận đã test.
- Chủ dự án tự kiểm tra trên Android. Chỉ đổi checklist thành `[x]` sau khi chủ dự án xác nhận; trước đó giữ `[ ]`.
- Hoàn tất thì commit và push lên `main`; báo cáo các file đã tạo/sửa, thay đổi chính và phần chưa được xác nhận trên Android.
- Dùng roadmap hiện có; không tự tạo roadmap mới nếu chưa được duyệt.

## 7. GIỚI HẠN GDSCRIPT

- Mỗi file `.gd` tối đa **149 dòng vật lý**, tính cả dòng trống và comment.
- Không tạo, sửa hoặc commit file từ 150 dòng trở lên; nếu cần, tách script theo trách nhiệm trong phạm vi task.
- Trước commit, đếm dòng tất cả file `.gd` được tạo/sửa; mỗi file phải <=149.
- **Indentation:** Giữ nguyên kiểu thụt lề của từng file `.gd` hiện có. Các file sau dùng **tabs**: `modules/fishing/presentation/fishing_hud.gd`, `modules/fishing/presentation/fishing_catch_card_factory.gd`, `modules/fishing/presentation/fishing_surface_shadow.gd`, `modules/fishing/api/fishing_session.gd`, `modules/input/presentation/touch_joystick.gd`, `modules/map/presentation/map_world.gd`, `modules/base/presentation/terrain/island_terrain_builder.gd`, `modules/base/presentation/bridge/ocean_map_view.gd`, `modules/base/presentation/bridge/bridge_console.gd`, `modules/base/presentation/player/player_controller.gd`. Tất cả các file `.gd` khác dùng **4 spaces**. Không trộn tabs và spaces trong cùng một file. File `.gd` mới dùng **4 spaces**.
- **File `.uid`:** Mọi file `.gd` đều có file `.gd.uid` tương ứng do editor commit. Không tự tạo file `.uid` cho script mới. Khi xóa, đổi tên hoặc tách script, xóa hoặc di chuyển file `.uid` tương ứng theo; giữ nguyên giá trị `uid` trong header và các dòng `ext_resource` của `.tscn` hiện có.
- **Renderer:** `project.godot` hiện đặt `renderer/rendering_method` là `gl_compatibility`. Không thay đổi cấu hình này.
