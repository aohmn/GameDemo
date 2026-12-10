# ROADMAP — OCEAN ODYSSEY

Đây là roadmap phát triển duy nhất của dự án. Mọi phase, hạng mục và checklist đều được quản lý tại đây; không tạo ROADMAP_BUILD.md hoặc roadmap phụ.

**Quy tắc thực hiện**
- Làm lần lượt theo thứ tự phase và task; mỗi task là một lát cắt nhỏ, có thể kiểm tra trên Android.
- Chỉ đánh dấu `[x]` khi đã triển khai và có kết quả kiểm tra xác nhận. Không đánh dấu hoàn thành chỉ dựa trên việc viết code.
- Mỗi lần làm chỉ xử lý một task hoặc một lát cắt đủ nhỏ; không yêu cầu AI Builder xây toàn bộ phase cùng lúc.
- Khi task hoàn tất, cập nhật checklist và ghi ngắn gọn kết quả/commit ngay dưới task.
- Nếu phát sinh task mới, bổ sung vào phase phù hợp trước khi triển khai.
- Tuân thủ AGENTS.md: câu cá là gameplay chính; Android landscape; Godot 4.7; mỗi file GDScript tối đa 149 dòng.

---

## PHASE 1 — Câu cá cốt lõi

**Mục tiêu:** Tạo vòng lặp câu cá hoàn chỉnh, chơi được từ thả câu đến bắt cá.

- [ ] 1.1. Xác định trạng thái và luồng chuyển đổi của một lượt câu.
- [ ] 1.2. Xây thao tác thả phao bằng nút cảm ứng.
- [ ] 1.3. Tạo tín hiệu cá cắn câu dễ nhận biết bằng hình ảnh và âm thanh.
- [ ] 1.4. Xây thao tác chạm đúng thời điểm để đóng cá.
- [ ] 1.5. Xây đấu cá bằng nhấn giữ/thả trên một nút hành động.
- [ ] 1.6. Tạo HP cá, lực kéo và độ căng dây; dây có thể đứt khi quá tải.
- [ ] 1.7. Hoàn thiện kết quả bắt thành công/thất bại và nút câu lượt tiếp theo.
- [ ] 1.8. Hoàn thiện HUD tối thiểu cho lượt câu trên màn hình ngang.
- [ ] 1.9. Kiểm tra toàn bộ vòng lặp trên Android và sửa lỗi điều khiển.

**Điều kiện hoàn tất:** Người chơi có thể liên tục thả câu, đóng cá, đấu cá, bắt cá hoặc thất bại và bắt đầu lượt mới mà không cần thao tác ngoài game.

## PHASE 2 — Hành vi và AI cá

**Mục tiêu:** Làm cho từng loài cá có hành vi khác biệt và tạo cảm giác đấu cá có sức sống.

- [ ] 2.1. Chuẩn hóa dữ liệu cá: ID, tên, kích thước, độ hiếm và chỉ số cơ bản.
- [ ] 2.2. Xây bộ điều khiển AI cá theo trạng thái.
- [ ] 2.3. Tạo các kiểu di chuyển cơ bản: bơi ngang, lao đi, đổi hướng và vùng vẫy.
- [ ] 2.4. Liên kết hành vi cá với HP, lực kéo và độ căng dây.
- [ ] 2.5. Tạo khác biệt hành vi giữa nhóm cá nhỏ, cá khỏe và cá nhanh.
- [ ] 2.6. Tạo dữ liệu cấu hình riêng cho từng loài bằng Resource.
- [ ] 2.7. Hiển thị cá đang đấu trong góc nhìn/mặt cắt dưới nước.
- [ ] 2.8. Đồng bộ vị trí cá, phao/móc câu và camera trong trận đấu.
- [ ] 2.9. Kiểm tra nhiều lượt đấu liên tiếp, nhiều kích thước và hành vi cá.

**Điều kiện hoàn tất:** Ít nhất một nhóm loài cá có thông số và hành vi khác nhau rõ ràng; AI không làm sai trạng thái thắng/thua của lượt câu.

## PHASE 3 — Hệ thống thiết bị câu cá

**Mục tiêu:** Tạo chiều sâu lựa chọn trang bị, ảnh hưởng trực tiếp đến khả năng câu cá.

- [ ] 3.1. Chuẩn hóa dữ liệu cần câu, máy câu, dây câu và mồi.
- [ ] 3.2. Xây chỉ số và giới hạn của từng loại thiết bị.
- [ ] 3.3. Áp dụng chỉ số cần câu vào khả năng kiểm soát cá.
- [ ] 3.4. Áp dụng máy câu vào lực kéo và khả năng xử lý cá.
- [ ] 3.5. Áp dụng dây câu vào giới hạn chịu tải và nguy cơ đứt dây.
- [ ] 3.6. Xây tác động của mồi đến nhóm cá có thể thu hút.
- [ ] 3.7. Tạo giao diện xem và so sánh thiết bị.
- [ ] 3.8. Xây trang bị/tháo trang bị và lưu lựa chọn hiện tại.
- [ ] 3.9. Kiểm tra cân bằng thiết bị với các nhóm cá ở Phase 2.

