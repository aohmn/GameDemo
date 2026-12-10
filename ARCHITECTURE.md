# ARCHITECTURE — MODULAR GAME SYSTEM

**Project:** OCEAN ODYSSEY  
**Engine:** Godot 4.7 · Android · GDScript  
**Status:** Quy chuẩn kiến trúc được người dùng duyệt.

## 1. Mục tiêu

Game được chia thành các module độc lập theo nghiệp vụ. Mỗi module tự sở hữu logic, dữ liệu, scene, tài nguyên, API, tài liệu và roadmap của mình.

Một module có thể được phát triển, kiểm tra, sửa lỗi hoặc thay thế mà không cần biết cấu trúc nội bộ của module khác. Tương tác liên module chỉ qua hợp đồng công khai.

## 2. Sơ đồ lớp kiến trúc

```text
                    GAME ROOT / COMPOSITION
                 Khởi tạo, nối và điều phối module
                              |
             +----------------+----------------+
             |                |                |
        CORE AUTOLOADS    MODULE PUBLIC APIs   SCENE ROUTER
             |                |
     +-------+-------+--------+---------------------------+
     |       |       |        |       |       |            |
   Events  Save    Audio   Fishing   Fish    Rod   Player / Map / ...
                             |         |
                       module internals remain private
```

Game Root là composition root: nơi lắp ghép module, cung cấp dependency và nối các API cần thiết. Nó không chứa gameplay logic thuộc về module.

## 3. Quyền sở hữu của module

Mỗi module tự chịu trách nhiệm hoàn toàn cho:

- Logic nghiệp vụ và trạng thái nội bộ.
- Scene, node, resource, dữ liệu cấu hình và tài nguyên riêng.
- Public API và signal công khai.
- Kiểm tra/validation đầu vào tại ranh giới module.
- Lưu và phục hồi phần dữ liệu do module sở hữu.
- `AGENTS.md`, roadmap, tài liệu API và checklist kiểm thử riêng.
- Sửa lỗi bên trong module mà không yêu cầu sửa code nội bộ module khác.

Module khác không được đọc/ghi biến nội bộ, gọi hàm private, truy cập node path nội bộ hoặc preload script implementation của module đó.

## 4. Cấu trúc thư mục chuẩn

Mỗi module dùng cấu trúc phù hợp với quy mô. Không tạo thư mục rỗng hoặc lớp trừu tượng không cần thiết.

```text
modules/
  <module_name>/
    api/
      <module>_api.gd
    core/
    data/
    presentation/
    scenes/
    tests/
    AGENTS.md
    ROADMAP_<MODULE>.md
```

Quy tắc:
- `api/`: mặt tiền công khai duy nhất cho module khác gọi.
- `core/`: logic nghiệp vụ nội bộ.
- `data/`: Resource và dữ liệu module sở hữu; ưu tiên `.tres`.
- `presentation/`, `scenes/`: phần hiển thị và scene riêng.
- `tests/`: kiểm thử module nếu có thể tự động hóa.
- Có thể lược bỏ thư mục không cần; không chuyển code sang module khác chỉ để né trách nhiệm.

## 5. Các hình thức giao tiếp — dùng đúng mục đích

### 5.1 Public API — yêu cầu một hành động hoặc truy vấn

Dùng khi module A cần yêu cầu module B làm việc hoặc lấy dữ liệu. API là ranh giới duy nhất để gọi chức năng module khác.

Ví dụ khái niệm:
- Fishing gọi Fish API để yêu cầu tạo dữ liệu/phiên cá phù hợp.
- Fishing gọi Rod API để lấy bộ chỉ số trang bị hiện tại.
- Player API nhận yêu cầu cộng phần thưởng.
- Map API trả thông tin ngư trường theo ID.

API phải:
- Có tên hàm, tham số, kiểu trả về rõ ràng.
- Kiểm tra ID và dữ liệu đầu vào.
- Trả kết quả hoặc mã lỗi rõ ràng; không âm thầm thất bại.
- Không trả Node hoặc tham chiếu đến object nội bộ.
- Không để lộ cấu trúc lưu trữ nội bộ.

### 5.2 Signals — thông báo điều đã xảy ra

Dùng để phát sự kiện, đặc biệt khi có nhiều module quan tâm cùng một việc.

Ví dụ:
- `fish_caught(fish_id, weight, size)`
- `region_unlocked(region_id)`
- `equipment_changed(equipment_id)`
- `quest_completed(quest_id)`

Quy tắc:
- Signal dùng tên ở thì quá khứ, mô tả việc đã xảy ra.
- Payload chỉ gồm primitive, enum hoặc ID ổn định; không gửi Node, scene hay object nội bộ.
- Module phát signal không cần biết ai đang lắng nghe.
- Consumer phải tự xác thực payload trước khi dùng.
- Signal không thay thế API khi cần kết quả trả về ngay.

### 5.3 Autoload — dịch vụ cấp ứng dụng

Autoload chỉ dành cho dịch vụ hạ tầng thật sự dùng xuyên nhiều scene/module, không phải cách mặc định để biến tất cả module thành singleton.

Nhóm nền tảng được phép cân nhắc:
- `GameEvents`: event bus cho sự kiện toàn game cần broadcast.
- `SaveService`: điều phối lưu/tải; mỗi module tự serialize/deserialize dữ liệu của mình.
- `AudioService`: phát âm thanh toàn game.
- `SceneRouter`: điều phối chuyển scene.

