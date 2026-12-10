# AGENTS — OCEAN GAME

Tài liệu hướng dẫn dành cho AI Builder khi làm việc trên dự án. ROADMAP.md là bản chính thức, chỉ tóm tắt các phase/mốc đã hoàn thành và trạng thái tổng. ROADMAP_BUILD.md là tài liệu làm việc chi tiết, dùng để phân rã task, cập nhật checkbox và ghi chú kỹ thuật.

## 0. LUÔN ĐỌC GAMEDEMO/SKILL.md

## 1. PROJECT VISION

- **Working title:** OCEAN ODYSSEY (chưa chốt tên chính thức).
- **Genre:** 3D Stud-Voxel Fishing / Fish Collection / Boat Management.
- **Platform:** Android, Godot 4.7, mobile-first.
- **Core fantasy:** Người chơi làm chủ một chiếc thuyền cá nhân, khám phá các ngư trường, câu và đấu cá, sưu tập sinh vật, nâng cấp thuyền và mở rộng hành trình trên đại dương.
- **Base:** Chiếc thuyền là căn cứ di động và trung tâm mọi hoạt động; không còn phát triển căn cứ trên đảo làm trung tâm chính.

**Art direction:**
- Giữ phong cách 3D Stud-Voxel / 3D Pixel không dùng ảnh: dựng mô hình bằng `BoxMesh`, `StandardMaterial3D` màu phẳng và `VoxelModelBuilder`.
- Thuyền, cá, dụng cụ và môi trường dùng chung ngôn ngữ tạo hình.
- Ưu tiên mô hình, vật liệu và hoạt ảnh tái sử dụng; tối ưu Android.

## 5. DEVELOPMENT PRINCIPLES

1. Phát triển theo vertical slice có thể chơi được; không xây toàn bộ game trong một lần.
2. Mỗi task chỉ tập trung một module hoặc tính năng nhỏ.
3. Trước khi sửa code, đọc `AGENTS.md`, `ROADMAP.md`, `ROADMAP_BUILD.md` và tài liệu module liên quan.
4. Không tự ý thay đổi thiết kế hoặc tạo tính năng ngoài phạm vi task.
5. Ưu tiên API rõ ràng, module độc lập và dữ liệu `.tres` có thể mở rộng.
6. Không tạo hệ thống phức tạp khi gameplay chưa cần đến.
7. Không dùng asset có bản quyền không rõ ràng; ưu tiên asset procedural và model voxel tự dựng.
8. Mọi chức năng phải kiểm tra được trên Android.
9. Không duy trì song song hai vòng lặp gameplay chính. Câu cá là gameplay trung tâm; hệ thống lặn cũ chỉ được giữ làm legacy hoặc tái sử dụng có chủ đích.

## 6. MOBILE PERFORMANCE RULES

- Android là nền tảng ưu tiên; touch-first, không phụ thuộc chuột/bàn phím.
- UI có vùng chạm lớn, joystick và thao tác một tay khi phù hợp.
- Giới hạn số cá và vật thể hoạt động đồng thời; tái sử dụng node khi cần.
- Tránh shader, particle, transparency và ánh sáng đắt đỏ.
- Không xử lý AI hoặc cập nhật toàn bộ ngư trường mỗi frame.
- Chỉ xác nhận hiệu năng sau khi đo trên thiết bị Android thật.

## 7. AI BUILDER WORKFLOW

Mỗi task phải:
1. Đọc `AGENTS.md`, `ROADMAP.md` và tài liệu module liên quan.
2. Xác định module sở hữu chức năng và kiểm tra public API hiện có.
3. Chỉ sửa phần được giao; không tự ý sửa chéo module.
4. Tự kiểm tra cú pháp, kiểu dữ liệu, đường dẫn, resource và kết nối signal.
5. Báo cáo file đã tạo/sửa, cách kiểm tra trên Android và rủi ro còn tồn tại.

Không tự tuyên bố game chạy tốt nếu chưa được kiểm tra trên thiết bị thật.



## 9. GIỚI HẠN KÍCH THƯỚC CODE — BẮT BUỘC
- Mỗi file script GDScript `.gd` tối đa **149 dòng vật lý**; tính cả dòng trống và comment.
- Không được tạo, sửa hoặc commit file `.gd` có từ 150 dòng trở lên.
- Nếu tính năng vượt giới hạn, phải tách thành nhiều script nhỏ theo trách nhiệm trong cùng module; controller chỉ điều phối, helper xử lý từng phần.
- Trước khi sửa một script có sẵn, kiểm tra số dòng. Nếu đã vượt giới hạn, tách/refactor trong task riêng trước khi thêm chức năng.
- Không né giới hạn bằng cách dồn code vào chuỗi, lambda dài, region hoặc file include. Mỗi script phải có một trách nhiệm rõ ràng và API typed.
- Scene `.tscn`, Resource `.tres` và tài liệu không tính là file code GDScript; vẫn phải giữ cấu trúc gọn và dễ kiểm tra.
- Checklist bắt buộc trước commit: đếm dòng tất cả file `.gd` được tạo/sửa; xác nhận từng file <=149 dòng. Nếu vượt, task chưa hoàn tất.

## 10. ROADMAP GOVERNANCE
- ROADMAP_BUILD.md là **roadmap làm việc hiện tại**, chỉ chứa phase đang triển khai/chuẩn bị triển khai và các task tương lai còn hiệu lực. Khi chuyển sang phase mới, xóa toàn bộ phase cũ đã kết thúc khỏi ROADMAP_BUILD.md; không dùng file này làm lịch sử.
- ROADMAP.md là **sổ ghi nhận công việc đã làm**, chỉ cập nhật các kết quả/task/phase đã hoàn thành hoặc phần hoàn thành được xác nhận. Không đưa checklist công việc tương lai hoặc task chưa làm vào đây.
- Quy trình: lập và chia nhỏ công việc trong ROADMAP_BUILD.md → thực hiện → đánh dấu hoàn thành, ghi kết quả ngắn gọn vào ROADMAP.md → dọn phase đã kết thúc khỏi ROADMAP_BUILD.md khi chuyển phase.
- Không đánh dấu một phase lớn hoàn tất chỉ vì một module con đã xong; chỉ ghi đúng phần đã hoàn thành và giữ trạng thái chưa hoàn thành ở roadmap làm việc hiện tại.
