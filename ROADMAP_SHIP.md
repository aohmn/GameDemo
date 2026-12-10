# ROADMAP_SHIP — THUYỀN VÀ BẾN ĐẬU

**Tầm nhìn:** Người chơi có thuyền riêng và có thể neo/đậu thuyền tại bến tàu của hòn đảo BASE. Bến tàu là công trình cố định gắn với đảo; thuyền là phương tiện độc lập, không biến BASE thành tàu.

## Phạm vi SHIP sở hữu
- Dữ liệu thuyền: ID, tên, loại, thông số và trạng thái sở hữu/mở khóa.
- Scene, hình dáng 3D, chuyển động trình diễn và trạng thái neo đậu của thuyền.
- Chọn thuyền đang sử dụng và yêu cầu xuất phát/quay về bến qua API công khai.
- Quản lý vị trí đậu theo berth ID do BASE cung cấp; không tự xây địa hình hoặc bến tàu.

## Ranh giới module
- **BASE:** xây bến tàu cố định trên đảo, lối đi ra bến, vùng đậu và các berth ID ổn định.
- **SHIP:** sở hữu dữ liệu, scene, trạng thái, lựa chọn và vòng đời thuyền.
- **MAP:** sở hữu vùng biển/ngư trường và lựa chọn điểm câu; SHIP chỉ yêu cầu di chuyển tới ID điểm đến qua hợp đồng công khai khi được tích hợp.
- **PLAYER:** sở hữu tiền và tiến trình mở khóa; SHIP không tự quản lý tiền.
- Các module giao tiếp qua public API/signals/ID; không truy cập node tree hoặc implementation nội bộ của nhau.

## Nguyên tắc thiết kế
- Thuyền đậu tại bến, không đặt rải rác trên đảo hoặc trên lối đi bộ.
- Bến tàu nằm sát mép nước, có cầu tàu/lối lên xuống và nhiều vị trí neo đậu có thể mở rộng.
- Thuyền hiển thị rõ từ khu vực đảo; kích thước, hướng mũi thuyền và khoảng cách giữa các berth phải tránh chồng lấn.
- Ưu tiên placeholder 3D procedural trước; không dùng asset ngoài không rõ quyền.
- Thiết kế touch-first cho Android; tương tác có vùng chạm lớn.
- Không triển khai multiplayer, giao dịch thuyền hoặc mô phỏng hàng hải phức tạp nếu chưa được giao riêng.

## Checklist

- [ ] SHIP-01. Chốt danh sách loại thuyền ban đầu, kích thước tương đối và vai trò từng loại.
- [ ] SHIP-02. Định nghĩa public API và dữ liệu thuyền: ID, trạng thái sở hữu, thuyền đang chọn.
- [ ] SHIP-03. Tạo scene thuyền 3D placeholder có thân, boong, cabin/phụ kiện cơ bản và collision phù hợp.
- [ ] SHIP-04. Tích hợp berth ID từ BASE; hiển thị một thuyền neo đậu đúng vị trí và hướng tại bến.
- [ ] SHIP-05. Hỗ trợ nhiều vị trí đậu, bố trí thuyền không chồng lấn và trạng thái bến trống/đã chiếm.
- [ ] SHIP-06. Tạo tương tác chạm tại bến để xem thông tin và chọn thuyền.
- [ ] SHIP-07. Tích hợp trạng thái thuyền đang sử dụng với PLAYER qua public API để kiểm tra quyền sở hữu/mở khóa.
- [ ] SHIP-08. Thực hiện luồng rời bến và quay về bến; chỉ kết nối MAP khi hợp đồng điều hướng được xác định.
- [ ] SHIP-09. Lưu và khôi phục thuyền đang chọn cùng trạng thái mở khóa qua hệ thống save chung.
- [ ] SHIP-10. Hoàn thiện chuyển động neo đậu nhẹ, hiệu ứng nước/âm thanh và tối ưu Android.

## Điều kiện hoàn tất
- Có bến tàu cố định trên đảo BASE với các vị trí đậu được định danh.
- Thuyền xuất hiện đúng vị trí, đúng hướng và không xuyên/chồng lấn các công trình chính.
- Người chơi có thể chạm để xem và chọn thuyền hợp lệ.
- Trạng thái chọn/sở hữu được quản lý bởi đúng module và lưu được.
- Luồng rời bến/quay về bến hoạt động khi được tích hợp với MAP.
- Không có phụ thuộc trực tiếp vào node tree hoặc dữ liệu nội bộ của module khác.

## Phụ thuộc và thứ tự triển khai
1. BASE cung cấp bến tàu và berth ID ổn định.
2. SHIP triển khai dữ liệu, scene thuyền và hiển thị thuyền tại berth.
3. SHIP bổ sung chọn thuyền; tích hợp PLAYER cho quyền sở hữu.
4. Sau cùng mới nối luồng rời bến/quay về với MAP và save.

## Nhật ký
- Roadmap được tạo theo yêu cầu: đảo BASE có bến tàu để neo/đậu thuyền.
- Chưa có hạng mục nào được triển khai hoặc xác nhận trên Android.
