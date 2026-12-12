# ARCHITECTURE — OCEAN ODYSSEY

Godot 4.8 · GDScript · Android · Landscape · Touch-first.

## Quy tắc cốt lõi
- **Modular Monolith**: một project, một tiến trình; module độc lập theo nghiệp vụ.
- Mỗi module tự sở hữu logic, trạng thái, dữ liệu, scene, tài nguyên và public API.
- Giao tiếp liên module chỉ qua public API, public signals, EventBus hoặc ID/snapshot theo hợp đồng; không truy cập implementation/node tree module khác.
- Không phụ thuộc vòng tròn; dependency phải theo ma trận và có lý do.
- GameRoot là composition root, chỉ lắp ghép và điều phối lifecycle; không chứa gameplay logic. Entry scene hiện tại: `scenes/game_root.tscn`, script `scenes/game_root.gd`.
- Autoload chỉ dành cho dịch vụ cấp ứng dụng; chỉ đăng ký khi service đã triển khai. Không Autoload gameplay module.
- GDScript typed; mỗi file tối đa 149 dòng vật lý. Signal payload chỉ ID/primitive/enum hoặc snapshot bất biến.
- Mỗi dữ liệu có một module sở hữu; save schema có version; lỗi tải phải được cô lập.
- Static review bắt buộc; không tuyên bố runtime/performance Android đã xác minh nếu chưa chạy trên thiết bị thật.

## Chọn tài liệu theo task

| Loại task | File cần đọc |
|---|---|
| Tạo module, quyền sở hữu, cấu trúc thư mục | [01_modules.md](docs/architecture/01_modules.md) |
| API, signals, EventBus, Autoload, GameRoot, dependency | [02_communication.md](docs/architecture/02_communication.md) |
| Lifecycle, khởi tạo/giải phóng, save/load | [03_lifecycle_save.md](docs/architecture/03_lifecycle_save.md) |
| Quy trình sửa module, tài liệu API, kiểm thử, nghiệm thu | [04_workflow_testing.md](docs/architecture/04_workflow_testing.md) |
| Task kết hợp | Chỉ đọc các file tương ứng trong bảng |

Roadmap chuyên biệt nằm ở thư mục gốc: `ROADMAP_<MODULE>.md`; `ROADMAP.md` là bảng điều phối.