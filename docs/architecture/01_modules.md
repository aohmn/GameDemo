# 01 — MODULES VÀ QUYỀN SỞ HỮU

## 1. Mô hình kiến trúc

Dự án áp dụng **Modular Monolith**:
- Một project Godot, một tiến trình game và một thư mục `res://`.
- Module chia theo nghiệp vụ, không tách thành project/plugin độc lập.
- Module có thể được khởi tạo/ngừng hoạt động theo scene và tính năng.
- Ranh giới module là quyền sở hữu và hợp đồng API, không phải ranh giới vật lý của project.

Mỗi module có thể được phát triển, kiểm tra, sửa lỗi hoặc thay thế mà không cần biết cấu trúc nội bộ module khác. Tương tác liên module chỉ qua hợp đồng công khai.

## 2. Phân lớp

- **GameRoot / Composition Root:** lắp ghép, inject dependency và điều phối module.
- **Core Autoloads:** dịch vụ hạ tầng cấp ứng dụng.
- **Module Public APIs:** cửa vào duy nhất để module khác yêu cầu hành động/truy vấn.
- **Module internals:** logic và dữ liệu riêng, consumer không được truy cập trực tiếp.
- **Presentation/UI:** hiển thị trạng thái có thẩm quyền; không sở hữu gameplay state.

## 3. Quyền sở hữu module

Mỗi module tự chịu trách nhiệm hoàn toàn cho:
- Logic nghiệp vụ và trạng thái nội bộ.
- Scene, node, resource, dữ liệu cấu hình và tài nguyên riêng.
- Public API và public signals.
- Validation đầu vào tại ranh giới module.
- Lưu và phục hồi phần dữ liệu do module sở hữu.
- Tài liệu trách nhiệm/API/dependency và AGENTS.md riêng của module.
- Sửa lỗi bên trong module mà không yêu cầu sửa implementation module khác.

Module khác không được đọc/ghi biến nội bộ, gọi hàm private, truy cập node path nội bộ hoặc preload script implementation của module đó.

### 3.1. BASE — Đảo tàu căn cứ cố định

- BASE sở hữu hình dáng và cấu trúc đảo tàu: thân tàu, boong, tầng, cầu thang, hành lang, phòng/khu chức năng, scene trình bày và điểm tương tác.
- BASE sở hữu bố trí và trải nghiệm đi bộ giữa các tiện ích; không sở hữu điều khiển di chuyển đảo tàu.
- BASE trình bày tiện ích bằng dữ liệu qua public API của module nghiệp vụ tương ứng; không tự giữ bản sao có quyền chỉnh sửa.
- BASE không sở hữu bản đồ/ngư trường (MAP), tiền tệ/tiến trình/chi phí (PLAYER), trang bị câu cá (ROD), hoặc dữ liệu cá/bộ sưu tập (FISH/COLLECTION).
- Không triển khai sinh tồn, thu gom tài nguyên sinh tồn, chế tạo để sống hoặc xây dựng tự do kiểu sandbox trong BASE.

## 4. Cấu trúc thư mục

Cấu trúc tùy quy mô; không tạo thư mục rỗng hoặc lớp trừu tượng không cần thiết.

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
docs/
  architecture/
ROADMAP.md
ROADMAP_<MODULE>.md
```

- `api/`: mặt tiền công khai duy nhất.
- `core/`: logic nghiệp vụ nội bộ.
- `data/`: Resource và dữ liệu module sở hữu; ưu tiên `.tres`.
- `presentation/`, `scenes/`: phần hiển thị và scene riêng.
- `tests/`: kiểm thử module nếu có thể tự động hóa.
- Có thể lược bỏ thư mục không cần; không chuyển code sang module khác để né trách nhiệm.
- Roadmap chuyên biệt lưu ở **thư mục gốc repo** dưới tên `ROADMAP_<MODULE>.md`; không đặt roadmap trong thư mục module. `ROADMAP.md` điều phối tổng thể.

## 5. Quyền sở hữu dữ liệu

- Cấu hình tĩnh dùng Resource `.tres`.
- Tham chiếu thực thể liên module bằng ID ổn định.
- Module sở hữu dữ liệu là nguồn sự thật duy nhất; không có hai module cùng giữ bản sao có quyền chỉnh sửa.
- Dữ liệu runtime chỉ chia sẻ qua API hoặc payload signal theo hợp đồng đã công bố.

## 6. Ranh giới

- Module có thể được kiểm thử/thay thế qua hợp đồng công khai.
- Không truy cập node tree/script/biến nội bộ module khác.
- Không tạo phụ thuộc vòng tròn.
- Không tạo hệ thống phức tạp/abstraction lớn khi gameplay chưa cần.
- Kiến trúc phục vụ game câu cá và căn cứ đảo tàu; không mở rộng sang gameplay sinh tồn.
