# ROADMAP — OCEAN ODYSSEY

Đây là **roadmap gốc và bảng điều phối toàn dự án**. Checklist chi tiết nằm trong các roadmap chuyên biệt được liên kết bên dưới. Không tạo checklist trùng lặp giữa các file.

## 1. Quy tắc điều phối

1. Mỗi task chi tiết chỉ thuộc **một roadmap chuyên biệt**.
2. AI Builder phải đọc file roadmap chuyên biệt của task trước khi làm.
3. Khi hoàn tất task và đã kiểm tra đạt, đánh dấu `[x]` trong roadmap chuyên biệt, ghi kết quả/commit tại đó.
4. Sau đó cập nhật trạng thái tương ứng tại bảng tổng quan này. Roadmap gốc chỉ ghi trạng thái tổng hợp, không chép lại checklist chi tiết.
5. Chỉ đánh dấu hoàn thành khi có kết quả kiểm tra xác nhận; không tính việc chỉ viết code là hoàn thành.
6. Nếu phát sinh hệ thống mới, đề xuất nơi quản lý trước; chỉ tạo roadmap mới khi người dùng duyệt.
7. Một task chỉ được giao cho một module sở hữu. Các roadmap khác chỉ ghi chú phụ thuộc/phối hợp, không tạo task trùng.

## 2. Bản đồ roadmap chuyên biệt

| Roadmap | Phạm vi sở hữu | Phase liên quan | Trạng thái |
|---|---|---:|---|
| [ROADMAP_FISHING.md](ROADMAP_FISHING.md) | Vòng lặp và cơ chế câu cá | 1 | Chờ xác nhận Android |
| [ROADMAP_FISH.md](ROADMAP_FISH.md) | Dữ liệu cá, AI, hành vi, cá hiếm/huyền thoại | 2, một phần 9 | Chờ xác nhận Android |
| [ROADMAP_ROD.md](ROADMAP_ROD.md) | Cần, máy câu, dây, mồi và chỉ số thiết bị | 3 | Chưa bắt đầu |
| [ROADMAP_PLAYER.md](ROADMAP_PLAYER.md) | Người chơi, tiền, phần thưởng, cửa hàng, tiến trình, nâng cấp thuyền | 4 | Chưa bắt đầu |
| [ROADMAP_COLLECTION.md](ROADMAP_COLLECTION.md) | Sổ tay cá và bộ sưu tập | 5 | Chưa bắt đầu |
| [ROADMAP_MAP.md](ROADMAP_MAP.md) | Bản đồ, vùng biển, ngư trường, điểm câu, di chuyển thuyền | 6 | Chưa bắt đầu |
| [ROADMAP_WORLD.md](ROADMAP_WORLD.md) | Ngày/đêm, thời tiết và tác động môi trường | 7 | Chưa bắt đầu |
| [ROADMAP_QUESTS.md](ROADMAP_QUESTS.md) | Nhiệm vụ và thử thách câu cá | 8 | Chưa bắt đầu |
| [ROADMAP_EVENTS.md](ROADMAP_EVENTS.md) | Sự kiện câu cá đặc biệt | 9 | Chưa bắt đầu |
| [ROADMAP_UI.md](ROADMAP_UI.md) | UI/HUD, hướng dẫn, âm thanh, polish và phát hành | 1–10 | Có HUD prototype, chờ xác nhận Android |

## 3. Tiến độ tổng thể

| Phase | Mốc cần đạt | Roadmap sở hữu | Trạng thái |
|---|---|---|---|
| 1 | Vòng lặp câu cá chơi được từ thả câu đến bắt cá/thất bại | FISHING | Chờ xác nhận Android |
| 2 | Cá có dữ liệu, AI và hành vi khác biệt | FISH | Có 3 loài prototype, chờ xác nhận Android |
| 3 | Trang bị câu cá tác động rõ đến gameplay | ROD | Chưa bắt đầu |
| 4 | Có kinh tế và tiến trình người chơi được lưu | PLAYER | Chưa bắt đầu |
| 5 | Sổ tay và bộ sưu tập theo dõi chính xác | COLLECTION | Chưa bắt đầu |
| 6 | Di chuyển thuyền, khám phá và chọn ngư trường | MAP | Chưa bắt đầu |
| 7 | Ngày/đêm và thời tiết ảnh hưởng hợp lý đến câu cá | WORLD | Chưa bắt đầu |
| 8 | Nhiệm vụ theo dõi gameplay và trao thưởng chính xác | QUESTS | Chưa bắt đầu |
| 9 | Cá đặc biệt và sự kiện có điều kiện/phần thưởng riêng | FISH + EVENTS | Chưa bắt đầu |
| 10 | UI, âm thanh, độ ổn định và bản build Android hoàn thiện | UI | Có HUD prototype, chờ xác nhận Android |

**Trạng thái hiện tại:** Chưa có task nào trong các roadmap chuyên biệt được xác nhận hoàn thành. Không tự suy diễn trạng thái từ code tồn tại; phải kiểm tra theo task.

## 4. Quy tắc kỹ thuật chung

- Godot 4.7, Android, màn hình ngang, touch-first.
- Câu cá là gameplay chính; các hệ thống khác phải phục vụ câu cá/khám phá/sưu tập/nâng cấp.
- Tuân thủ kiến trúc module và giới hạn tối đa 149 dòng vật lý cho mỗi file GDScript theo AGENTS.md.
- Không tuyên bố đã kiểm tra runtime hoặc hiệu năng Android nếu chưa có kết quả kiểm tra thực tế.

## 5. Lịch sử cập nhật

- Tách checklist theo hệ thống; tạo 10 roadmap chuyên biệt và chuyển ROADMAP.md thành bảng điều phối tổng.
- Toàn bộ task được giữ ở trạng thái chưa bắt đầu cho đến khi có xác nhận triển khai/kiểm tra.