Quy tắc:
- Chỉ thêm Autoload khi có lý do vòng đời toàn ứng dụng rõ ràng.
- Không đặt gameplay logic hoặc dữ liệu sở hữu của module vào Autoload.
- Không tạo một Autoload khổng lồ làm nơi chứa mọi API.
- Không tạo Autoload riêng cho từng module nếu không có nhu cầu thực tế.
- Không dùng Autoload làm đường vòng để truy cập private state.
- Danh sách Autoload thực tế phải được ghi nhận trong `project.godot` và tài liệu kiến trúc.

### 5.4 Resource và ID — chia sẻ dữ liệu

- Cấu hình tĩnh dùng Resource `.tres`.
- Tham chiếu thực thể liên module bằng ID ổn định.
- Module sở hữu dữ liệu là nguồn sự thật duy nhất.
- Không để hai module cùng lưu bản sao có quyền chỉnh sửa của một trạng thái.
- Dữ liệu runtime chỉ chia sẻ qua API hoặc payload signal theo hợp đồng đã công bố.

## 6. Quy tắc phụ thuộc

- Phụ thuộc phải có hướng; không tạo vòng tròn A → B → A.
- Module chỉ phụ thuộc vào public API đã công bố.
- Không gọi ngược vào implementation của module gọi mình.
- Không truy cập node tree của module khác bằng `get_node()`/NodePath.
- Không preload/load script nội bộ của module khác.
- Không sửa file thuộc module khác trong task hiện tại.
- Nếu cần thay đổi hợp đồng liên module, dừng task, mô tả API cần bổ sung và xin duyệt hoặc giao task tích hợp riêng.
- Game Root được phép kết nối các module và inject dependency, nhưng không được trở thành nơi chứa logic nghiệp vụ.

## 7. Ví dụ luồng sự kiện: bắt cá thành công

1. Fishing xác nhận lượt câu kết thúc thành công.
2. Fishing phát `fish_caught(fish_id, weight, size)` qua signal công khai hoặc GameEvents.
3. Player nhận sự kiện và cập nhật phần thưởng.
4. Collection nhận sự kiện và cập nhật hồ sơ loài/kỷ lục.
5. Quests nhận sự kiện và cập nhật mục tiêu.
6. UI nhận dữ liệu công khai để hiển thị kết quả.

Fishing không gọi trực tiếp biến nội bộ của Player, Collection, Quests hoặc UI; không cần biết các module đó lưu dữ liệu thế nào.

## 8. Lưu và tải dữ liệu

- Mỗi module sở hữu schema và phiên bản dữ liệu của chính nó.
- Mỗi module cung cấp API lưu/tải có kiểu dữ liệu và validation rõ.
- SaveService điều phối thời điểm lưu/tải, quản lý file tổng và xử lý lỗi IO.
- SaveService không tự hiểu hoặc sửa logic nghiệp vụ của từng module.
- Dữ liệu module phải có version để hỗ trợ migration.
- Module không được ghi đè dữ liệu do module khác sở hữu.
- Khi một module không tải được dữ liệu, lỗi phải được cô lập và báo cáo; không âm thầm xóa save chung.

## 9. Quy trình thêm hoặc sửa module

1. Xác định module sở hữu task trong roadmap gốc.
2. Đọc `AGENTS.md`, `ROADMAP.md`, AGENTS/roadmap của module và tài liệu API liên quan.
3. Chỉ sửa module được giao.
4. Nếu cần giao tiếp module khác, dùng API hiện có; nếu chưa có, đề xuất hợp đồng API trước, không tự ý xâm nhập module kia.
5. Cập nhật tài liệu API, module AGENTS và roadmap của module khi có thay đổi.
6. Kiểm tra module độc lập và các điểm tích hợp liên quan.
7. Báo cáo file thay đổi, API ảnh hưởng, kiểm tra đã thực hiện và rủi ro còn lại.
8. Chỉ đánh dấu roadmap hoàn thành khi có bằng chứng kiểm tra.

## 10. Hợp đồng API tối thiểu

Mỗi module phải có tài liệu ngắn ghi:
- Module ID và trách nhiệm sở hữu.
- Public API: hàm, input, output, lỗi có thể trả về.
- Public signals: tên, payload, thời điểm phát.
- Resource/ID công khai.
- Module phụ thuộc và lý do phụ thuộc.
- Quy tắc lưu/tải dữ liệu.
- Ví dụ gọi API và xử lý signal.

Thay đổi breaking API phải được ghi rõ và cập nhật consumer trong task tích hợp được duyệt. Không âm thầm đổi tên signal, tham số, kiểu dữ liệu hoặc ý nghĩa ID.

## 11. Quy tắc kỹ thuật chung

- Godot 4.7, GDScript có kiểu dữ liệu rõ ràng.
- Signal payload chỉ là ID/primitive theo hợp đồng.
- Mỗi file GDScript tối đa 149 dòng vật lý theo AGENTS.md.
- Không thêm addon hoặc abstraction lớn nếu chưa có nhu cầu.
- Kiểm tra cú pháp/tĩnh theo workflow của dự án; không tuyên bố đã chạy game hoặc đo hiệu năng nếu chưa thực hiện được trên thiết bị.
- Kiến trúc phục vụ game câu cá; không mở rộng sang hệ thống survival ngoài phạm vi.

## 12. Tiêu chí đạt

Kiến trúc được xem là tuân thủ khi:
- Có thể sửa logic nội bộ một module mà không phải sửa module consumer.
- Consumer chỉ biết public API/signals/IDs.
- Không có phụ thuộc vòng tròn.
- Dữ liệu chỉ có một module sở hữu.
- Có thể thay thế hoặc kiểm thử module qua hợp đồng công khai.
- Autoload chỉ chứa dịch vụ nền tảng, không chứa logic nghiệp vụ của mọi module.
