# 02 — GIAO TIẾP VÀ ĐIỀU PHỐI

## 1. Public API

API là ranh giới duy nhất để module khác yêu cầu hành động/truy vấn. Ví dụ: Fishing gọi Fish lấy cấu hình phiên cá, gọi Rod lấy snapshot trang bị; Player nhận yêu cầu cộng thưởng; Map trả thông tin ngư trường theo ID.

- Mỗi module có facade: class `<Module>API`, file `<module>_api.gd`; facade mỏng, chuyển yêu cầu đến logic nội bộ.
- Hàm public khai báo kiểu tham số/kiểu trả về. Hàm đổi trạng thái trả `bool` hoặc kết quả rõ; không dùng mặc định giả che lỗi.
- Query không đổi trạng thái, trả snapshot/value độc lập; không trả reference nội bộ có thể sửa.
- Validate ID, phạm vi số, trạng thái phiên và input.
- Không trả Node, SceneTree, Resource mutable nội bộ hoặc script implementation.
- Tránh `call()`, `get()`, Dictionary không định kiểu khi có thể dùng typed method.
- Snapshot chỉ chứa giá trị/ID cần thiết; consumer không sửa ngược trạng thái module sở hữu.

Ví dụ chữ ký: `start_session(spot_id: String) -> bool`; `get_equipment_snapshot() -> EquipmentSnapshot`; `add_currency(amount: int, reason_id: String) -> bool`.

## 2. Signals và EventBus

Signal thông báo việc đã xảy ra (ví dụ `fish_caught`, `region_unlocked`, `equipment_changed`, `quest_completed`).
- Tên signal/event ở thì quá khứ.
- Payload typed, chỉ primitive/enum/ID hoặc snapshot bất biến; không gửi Node, scene hay object nội bộ.
- Producer không cần biết consumer; consumer tự xác thực payload.
- Signal không thay API khi cần kết quả trả về ngay.

Phân loại: signal nội bộ module; public signal kết nối trực tiếp khi dependency đã khai báo; EventBus dành cho event domain toàn game có nhiều consumer độc lập.

EventBus:
- Chỉ khai báo event có nhu cầu; không dùng event tổng quát `anything_happened(payload)`.
- Event mô tả việc đã hoàn tất, không gửi lệnh; producer không phụ thuộc consumer.
- Không phát trùng một kết quả nghiệp vụ; EventBus không lưu trạng thái hiện tại và không thay API query.
- Event kinh tế/phần thưởng có `event_id`/`transaction_id` ổn định để chống xử lý trùng khi cần.

Luồng bắt cá: Fishing xác nhận thành công và phát `fish_caught`; Player cập nhật thưởng, Collection cập nhật hồ sơ, Quests cập nhật mục tiêu, UI hiển thị. Fishing không gọi biến nội bộ các module đó.

## 3. Core Autoloads

Chỉ dùng cho dịch vụ hạ tầng xuyên nhiều scene/module; không biến module thành singleton.

| Autoload | Trách nhiệm | Không được làm |
|---|---|---|
| EventBus | Broadcast event toàn game | Luật gameplay/trạng thái module |
| SaveService | Điều phối save/load và IO | Sửa dữ liệu nghiệp vụ |
| SceneRouter | Chuyển scene cấp ứng dụng | Quản lý gameplay state |
| AudioService | Điều phối âm thanh | Quyết định luật gameplay |

Chỉ đăng ký khi service đã triển khai. Không Autoload gameplay module; không đặt logic/dữ liệu module trong Autoload; không tạo Autoload khổng lồ hoặc dùng nó để truy cập private state. Tên/path phải khớp `project.godot`.

## 4. GameRoot

GameRoot là composition root duy nhất: tạo/nhận module; inject dependency qua constructor/`initialize`; nối public signals; điều phối lifecycle; ngắt kết nối và giải phóng module. GameRoot không chứa luật câu cá, thưởng, AI cá, nhiệm vụ hay dữ liệu nghiệp vụ. Module không tự tìm module khác qua global scene tree.

## 5. Dependency

- Dependency có hướng; không tạo vòng tròn. Chỉ dùng public API; không gọi ngược implementation module gọi mình.
- Cấm `get_node()`/NodePath vào node tree module khác và preload/load script nội bộ module khác.
- Không sửa module khác trong task hiện tại. Nếu cần đổi hợp đồng, dừng và đề xuất API/task tích hợp riêng.
- GameRoot được inject/kết nối nhưng không chứa nghiệp vụ.

| Consumer | Provider API được phép |
|---|---|
| Fishing | Fish, Rod, Map, World |
| Fish | Không có gameplay dependency |
| Rod | Player |
| Player | Không có gameplay dependency |
| Map | Player |
| World | Không có gameplay dependency |
| Collection | Fish |
| Quests | Chỉ nhận public events |
| Events | Public API cần thiết và public events |
| UI | API module cần hiển thị; signals/events |

Đây là hướng phụ thuộc tối đa, không bắt buộc dùng hết. Quan hệ ngoài bảng phải ghi lý do và được xem xét trước khi thêm. Không tạo dependency chỉ để tiện lấy dữ liệu. Phối hợp nhiều module ưu tiên EventBus hoặc coordinator mỏng ở GameRoot; không chuyển quyền sở hữu nghiệp vụ sang coordinator.

## 6. Mâu thuẫn tên Core Event Bus từ tài liệu cũ

Bản kiến trúc trước đây gọi dịch vụ broadcast là `GameEvents` ở mục 5.3, nhưng mục 13.2 gọi là `EventBus`. Hai tên này mâu thuẫn; tài liệu tách giữ nguyên xung đột để chủ dự án quyết định tên canonical trước khi triển khai service. Không tự tạo alias hoặc đổi tên API.
