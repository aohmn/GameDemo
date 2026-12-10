# 04 — WORKFLOW, API DOC VÀ KIỂM THỬ

## 1. Quy trình thêm/sửa module

1. Xác định module sở hữu task trong roadmap gốc và roadmap chuyên biệt.
2. Đọc AGENTS.md, ARCHITECTURE.md index, đúng file kiến trúc liên quan và roadmap chuyên biệt cần thiết.
3. Chỉ sửa module được giao.
4. Giao tiếp module khác bằng API hiện có; nếu chưa có, đề xuất hợp đồng API trước, không xâm nhập module kia.
5. Cập nhật tài liệu API, AGENTS của module và roadmap chuyên biệt ở thư mục gốc khi có thay đổi.
6. Kiểm tra module độc lập và điểm tích hợp liên quan.
7. Báo cáo file thay đổi, API ảnh hưởng, kiểm tra đã thực hiện và rủi ro.
8. Chỉ đánh dấu roadmap hoàn thành khi có bằng chứng kiểm tra.

Mỗi task chi tiết chỉ thuộc một roadmap chuyên biệt; roadmap khác chỉ ghi chú phụ thuộc/phối hợp, không tạo task trùng. Không tự tạo roadmap mới nếu chưa được người dùng duyệt.

## 2. Hợp đồng tài liệu API tối thiểu

Mỗi module phải có tài liệu ngắn ghi:
- Module ID và trách nhiệm sở hữu.
- Public API: hàm, input, output, lỗi có thể trả về.
- Public signals: tên, payload, thời điểm phát.
- Resource/ID công khai.
- Module phụ thuộc và lý do.
- Quy tắc lưu/tải dữ liệu.
- Ví dụ gọi API và xử lý signal.

Thay đổi breaking API phải được ghi rõ và cập nhật consumer trong task tích hợp được duyệt. Không âm thầm đổi tên signal, tham số, kiểu dữ liệu hoặc ý nghĩa ID.

## 3. Kiểm thử ranh giới

Mỗi module cần tối thiểu:
- Kiểm tra API với input hợp lệ/không hợp lệ.
- Kiểm tra signal đúng tên, kiểu và thời điểm.
- Kiểm tra lifecycle không tạo kết nối trùng hoặc giữ trạng thái phiên cũ.
- Kiểm tra serialize/deserialize và dữ liệu sai phiên bản nếu module có save.
- Kiểm tra consumer chỉ dùng public API, không truy cập implementation.

Static review bắt buộc. Chỉ xác nhận runtime/hiệu năng khi thực sự chạy trên môi trường phù hợp/thiết bị Android.

## 4. Quy tắc kỹ thuật

- Godot 4.7, GDScript có kiểu dữ liệu rõ ràng.
- Signal payload chỉ ID/primitive theo hợp đồng.
- Mỗi file GDScript tối đa 149 dòng vật lý theo AGENTS.md.
- Không thêm addon hoặc abstraction lớn nếu chưa có nhu cầu.
- Kiểm tra cú pháp/tĩnh; không tuyên bố đã chạy game hoặc đo hiệu năng nếu chưa thực hiện trên thiết bị.
- Android ưu tiên; touch-first, màn hình ngang, UI thích ứng tỷ lệ màn hình và vùng an toàn.
- Giới hạn cá/vật thể hoạt động; tránh shader, particle, transparency, ánh sáng đắt đỏ và xử lý toàn bộ AI/ngư trường mỗi frame.
- Chỉ xác nhận hiệu năng sau khi đo trên Android thật.

## 5. Tiêu chí nghiệm thu kiến trúc

- Sửa logic nội bộ module không cần sửa consumer.
- Consumer chỉ biết public API/signals/IDs.
- Không có phụ thuộc vòng tròn.
- Dữ liệu chỉ có một module sở hữu.
- Có thể thay thế/kiểm thử module qua hợp đồng công khai.
- Autoload chỉ chứa dịch vụ nền tảng, không chứa logic nghiệp vụ mọi module.