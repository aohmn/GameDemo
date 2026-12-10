# 04 — WORKFLOW, API DOC VÀ KIỂM THỬ

## 1. Quy trình task

1. Xác định module sở hữu, tài liệu kiến trúc và roadmap liên quan.
2. Task trực tiếp từ chủ dự án được ưu tiên hơn thứ tự phase trong roadmap.
3. Chỉ sửa phạm vi được giao; thay đổi public API phải cập nhật tài liệu và consumer theo task đã duyệt.
4. Builder chỉ review tĩnh bằng cách đọc code, scene, resource và cấu hình. Builder không chạy game, Godot Editor, binary hoặc thực hiện kiểm thử runtime.
5. Chủ dự án không dùng Godot Editor; chủ dự án là người duy nhất chạy và kiểm tra game trên Android.
6. Chỉ đánh dấu checklist `[x]` sau khi chủ dự án xác nhận kết quả Android đạt yêu cầu. Trước xác nhận giữ `[ ]`.
7. Hoàn tất thì commit, push `main`, báo cáo các file đã tạo/sửa và nội dung cần chủ dự án kiểm tra.

Mỗi task chi tiết thuộc roadmap chuyên biệt phù hợp; roadmap khác chỉ ghi chú phụ thuộc/phối hợp. Không tự tạo roadmap mới nếu chưa được duyệt.

## 2. Hợp đồng tài liệu API tối thiểu

Mỗi module ghi ngắn gọn:
- ID và trách nhiệm sở hữu.
- Public API: hàm, input, output và lỗi có thể trả về.
- Public signals: tên, payload và thời điểm phát.
- Resource/ID công khai; module phụ thuộc và lý do.
- Quy tắc lưu/tải dữ liệu.
- Ví dụ gọi API và xử lý signal.

Thay đổi breaking API phải được ghi rõ và cập nhật consumer trong task tích hợp đã duyệt. Không âm thầm đổi tên signal, tham số, kiểu dữ liệu hoặc ý nghĩa ID.

## 3. Phạm vi review và nghiệm thu

- Static review chỉ xác minh những gì đọc được: cú pháp, kiểu dữ liệu, đường dẫn resource, ext_resource và kết nối signal.
- Builder không được tuyên bố game đã chạy, gameplay đã test hoặc hiệu năng Android đã xác minh.
- Runtime, hiệu năng và trải nghiệm chỉ được xác nhận sau khi chủ dự án kiểm tra trên thiết bị Android và phản hồi.
- Tiêu chí kiến trúc: consumer chỉ dùng hợp đồng công khai; không có phụ thuộc vòng tròn; mỗi dữ liệu có một module sở hữu.
