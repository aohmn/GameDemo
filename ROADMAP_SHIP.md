# ROADMAP_SHIP — THUYỀN VÀ BẾN ĐẬU

**Tầm nhìn:** Người chơi có thuyền riêng, tự điều khiển thuyền khám phá đại dương và di chuyển tới các khu vực để câu cá. Thuyền neo/đậu tại bến tàu của hòn đảo BASE. Bến tàu là công trình cố định; thuyền là phương tiện độc lập, không biến BASE thành tàu.

## Phạm vi SHIP sở hữu
- Dữ liệu thuyền: ID, tên, loại, thông số và trạng thái sở hữu/mở khóa.
- Scene, hình dáng 3D, chuyển động và trạng thái neo đậu của thuyền.
- Diễn giải vector joystick từ CONTROL thành hướng lái và tốc độ mục tiêu.
- Chọn thuyền đang sử dụng, điều khiển di chuyển trên biển và yêu cầu quay về bến qua API công khai.
- Quản lý vị trí đậu theo berth ID do BASE cung cấp; không tự xây địa hình hoặc bến tàu.
- Cung cấp trạng thái/vị trí thuyền cần thiết để bắt đầu phiên câu; gameplay câu cá vẫn thuộc module câu cá tương ứng.

## Ranh giới module
- **BASE:** xây bến tàu cố định trên đảo, lối đi ra bến, vùng đậu và các berth ID ổn định.
- **SHIP:** sở hữu dữ liệu, scene, chuyển động, trạng thái, lựa chọn và vòng đời thuyền.
- **CONTROL:** sở hữu joystick và camera cố định; phát vector điều khiển và cung cấp camera yaw qua public API.
- **INPUT:** cung cấp component joystick cảm ứng nguyên thủy; không xử lý camera hoặc gameplay.
- **MAP:** sở hữu vùng biển/ngư trường và lựa chọn điểm câu; SHIP di chuyển tự do trên mặt biển và có thể dùng ID điểm đến qua hợp đồng công khai khi tích hợp.
- **FISHING:** sở hữu phiên câu và gameplay câu cá; SHIP chỉ cung cấp phương tiện/vị trí, không sở hữu cơ chế câu cá.
- **PLAYER:** sở hữu tiền và tiến trình mở khóa; SHIP không tự quản lý tiền.
- Các module giao tiếp qua public API/signals/ID; không truy cập node tree hoặc implementation nội bộ của module khác.

## Nguyên tắc thiết kế và điều khiển đã chốt
- Thuyền đậu tại bến, không đặt rải rác trên đảo hoặc trên lối đi bộ.
- Bến tàu nằm sát mép nước, có cầu tàu/lối lên xuống và nhiều vị trí neo đậu có thể mở rộng.
- Thuyền hiển thị rõ từ khu vực đảo; kích thước, hướng mũi thuyền và khoảng cách giữa các berth phải tránh chồng lấn.
- **Điều khiển thuyền bằng joystick cảm ứng 360° do CONTROL cung cấp.** Hướng joystick quyết định hướng lái; độ đẩy joystick quyết định mức ga/tốc độ mục tiêu.
- Khi thả joystick, CONTROL phát vector ZERO; thuyền giảm tốc theo quán tính và trôi tự nhiên.
- Camera do CONTROL sở hữu, cố định theo thuyền: offset 34 m phía trên và 18 m phía sau theo world -Z, pitch -62°, FOV 45°; chỉ bám vị trí thuyền, không nhận gesture xoay camera.
- Người chơi lái thuyền tới khu vực mong muốn, giảm tốc/dừng thuyền rồi bắt đầu câu cá; có thể quay về đảo và neo lại bến.
- Thiết kế touch-first cho Android; joystick và vùng chạm có kích thước lớn.
- Ưu tiên placeholder 3D procedural trước; không dùng asset ngoài không rõ quyền.
- Không triển khai multiplayer, giao dịch thuyền hoặc mô phỏng hàng hải phức tạp nếu chưa được giao riêng.

## Checklist

- [ ] SHIP-01. Chốt danh sách loại thuyền ban đầu, kích thước tương đối và vai trò từng loại.
- [ ] SHIP-02. Định nghĩa public API và dữ liệu thuyền: ID, trạng thái sở hữu, thuyền đang chọn.
- [ ] SHIP-03. Tạo scene thuyền 3D placeholder có thân, boong, cabin/phụ kiện cơ bản và collision phù hợp.
- [ ] SHIP-04. Tích hợp berth ID từ BASE; hiển thị một thuyền neo đậu đúng vị trí và hướng tại bến.
- [ ] SHIP-05. Hỗ trợ nhiều vị trí đậu, bố trí thuyền không chồng lấn và trạng thái bến trống/đã chiếm.
- [ ] SHIP-06. Tạo tương tác chạm tại bến để xem thông tin và chọn thuyền.
- [ ] SHIP-07. Tích hợp trạng thái thuyền đang sử dụng với PLAYER qua public API để kiểm tra quyền sở hữu/mở khóa.
- [ ] SHIP-08. Diễn giải vector joystick CONTROL thành chuyển động có gia tốc/quán tính; bám theo camera CONTROL và di chuyển độc lập trên biển.
- [ ] SHIP-09. Tích hợp điểm dừng/điểm câu với MAP và bàn giao vị trí cho FISHING qua public API; lưu thuyền đang chọn và trạng thái mở khóa qua hệ thống save chung.
- [ ] SHIP-10. Hoàn thiện chuyển động neo đậu, hiệu ứng nước/âm thanh và tối ưu Android.

