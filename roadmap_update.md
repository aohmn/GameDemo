# ROADMAP_UPDATE — PLAYER ĐI LẠI VÀ CÂU CÁ TRÊN THUYỀN

**Trạng thái:** Thiết kế đã chốt, chưa triển khai.  
**Phạm vi:** Bổ sung khả năng người chơi cầm cần đi lại trên boong và quăng câu theo hướng mặt nhân vật.  
**Nguyên tắc:** Giữ nguyên camera hiện tại; không tự ý đổi góc nhìn, vị trí, khoảng cách, FOV, cách bám camera hoặc thêm gesture camera.

## 1. Thiết kế đã chốt

- Người chơi có thể cầm cần câu và tự do đi lại trong khu vực boong thuyền.
- Nhân vật bị giới hạn trong vùng boong an toàn; không thể bước xuyên lan can hoặc rơi xuống nước.
- Khi di chuyển, nhân vật quay mặt theo hướng di chuyển.
- Khi dừng, nhân vật giữ nguyên hướng mặt cuối cùng.
- Hướng quăng câu lấy theo hướng mặt hiện tại của nhân vật, không mặc định theo hướng mũi thuyền.
- Điểm xuất phát của dây/phao là đầu cần câu tại vị trí tay nhân vật, không phải đầu cần câu gắn cố định trên thuyền.
- Giữ nguyên thao tác câu hiện tại: giữ nút để tích lực, thả nút để quăng; các giai đoạn cắn câu, đóng cá và đấu cá không tự ý thay đổi.
- Giữ nguyên camera và cách điều khiển camera hiện tại. Không thêm camera sau lưng, camera tự do, swipe orbit hoặc nút xoay camera.
- Không bổ sung cơ chế ngắm riêng hoặc nút điều khiển mới trong phạm vi thiết kế này. Hướng quăng dùng hướng mặt mà nhân vật đã có.

## 2. Hành vi mong muốn

1. Người chơi lên thuyền theo luồng lên thuyền hiện có/được tích hợp tại bến.
2. Nhân vật xuất hiện trên boong, cầm cần câu.
3. Joystick hiện tại điều khiển nhân vật đi lại trên boong trong lúc ở trạng thái đi bộ.
4. Nhân vật quay theo hướng di chuyển; khi joystick trở về ZERO, giữ nguyên hướng mặt.
5. Người chơi giữ nút câu để tích lực và thả nút để quăng.
6. Hệ thống lấy vị trí đầu cần trên tay nhân vật làm điểm xuất phát, lấy hướng mặt nhân vật làm hướng quăng.
7. Gameplay câu cá tiếp tục theo vòng lặp hiện tại; thuyền vẫn là phương tiện di chuyển trên mặt nước.

## 3. Phân chia quyền sở hữu module

### SHIP — di chuyển nhân vật trên boong và trạng thái ở trên thuyền
- Quản lý trạng thái nhân vật đang ở trên thuyền.
- Khi đã lên thuyền, SHIP quản lý controller di chuyển nhân vật trên boong; không thay đổi controller đi bộ trên đảo của BASE.
- Dùng joystick từ public API/scene CONTROL hiện có.
- Giới hạn chuyển động bằng vùng boong và collision an toàn; không cho nhân vật đi xuống nước.
- Nhân vật quay theo hướng di chuyển và giữ hướng mặt cuối cùng khi dừng.
- Cung cấp public API trả về vị trí đầu cần trên tay nhân vật và hướng mặt world-space hiện tại.
- Không để FISHING hoặc module khác truy cập node con hay biến nội bộ của SHIP.

### CONTROL — giữ nguyên camera và đầu vào hiện tại
- Giữ nguyên joystick và camera rig hiện tại.
- Không thêm gesture, camera orbit, camera follow mode mới hoặc thay đổi thông số camera trong task này.
- Chỉ sửa CONTROL nếu có lỗi hợp đồng API thực sự cần thiết; mặc định không cần sửa module này.

### PLAYER — hình ảnh nhân vật
- Tiếp tục cung cấp nhân vật qua public scene `res://modules/player/api/player_visual.tscn`.
- Giữ hợp đồng root, hướng forward và gốc tọa độ hiện tại.
- Chỉ bổ sung animation/biểu diễn cầm cần hoặc đi bộ nếu thiếu và được giao thành task riêng.
- Không chuyển quyền sở hữu CharacterBody3D hoặc controller đi bộ trên đảo từ BASE sang PLAYER.

### ROD — hình ảnh và dữ liệu cần câu
- Cần câu đang trang bị phải được hiển thị gắn với tay/vị trí Equipment của nhân vật khi ở trên thuyền.
- Dữ liệu và chỉ số cần tiếp tục lấy qua RodAPI.
- Không tạo bản sao dữ liệu trang bị trong SHIP hoặc FISHING.

### FISHING — quăng câu theo nhân vật
- Nhận điểm xuất phát dây từ public API vị trí đầu cần trên tay nhân vật.
- Nhận hướng quăng world-space từ public API hướng mặt nhân vật.
- Tính quỹ đạo phao theo hướng này; không dùng hướng mũi thuyền làm hướng quăng mặc định.
- Giữ nguyên tích lực, khoảng cách cast, vật lý phao/dây/cá, tension, điều kiện thắng/thua và HUD hiện tại, trừ phần cần điều chỉnh để dùng origin/direction mới.
- Chỉ gọi public API của SHIP; không đọc node hoặc dữ liệu nội bộ.

