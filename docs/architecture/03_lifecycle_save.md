# 03 — LIFECYCLE VÀ SAVE/LOAD

## 1. Lifecycle contract

Mỗi module công bố lifecycle phù hợp nhu cầu. Trình tự chuẩn:
1. `initialize(dependencies)`: nhận dependency đã khai báo, kiểm tra cấu hình, chuẩn bị trạng thái.
2. `activate()`: bắt đầu nhận input, signal hoặc xử lý tính năng.
3. `deactivate()`: ngừng xử lý, hủy tác vụ tạm, bảo toàn dữ liệu cần thiết.
4. `shutdown()`: ngắt kết nối, giải phóng tài nguyên module sở hữu.

Quy tắc:
- `initialize` chỉ chạy một lần mỗi instance.
- `activate`/`deactivate` phải an toàn theo vòng đời đã định nghĩa; không tạo kết nối signal trùng.
- Không module nào tự shutdown module khác; GameRoot điều phối thứ tự lifecycle.
- Module không cần tồn tại suốt game chỉ tạo khi cần và phải giải phóng sau khi dùng.
- Không bắt buộc đủ bốn hàm nếu không cần; lifecycle được hỗ trợ phải ghi trong tài liệu module.

## 2. Hợp đồng lưu/tải

- Mỗi module sở hữu schema và phiên bản dữ liệu của chính nó.
- Mỗi module cung cấp API serialize/deserialize typed và validation rõ ràng.
- Dữ liệu save có `schema_version` để hỗ trợ migration.
- SaveService điều phối thời điểm lưu/tải, quản lý file tổng và xử lý lỗi IO; không tự hiểu/sửa logic nghiệp vụ module.
- Module không ghi đè dữ liệu module khác.

## 3. Quy trình lưu

1. SaveService yêu cầu các module cung cấp snapshot save.
2. Ghi dữ liệu vào file tạm.
3. Hoàn tất ghi file và xác nhận kết quả.
4. Giữ bản save trước đó khi thao tác thất bại nếu có thể.

## 4. Quy trình tải

1. Đọc và kiểm tra container save.
2. Chuyển phần dữ liệu đúng module cho module sở hữu.
3. Module tự validate, migrate schema và áp dụng dữ liệu.
4. Báo lỗi theo từng module; không âm thầm reset toàn bộ save khi một phần lỗi.

Không giả định thứ tự tải giữa các module nếu không có dependency rõ ràng; dependency dữ liệu phải được khai báo. Lỗi tải một module phải được cô lập và báo cáo, không âm thầm xóa save chung.