## Điều kiện hoàn tất
- Có bến tàu cố định trên đảo BASE với các vị trí đậu được định danh.
- Thuyền xuất hiện đúng vị trí, đúng hướng và không xuyên/chồng lấn các công trình chính.
- Người chơi có thể chạm để xem và chọn thuyền hợp lệ.
- Vector joystick CONTROL điều khiển được hướng và tốc độ; vector ZERO khiến thuyền giảm tốc/trôi tự nhiên.
- Camera CONTROL bám theo thuyền; người chơi có thể rời bến, di chuyển tới khu vực câu và quay về neo đậu.
- Vị trí thuyền được bàn giao đúng qua API cho module FISHING; SHIP không sở hữu gameplay câu cá.
- Trạng thái chọn/sở hữu được quản lý bởi đúng module và lưu được.
- Không có phụ thuộc trực tiếp vào node tree hoặc dữ liệu nội bộ của module khác.

## Phụ thuộc và thứ tự triển khai
1. BASE cung cấp bến tàu và berth ID ổn định.
2. SHIP triển khai dữ liệu, scene thuyền và hiển thị thuyền tại berth.
3. CONTROL cung cấp joystick 360° và camera cố định bám theo vị trí world-space của thuyền qua public API.
4. SHIP kết nối CONTROL để điều khiển chuyển động; kiểm tra di chuyển độc lập trên biển.
5. SHIP bổ sung chọn thuyền; tích hợp PLAYER cho quyền sở hữu.
6. Kết nối vị trí/điểm câu với MAP và bàn giao phiên câu cho FISHING qua public API.
7. Tích hợp save và hoàn thiện cảm giác lái.

## Nhật ký
- Roadmap được tạo theo yêu cầu: đảo BASE có bến tàu để neo/đậu thuyền.
- Prototype SHIP đầu tiên: scene thuyền 3D công khai, gia tốc, giảm tốc quán tính và API snapshot vị trí/hướng; chưa có berth ID, neo đậu tại bến, lên/xuống thuyền, dữ liệu sở hữu hoặc chọn thuyền.
- Trước đây SHIP tự xử lý joystick và camera orbit; đã chuyển trách nhiệm đó sang CONTROL.
- SHIP hiện chỉ nhận vector joystick và camera yaw qua public API CONTROL, đồng thời gửi vị trí thuyền để camera bám theo. Chưa kiểm tra runtime Android.
- Bổ sung nền tảng neo đậu trong SHIP: `ShipVessel.moor_at_berth()` nhận berth ID + vị trí/hướng world-space từ BASE, khóa chuyển động DRIVE khi neo; `release_mooring()` nhả neo. Hiện chỉ chấp nhận `marina_berth_0`. Đây mới là public API/state phía SHIP, chưa có caller BASE truyền tọa độ nên thuyền chưa tự xuất hiện tại bến MARINA. SHIP-04 vẫn chờ tích hợp BASE và xác nhận Android.
- Thay placeholder bằng thuyền voxel 5.8 m theo local +Z, rộng 2.4 m; collision đồng bộ kích thước, thêm API vị trí đầu cần câu. Chờ kiểm tra hướng mũi, va chạm và chuyển động trình diễn trên Android.
- Sửa SHIP: đảo dấu hai trục vector để khớp hướng joystick với góc nhìn camera; lấy camera yaw trực tiếp mỗi physics frame để hướng lái theo camera khi đang di chuyển. Chờ xác nhận trên Android.

- Cập nhật hình dáng thuyền: mũi nhọn local +Z, đuôi vuông hơn; bổ sung chi tiết chân vịt động cơ và dây trên boong. Kích thước thân và collision giữ đồng bộ 5.8 × 2.4 m; chờ chủ dự án kiểm tra Android.
- Chuẩn hóa thuyền voxel 0.2 m: 29 lát thân và boong theo local +Z, tổng chiều dài 5.8 m; collision 5.8 × 2.4 m giữ nguyên. Chờ chủ dự án kiểm tra Android.
- Đồng bộ collision theo thân thuyền: 2.4 × 1.0 × 5.8 m, tâm local y=-0.2; thân voxel chạm waterline local y=0. Chờ chủ dự án kiểm tra va chạm trên Android.

- Tách cần câu khỏi mesh voxel gộp thành mesh riêng; set_rod_tension(0–100) uốn cần và get_rod_tip_position() trả về đầu cần đã uốn. Chờ chủ dự án kiểm tra trên Android.
- Thay thế placeholder người câu trong `ShipPropsBuilder` bằng public scene `res://modules/player/api/player_visual.tscn` gắn vào `StandPoint_0`; MAP tự động hiển thị nhân vật qua `ShipVessel`. Chưa kiểm tra trên Android.

- Hoàn thiện guard boarding/disembark trong SHIP: yêu cầu lên thuyền và xác nhận lên thuyền phải khớp berth đang neo; yêu cầu/xác nhận xuống thuyền bị từ chối nếu thuyền không còn neo đúng berth đã boarding. Checklist tích hợp vẫn chờ BASE cung cấp berth và chủ dự án kiểm tra Android.

- Bổ sung API phía SHIP phục vụ handoff: `get_boarding_world_position()` trả vị trí nhân vật đứng trên boong; `confirm_boarding()` chuyển SHIP sang WALK sau khi xác nhận đúng berth; `confirm_disembark()` dừng đi bộ và trả SHIP về DRIVE. Đây là phần hợp đồng SHIP, chưa có consumer nối signal BASE hoặc thao tác bàn giao PlayerCharacter; tích hợp liên module vẫn đang chờ.

- Bổ sung `ShipVessel.set_camera_active(bool)` chuyển tiếp qua public API CONTROL để GameRoot chuyển quyền camera khi lên/xuống thuyền; SHIP không truy cập node camera nội bộ. Chờ kiểm tra Android.
