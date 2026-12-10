# 04 — WORKFLOW, API DOC VÀ KIỂM THỬ

## 1. Quy trình task

1. Xác định module sở hữu và roadmap liên quan; task trực tiếp từ chủ dự án được ưu tiên hơn thứ tự phase.
2. Đọc AGENTS.md, ARCHITECTURE.md index, tài liệu kiến trúc cần thiết và roadmap liên quan.
3. Chỉ sửa phạm vi được giao; thay đổi API phải cập nhật tài liệu API và consumer theo task được duyệt.
4. Builder review bằng cách đọc code, scene, resource và cấu hình; không chạy game, Godot Editor hoặc binary.
5. Hoàn tất thì commit, push `main`, báo cáo file thay đổi và các điểm cần chủ dự án kiểm tra.
6. Chỉ đánh dấu checklist `[x]) sau khi chủ dự án xác nhận đã kiểm tra đạt trên Android. Trước xác nhận giữ `[ ]`.

Mỗi task chi tiết chỉ thuộc một roadmap chuyên biệt; roadmap khác chỉ ghi chú phụ thuộc/phối hợp. Không tự tạo roadmap mới nếu chưa được duyệt.

## 2. Hợp đồng tài liệu API tối thiểu

Mỗi module cần tài liệu ngắn ghi:
- Module ID và trách nhiệm sở hữu.
- Public API: hàm, input, output và lỗi có thể trả về.
- Public signals: tên, payload và thời điểm phát.
- Resource/ID công khai.
- Module phụ thuộc và lý do.
- Quy tắc lưu/tải dữ liệu.
- Ví dụ gọi API và xử lý signal.

Thay đổi breaking API phải được ghi rõ và cập nhật consumer trong task tích hợp được duyệt. Không âm thầm đổi tên signal, tham số, kiểu dữ liệu hoặc ý nghĩa ID.

## 3. Phạm vi kiểm tra

- Builder chỉ thực hiện static review bằng cách đọc nội dung; không chạy game, Godot Editor, binary hoặc kiểm thử runtime.
- Static review cần xem cú pháp, kiểu dữ liệu, đường dẫn resource, ext_resource và kết nối signal trong phạm vi có thể xác minh từ nội dung.
- Chủ dự án chạy và kiểm tra game trên thiết bị Android. Runtime, hiệu năng và trải nghiệm chỉ được xác nhận sau phản hồi của chủ dự án.
- Không ghi nhận checklist hoàn thành hoặc tuyên bố task đã được kiểm thử Android trước khi chủ dự án xác nhận.

## 4. Tiêu chí nghiệm thu kiến trúc

- Sửa logic nội bộ module không cần sửa consumer.
- Consumer chỉ biết public API/signals/IDs.
- Không có phụ thuộc vòng tròn.
- Dữ liệu chỉ có một module sở hữu.
- Có thể thay thế/kiểm thử module qua hợp đồng công khai.
- Autoload chỉ chứa dịch vụ nền tảng, không chứa logic nghiệp vụ mọi module.