**Điều kiện hoàn tất:** Thay đổi trang bị tạo khác biệt đo được trong trải nghiệm câu; người chơi xem và thay trang bị được trên điện thoại.

## PHASE 4 — Kinh tế và tiến trình người chơi

**Mục tiêu:** Tạo phần thưởng và mục tiêu phát triển lâu dài từ hoạt động câu cá.

- [ ] 4.1. Xây dữ liệu ví tiền và đơn vị tiền tệ trong game.
- [ ] 4.2. Tạo kết quả thưởng sau mỗi lượt câu.
- [ ] 4.3. Xây chức năng bán cá và tính giá theo loài/kích thước/độ hiếm.
- [ ] 4.4. Xây cửa hàng thiết bị cơ bản.
- [ ] 4.5. Xây mua thiết bị và kiểm tra điều kiện tiền.
- [ ] 4.6. Xây cấp độ/ngưỡng tiến trình người chơi dựa trên hoạt động câu.
- [ ] 4.7. Xây lưu và tải dữ liệu tiến trình bằng `user://`.
- [ ] 4.8. Xử lý dữ liệu lưu có phiên bản và giá trị mặc định an toàn.
- [ ] 4.9. Kiểm tra đóng/mở game và xác nhận tiến trình không bị mất.

**Điều kiện hoàn tất:** Người chơi nhận thưởng, bán cá, mua thiết bị và tiếp tục tiến trình sau khi khởi động lại game.

## PHASE 5 — Sổ tay cá và bộ sưu tập

**Mục tiêu:** Tạo mục tiêu sưu tập và khuyến khích người chơi khám phá nhiều loài cá.

- [ ] 5.1. Xây dữ liệu khám phá/đã bắt theo ID loài cá.
- [ ] 5.2. Ghi nhận loài cá lần đầu được bắt.
- [ ] 5.3. Xây giao diện sổ tay cá với trạng thái đã biết/chưa biết.
- [ ] 5.4. Hiển thị thông tin loài, độ hiếm và kỷ lục kích thước.
- [ ] 5.5. Lưu số lần bắt và kích thước lớn nhất của từng loài.
- [ ] 5.6. Xây bộ sưu tập theo nhóm hoặc vùng biển.
- [ ] 5.7. Tạo phần thưởng mốc sưu tập.
- [ ] 5.8. Kiểm tra dữ liệu sưu tập sau khi lưu và tải lại.

**Điều kiện hoàn tất:** Người chơi tra cứu được loài đã gặp, theo dõi tiến độ sưu tập và nhận biết mục tiêu còn thiếu.

## PHASE 6 — Ngư trường và khám phá đại dương

**Mục tiêu:** Mở rộng trải nghiệm ra nhiều vùng biển, mỗi vùng có bản sắc và nhóm cá riêng.

- [ ] 6.1. Thiết kế cấu trúc dữ liệu vùng biển và ngư trường.
- [ ] 6.2. Xây màn hình bản đồ vùng biển.
- [ ] 6.3. Xây điều khiển thuyền đơn giản, phù hợp màn hình cảm ứng ngang.
- [ ] 6.4. Tạo một vùng biển đầu tiên có thể di chuyển và câu cá.
- [ ] 6.5. Liên kết bảng xuất hiện cá với từng ngư trường.
- [ ] 6.6. Tạo điểm câu có điều kiện loài cá và độ sâu riêng.
- [ ] 6.7. Xây điều kiện mở khóa vùng biển mới theo tiến trình.
- [ ] 6.8. Tạo thêm các vùng biển với chủ đề hình ảnh và nhóm cá riêng.
- [ ] 6.9. Tối ưu số lượng vật thể và phạm vi mô phỏng trên Android.
- [ ] 6.10. Kiểm tra di chuyển, chọn điểm câu và chuyển vùng.

**Điều kiện hoàn tất:** Người chơi di chuyển thuyền, chọn ngư trường, gặp nhóm cá phù hợp và mở khóa vùng mới theo tiến trình.

## PHASE 7 — Chu kỳ thời gian và hệ thống thời tiết

**Mục tiêu:** Tạo biến đổi môi trường có ảnh hưởng hợp lý đến hoạt động câu cá.

- [ ] 7.1. Xây hệ thống thời gian ngày/đêm.
- [ ] 7.2. Thể hiện thay đổi ánh sáng và màu môi trường theo thời gian.
- [ ] 7.3. Xây dữ liệu các trạng thái thời tiết.
- [ ] 7.4. Thể hiện thời tiết bằng hiệu ứng nhẹ, phù hợp hiệu năng Android.
- [ ] 7.5. Liên kết thời gian với điều kiện xuất hiện của một số loài cá.
- [ ] 7.6. Liên kết thời tiết với điều kiện xuất hiện của một số loài cá.
- [ ] 7.7. Hiển thị thông tin thời gian và thời tiết trong HUD/bản đồ.
- [ ] 7.8. Kiểm tra chuyển đổi môi trường và tính nhất quán của bảng cá.

