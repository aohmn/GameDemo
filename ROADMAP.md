# ROADMAP — OCEAN ODYSSEY

Đây là **roadmap gốc và bảng điều phối toàn dự án**. Checklist chi tiết nằm ở các roadmap chuyên biệt bên dưới.

## 1. Quy tắc điều phối

1. Mỗi task chi tiết chỉ thuộc một roadmap chuyên biệt.
2. AI Builder phải đọc roadmap chuyên biệt của task trước khi làm.
3. Chỉ đánh dấu hoàn thành khi có kết quả kiểm tra xác nhận; không tính việc chỉ viết code là hoàn thành.
4. Một task chỉ được giao cho một module sở hữu. Roadmap khác chỉ ghi chú phụ thuộc/phối hợp, không tạo task trùng.

## 2. Bản đồ roadmap chuyên biệt

| Roadmap | Phạm vi sở hữu | Phase liên quan | Trạng thái |
|---|---|---:|---|
| [ROADMAP_FISHING.md](ROADMAP_FISHING.md) | Vòng lặp và cơ chế câu cá | 1 | Chờ xác nhận Android |
| [ROADMAP_FISH.md](ROADMAP_FISH.md) | Dữ liệu cá, AI, hành vi, cá hiếm/huyền thoại | 2, một phần 9 | Chờ xác nhận Android |
| [ROADMAP_ROD.md](ROADMAP_ROD.md) | Cần, máy câu, dây, mồi và chỉ số thiết bị | 3 | Chưa bắt đầu |
| [ROADMAP_PLAYER.md](ROADMAP_PLAYER.md) | Người chơi, tiền, phần thưởng, cửa hàng, tiến trình và kinh tế nâng cấp | 4 | Chưa bắt đầu |
| [ROADMAP_COLLECTION.md](ROADMAP_COLLECTION.md) | Sổ tay cá và bộ sưu tập | 5 | Chưa bắt đầu |
| [ROADMAP_MAP.md](ROADMAP_MAP.md) | Bản đồ, vùng biển, ngư trường và lựa chọn điểm câu | 6 | Chưa bắt đầu |
| [ROADMAP_BASE.md](ROADMAP_BASE.md) | Địa hình đảo, bờ biển, bến tàu và tiện ích cố định trên đảo | Xuyên suốt | Đang dựng prototype đảo |
| [ROADMAP_SHIP.md](ROADMAP_SHIP.md) | Dữ liệu, scene, neo đậu, lựa chọn và chuyển động thuyền | Sau khi BASE có bến tàu | Chưa bắt đầu |
| [ROADMAP_CONTROL.md](ROADMAP_CONTROL.md) | Joystick, gesture cảm ứng và camera orbit | Xuyên suốt | Prototype, chờ xác nhận Android |
| [ROADMAP_INPUT.md](ROADMAP_INPUT.md) | Component nhận đầu vào cảm ứng nguyên thủy | Xuyên suốt | Prototype, chờ xác nhận Android |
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
| 6 | Khám phá vùng biển và chọn ngư trường/điểm câu | MAP | Chưa bắt đầu |
| 7 | Ngày/đêm và thời tiết ảnh hưởng hợp lý đến câu cá | WORLD | Chưa bắt đầu |
| 8 | Nhiệm vụ theo dõi gameplay và trao thưởng chính xác | QUESTS | Chưa bắt đầu |
| 9 | Cá đặc biệt và sự kiện có điều kiện/phần thưởng riêng | FISH + EVENTS | Chưa bắt đầu |
| 10 | UI, âm thanh, độ ổn định và bản build Android hoàn thiện | UI | Có HUD prototype, chờ xác nhận Android |

**Trạng thái hiện tại:** Chưa có task nào trong các roadmap chuyên biệt được xác nhận hoàn thành. Các task BASE mới đều chưa bắt đầu.

## 4. Quy tắc kỹ thuật chung

- Godot 4.8, Android, màn hình ngang, touch-first.
- Câu cá là gameplay chính; các hệ thống khác phải phục vụ câu cá/khám phá/sưu tập/nâng cấp.
- Tuân thủ kiến trúc module và giới hạn tối đa 149 dòng vật lý cho mỗi file GDScript theo AGENTS.md.
- Không tuyên bố đã kiểm tra runtime hoặc hiệu năng Android nếu chưa có kết quả kiểm tra thực tế.

## 5. Lịch sử cập nhật

- Tách checklist theo hệ thống; chuyển ROADMAP.md thành bảng điều phối tổng.
- Thêm ROADMAP_BASE theo thiết kế đảo tàu cố định đã được chủ dự án duyệt; chuyển phạm vi tàu từ phương tiện di chuyển sang căn cứ tiện ích cố định.
- Thêm module CONTROL để sở hữu joystick và camera cảm ứng; SHIP chỉ diễn giải dữ liệu điều khiển.