### BASE — lên/xuống thuyền tại bến
- Tiếp tục sở hữu di chuyển nhân vật trên đảo và khu vực đi bộ trên đất.
- Cung cấp điểm tiếp cận/tương tác tại bến theo hợp đồng công khai.
- Khi người chơi lên thuyền, bàn giao trạng thái điều khiển cho SHIP; khi xuống thuyền, trả quyền điều khiển về BASE.
- Không cho phép nhân vật đi bộ trực tiếp từ bến xuống mặt nước.

## 4. Thứ tự triển khai đề xuất

Mỗi task triển khai riêng theo module sở hữu; không giao Builder sửa nhiều module trong cùng một task.

- [ ] **UPDATE-01 — SHIP:** Tạo trạng thái nhân vật trên boong và điều khiển đi lại bằng joystick hiện tại.
- [ ] **UPDATE-02 — SHIP:** Giới hạn vùng đi bộ an toàn trên boong; xử lý collision để nhân vật không rơi/xuyên lan can hoặc xuống nước.
- [ ] **UPDATE-03 — SHIP:** Đồng bộ hướng mặt theo hướng di chuyển; giữ hướng cuối cùng khi dừng.
- [ ] **UPDATE-04 — SHIP:** Công khai API lấy vị trí đầu cần trên tay nhân vật và hướng mặt world-space.
- [ ] **UPDATE-05 — PLAYER/ROD:** Hiển thị cần đang trang bị gắn với tay nhân vật; bổ sung biểu diễn cầm cần/đi bộ nếu cần. Chỉ thực hiện sau khi xác định rõ file/module sở hữu từng phần.
- [ ] **UPDATE-06 — FISHING:** Chuyển điểm xuất phát và hướng cast sang dữ liệu nhận từ public API SHIP; không dùng hướng mũi thuyền.
- [ ] **UPDATE-07 — BASE + SHIP:** Tích hợp bàn giao quyền điều khiển khi lên/xuống thuyền tại bến qua public API.
- [ ] **UPDATE-08 — TÍCH HỢP:** Rà soát luồng BASE → SHIP → FISHING, hợp đồng API, lifecycle và các trường hợp chuyển trạng thái.
- [ ] **UPDATE-09 — ANDROID:** Chủ dự án kiểm tra tổng thể trên Android: đi lại trên boong, giới hạn boong, hướng mặt, vị trí đầu cần, hướng quăng và luồng lên/xuống thuyền.

## 5. Hợp đồng tích hợp cần giữ

- Module chỉ giao tiếp qua public API, public signals, EventBus hoặc ID/snapshot theo kiến trúc dự án.
- SHIP là nơi sở hữu trạng thái và chuyển động nhân vật khi đang ở trên thuyền; BASE tiếp tục sở hữu controller khi nhân vật đi trên đảo.
- CONTROL tiếp tục cung cấp joystick và camera hiện tại; không biến CONTROL thành nơi chứa gameplay di chuyển.
- FISHING nhận dữ liệu tối thiểu dạng Vector3/Vector2 hoặc kiểu dữ liệu primitive tương đương: vị trí đầu cần và hướng quăng world-space đã chuẩn hóa.
- Hướng forward của PlayerVisual hiện tại là local -Z. API SHIP phải chuyển hướng này sang world-space chính xác trước khi FISHING sử dụng.
- Không truyền Node hoặc tham chiếu node nội bộ qua signal/API.
- Không tạo dependency vòng giữa BASE, SHIP, PLAYER, ROD và FISHING.

## 6. Ngoài phạm vi

- Không đổi camera hiện tại dưới bất kỳ hình thức nào trong roadmap này.
- Không thêm camera góc nhìn thứ nhất, camera sau lưng hoặc camera orbit tự do.
- Không thêm nút ngắm, joystick thứ hai, nút thu dây mới hoặc cơ chế câu cá mới.
- Không cho PLAYER đi/bơi trên mặt nước.
- Không thay đổi hệ thống lái thuyền hoặc vật lý di chuyển thuyền.
- Không thay đổi cân bằng cá, HP cá, tension, thời gian đấu hoặc phần thưởng nếu không có task riêng.
- Không đánh dấu checklist hoàn thành chỉ vì code đã được tạo; chỉ xác nhận sau khi chủ dự án kiểm tra Android.

## 7. Điều kiện hoàn tất

- Nhân vật có thể đi lại tự do trong giới hạn an toàn trên boong bằng joystick hiện tại.
- Nhân vật quay theo hướng di chuyển và giữ nguyên hướng mặt khi dừng.
- Nhân vật cầm cần câu đang trang bị; đầu cần nằm đúng vị trí tay.
- Quăng câu xuất phát từ đầu cần trên tay và bay theo hướng mặt nhân vật, kể cả khi hướng đó khác hướng mũi thuyền.
- Vòng lặp câu cá hiện tại vẫn hoạt động.
- Camera giữ nguyên như trước khi triển khai.
- Luồng lên/xuống thuyền không làm mất quyền điều khiển hoặc cho nhân vật đi xuống nước.
- Không vi phạm ranh giới module; tất cả checklist chỉ được đánh dấu hoàn thành sau xác nhận Android.

## Nhật ký quyết định

- Chủ dự án chốt: Player có thể cầm cần đi lại trên thuyền.
- Chủ dự án chốt: Quăng câu theo hướng Player nhìn, không theo hướng mũi thuyền.
- Chủ dự án chốt: Giữ camera hiện tại; không thay đổi góc nhìn hoặc bổ sung camera mới.