**Điều kiện hoàn tất:** Thời gian và thời tiết thay đổi được diện mạo đại dương, đồng thời tác động có chủ đích đến cơ hội câu cá.

## PHASE 8 — Nhiệm vụ và thử thách câu cá

**Mục tiêu:** Cung cấp mục tiêu ngắn hạn để người chơi có lý do tiếp tục mỗi chuyến câu.

- [ ] 8.1. Xây cấu trúc dữ liệu nhiệm vụ.
- [ ] 8.2. Xây bộ theo dõi tiến độ nhiệm vụ qua sự kiện gameplay.
- [ ] 8.3. Tạo nhiệm vụ bắt loài cá cụ thể.
- [ ] 8.4. Tạo nhiệm vụ đạt kích thước hoặc số lượng cá.
- [ ] 8.5. Tạo nhiệm vụ tại ngư trường/vùng biển cụ thể.
- [ ] 8.6. Xây giao diện danh sách và chi tiết nhiệm vụ.
- [ ] 8.7. Xây nhận thưởng và trạng thái hoàn thành.
- [ ] 8.8. Lưu tiến trình nhiệm vụ.
- [ ] 8.9. Kiểm tra nhiệm vụ không bị cộng tiến độ trùng hoặc nhận thưởng nhiều lần.

**Điều kiện hoàn tất:** Nhiệm vụ theo dõi chính xác hành động câu cá, có mục tiêu rõ và phần thưởng được trao đúng một lần.

## PHASE 9 — Cá hiếm, cá huyền thoại và sự kiện đặc biệt

**Mục tiêu:** Tạo các mục tiêu săn tìm nổi bật, tăng cảm giác khám phá và thành tựu.

- [ ] 9.1. Chuẩn hóa cấp độ hiếm và quy tắc xuất hiện cá.
- [ ] 9.2. Tạo nhóm cá hiếm có điều kiện xuất hiện riêng.
- [ ] 9.3. Thiết kế cá kích thước lớn với chỉ số và hành vi đấu riêng.
- [ ] 9.4. Tạo cá huyền thoại gắn với ngư trường/điều kiện đặc biệt.
- [ ] 9.5. Tạo thông báo và hiệu ứng nhận biết khi gặp cá đặc biệt.
- [ ] 9.6. Tạo bản ghi thành tích cho cá hiếm/cá huyền thoại.
- [ ] 9.7. Xây sự kiện câu cá giới hạn theo điều kiện trong game.
- [ ] 9.8. Cân bằng tỷ lệ xuất hiện, phần thưởng và độ khó.
- [ ] 9.9. Kiểm tra điều kiện sự kiện và dữ liệu thành tích.

**Điều kiện hoàn tất:** Cá đặc biệt có điều kiện săn tìm, trải nghiệm đấu và phần thưởng riêng; không phá vỡ cân bằng tiến trình.

## PHASE 10 — Hoàn thiện và cân bằng gameplay

**Mục tiêu:** Hoàn thiện trải nghiệm tổng thể, độ ổn định và khả năng phát hành Android.

- [ ] 10.1. Rà soát và thống nhất luồng UI từ khởi động đến gameplay.
- [ ] 10.2. Hoàn thiện hướng dẫn thao tác cho người chơi mới.
- [ ] 10.3. Bổ sung âm thanh cho thả câu, cá cắn, đấu cá và bắt cá.
- [ ] 10.4. Hoàn thiện hiệu ứng hình ảnh và chuyển camera có kiểm soát.
- [ ] 10.5. Cân bằng độ khó cá, thiết bị, phần thưởng và tốc độ tiến trình.
- [ ] 10.6. Rà soát lưu/tải, pause, resume và nút Back trên Android.
- [ ] 10.7. Kiểm tra nhiều tỷ lệ màn hình ngang và vùng an toàn.
- [ ] 10.8. Kiểm tra hiệu năng trên thiết bị Android mục tiêu và xử lý điểm nghẽn đo được.
- [ ] 10.9. Kiểm tra các luồng chơi chính, lỗi dữ liệu và trường hợp biên.
- [ ] 10.10. Chuẩn bị cấu hình export Android và kiểm tra bản build cài đặt được.
- [ ] 10.11. Chốt danh sách lỗi còn lại và chỉ phát hành khi lỗi nghiêm trọng đã xử lý.

**Điều kiện hoàn tất:** Các vòng lặp chính ổn định trên Android, tiến trình được lưu đúng, điều khiển dễ dùng và bản build cài đặt được.

---

## LỊCH SỬ CẬP NHẬT

- Roadmap được phê duyệt: chờ triển khai.
