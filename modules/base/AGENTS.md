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
- Mỗi file GDScript tốiสูง 149 dòng vật lý.
- Không tuyên bố runtime đã kiểm tra. Chủ dự án xác nhận trên Android.

## File sở hữu
- `scenes/base_island_overview.tscn`: scene chính BASE, gồm thân tàu, các tầng, hành lang, cầu thang blockout và giao diện đài chỉ huy.
- `adapters/map_mock_api.gd`: API MAP giả, cung cấp 8 khu vực mẫu cùng tọa độ bản đồ và lựa chọn điểm câu; sẽ thay bằng MAP public API khi module MAP triển khai.
- `presentation/bridge/bridge_console.gd`: giao diện đài chỉ huy, đồng bộ bản đồ và danh sách khu vực qua API giả.
- `presentation/bridge/ocean_map_view.gd`: bản đồ đại dương vẽ procedural, hiển thị địa hình và điểm ngư trường, hỗ trợ chạm chọn.

## Roadmap
- ROADMAP_BASE.md là nguồn checklist chính.
- BASE-01, BASE-02 và BASE-03 chỉ được đánh dấu [x] sau khi chủ dự án xác nhận kết quả trên Android.
