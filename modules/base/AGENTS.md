# AGENTS — BASE

## Vai trò
BASE quản lý căn cứ cố định hình dáng tàu thám hiểm khổng lồ giữa đại dương. Công nghệ Godot 4.7, GDScript, Android, 3D Stud-Voxel.

## Phạm vi
- Sở hữu silhouette, thân tàu, boong, tầng, phòng, hành lang và các điểm tương tác.
- Tàu là đảo cố định, tuyệt đối không có điều khiển hoặc chuyển động di chuyển.
- Không sở hữu bản đồ/ngư trường, kinh tế, trang bị hoặc dữ liệu bộ sưu tập.
- Không thêm gameplay sinh tồn, thu gom tài nguyên, crafting sinh tồn hoặc xây dựng sandbox.

## Quy tắc
- Chỉ giao tiếp module khác qua public API/signals và ID.
- Không truy cập node tree hoặc implementation của module khác.
- Ưu tiên mesh/material procedural và asset tự tạo; không dùng asset ngoài.
- Thiết kế touch-first, phù hợp Android; tránh chi phí render không cần thiết.
- Mỗi file GDScript tối đa 149 dòng vật lý.
- Không tuyên bố runtime đã kiểm tra. Chủ dự án xác nhận trên Android.

## File sở hữu
- `scenes/base_island_overview.tscn`: scene chính của BASE; gồm thân tàu, các tầng, hành lang, cầu thang blockout và giao diện đài chỉ huy.
- `adapters/map_mock_api.gd`: API MAP giả tạm thời, cung cấp 8 khu vực mẫu và lựa chọn điểm câu; sẽ thay bằng MAP public API khi module MAP được triển khai.
- `presentation/bridge/bridge_console.gd`: giao diện đài chỉ huy để xem mô tả và chọn khu vực biển qua API giả.

## Roadmap
- ROADMAP_BASE.md là nguồn checklist chính.
- BASE-01 và BASE-02 giữ [ ] cho đến khi chủ dự án xác nhận kết quả trên Android.
