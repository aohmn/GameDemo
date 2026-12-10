# ROADMAP_SHIP — THUYỀN VÀ BẾN ĐẬU

**Tầm nhìn:** Người chơi có thuyền riêng, tự điều khiển thuyền khám phá đại dương và di chuyển tới các khu vực để câu cá. Thuyền neo/đậu tại bến tàu của hòn đảo BASE. Bến tàu là công trình cố định; thuyền là phương tiện độc lập, không biến BASE thành tàu.

## Phạm vi SHIP sở hữu
- Dữ liệu thuyền: ID, tên, loại, thông số và trạng thái sở hữu/mở khóa.
- Scene, hình dáng 3D, chuyển động, điều khiển và trạng thái neo đậu của thuyền.
- Chọn thuyền đang sử dụng, điều khiển di chuyển trên biển và yêu cầu quay về bến qua API công khai.
- Quản lý vị trí đậu theo berth ID do BASE cung cấp; không tự xây địa hình hoặc bến tàu.
- Cung cấp trạng thái/vị trí thuyền cần thiết để bắt đầu phiên câu; gameplay câu cá vẫn thuộc module câu cá tương ứng.

## Ranh giới module
- **BASE:** xây bến tàu cố định trên đảo, lối đi ra bến, vùng đậu và các berth ID ổn định.
- **SHIP:** sở hữu dữ liệu, scene, điều khiển, trạng thái, lựa chọn và vòng đời thuyền.
- **MAP:** sở hữu vùng biển/ngư trường và lựa chọn điểm câu; SHIP di chuyển tự do trên mặt biển và có thể dùng ID điểm đến qua hợp đồng công khai khi tích hợp.
- **FISHING:** sở hữu phiên câu và gameplay câu cá; SHIP chỉ cung cấp phương tiện/vị trí, không sở hữu cơ chế câu.
- **PLAYER:** sở hữu tiền và tiến trình mở khóa; SHIP không tự quản lý tiền.
- Các module giao tiếp qua public API/signals/ID; không truy cập node tree hoặc implementation nội bộ của nhau.

## Nguyên tắc thiết kế và điều khiển đã chốt
- Thuyền đậu tại bến, không đặt rải rác trên đảo hoặc trên lối đi bộ.
- Bến tàu nằm sát mép nước, có cầu tàu/lối lên xuống và nhiều vị trí neo đậu có thể mở rộng.
- Thuyền hiển thị rõ từ khu vực đảo; kích thước, hướng mũi thuyền và khoảng cách giữa các berth phải tránh chồng lấn.
- **Điều khiển thuyền bằng một joystick cảm ứng 360° tự do.** Hướng joystick quyết định hướng lái; độ đẩy joystick quyết định mức ga/tốc độ mục tiêu.
- Khi thả joystick, thuyền giảm tốc theo quán tính và trôi tự nhiên, không dừng khựng tức thì.
- Camera do SHIP sở hữu, bám theo vị trí thuyền trong world-space nhưng không kế thừa góc xoay của thuyền hoặc MAP; người chơi tự xoay ngang/dọc bằng thao tác vuốt nửa phải màn hình.
- Vuốt lên làm camera ngẩng hơn; vuốt xuống làm camera chúi xuống. Pitch giới hạn -15° đến -75°.
- Người chơi lái thuyền tới khu vực mong muốn, giảm tốc/dừng thuyền rồi bắt đầu câu cá; có thể quay về đảo và neo lại bến.
- Thiết kế touch-first cho Android; joystick và nút tương tác có vùng chạm lớn.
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
- [ ] SHIP-08. Xây điều khiển joystick 360°, gia tốc/giảm tốc có quán tính, camera bám theo và luồng di chuyển giữa đảo với vùng biển.
- [ ] SHIP-09. Tích hợp điểm dừng/điểm câu với MAP và bàn giao vị trí cho FISHING qua public API; lưu thuyền đang chọn và trạng thái mở khóa qua hệ thống save chung.
- [ ] SHIP-10. Hoàn thiện chuyển động neo đậu, hiệu ứng nước/âm thanh và tối ưu Android.

## Điều kiện hoàn tất
- Có bến tàu cố định trên đảo BASE với các vị trí đậu được định danh.
- Thuyền xuất hiện đúng vị trí, đúng hướng và không xuyên/chồng lấn các công trình chính.
- Người chơi có thể chạm để xem và chọn thuyền hợp lệ.
- Joystick 360° điều khiển được hướng và tốc độ; thả joystick khiến thuyền giảm tốc/trôi tự nhiên.
- Camera bám theo thuyền; người chơi có thể rời bến, di chuyển tới khu vực câu và quay về neo đậu.
- Vị trí thuyền được bàn giao đúng qua API cho module FISHING; SHIP không sở hữu gameplay câu cá.
- Trạng thái chọn/sở hữu được quản lý bởi đúng module và lưu được.
- Không có phụ thuộc trực tiếp vào node tree hoặc dữ liệu nội bộ của module khác.

## Phụ thuộc và thứ tự triển khai
1. BASE cung cấp bến tàu và berth ID ổn định.
2. SHIP triển khai dữ liệu, scene thuyền và hiển thị thuyền tại berth.
3. SHIP triển khai điều khiển joystick 360° và camera bám theo; kiểm tra di chuyển độc lập trên biển.
4. SHIP bổ sung chọn thuyền; tích hợp PLAYER cho quyền sở hữu.
5. Kết nối vị trí/điểm câu với MAP và bàn giao phiên câu cho FISHING qua public API.
6. Tích hợp save và hoàn thiện cảm giác lái.

## Nhật ký
- Roadmap được tạo theo yêu cầu: đảo BASE có bến tàu để neo/đậu thuyền.
- Chủ dự án chốt điều khiển thuyền bằng joystick cảm ứng 360° tự do: hướng joystick quyết định hướng lái, độ đẩy quyết định ga; thả joystick giảm tốc có quán tính. Camera bám theo hướng di chuyển. Thuyền di chuyển tới khu vực để bắt đầu câu cá.
- Prototype SHIP đầu tiên đã được thêm: scene thuyền 3D công khai, joystick 360° từ INPUT, gia tốc, giảm tốc quán tính và API snapshot vị trí/hướng. Đã tích hợp scene thuyền vào MAP và luồng mở MAP/quay về BASE qua public scenes; chưa có berth ID, neo đậu tại bến, lên/xuống thuyền, dữ liệu sở hữu hoặc chọn thuyền. Checklist giữ [ ] cho tới khi chủ dự án kiểm tra trên Android.
- Điều chỉnh hệ trục joystick theo hướng nhìn camera tại thời điểm bắt đầu chạm; giữ hướng điều khiển ổn định trong một lần kéo dù camera xoay theo thuyền. Chưa xác nhận cảm giác lái trên Android.
- Bổ sung camera orbit cảm ứng cho SHIP; camera bám theo vị trí thuyền nhưng độc lập transform world-space, không kế thừa góc xoay thuyền/MAP. Đảo chiều vuốt dọc để vuốt lên ngẩng camera, vuốt xuống chúi camera. Chờ chủ dự án xác nhận trên Android.
