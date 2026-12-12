# ROADMAP_BASE — ĐẢO CĂN CỨ

**Tầm nhìn:** Một hòn đảo tự nhiên giữa đại dương, là căn cứ cố định và trung tâm tiện ích của người chơi. BASE không còn mang hình dáng tàu.

**Phạm vi BASE sở hữu:**
- Địa hình tự nhiên, bờ biển, bãi cát, vách đá, lối đi và khu vực ngoài trời trên đảo.
- Bố trí, hình ảnh và tương tác tại các tiện ích ngoài trời trên đảo.
- Không sở hữu bản đồ/ngư trường, kinh tế người chơi hoặc dữ liệu bộ sưu tập.

**Quy tắc di chuyển bắt buộc:**
- PLAYER chỉ đi bộ trên đất, cỏ, cát, lối đi và cầu cảng có collision.
- PLAYER không được đi/bơi trên mặt nước; ranh giới đất-nước phải chặn PLAYER bằng địa hình/collision.
- Mặt nước chỉ dành cho thuyền thuộc SHIP di chuyển. Không tạo đường đi hoặc mặt sàn cho PLAYER trên nước.
- PLAYER lên/xuống thuyền tại bến qua tương tác; BASE cung cấp bến, SHIP sở hữu thuyền và logic điều khiển.
- Không có bơi/lặn cho PLAYER, trừ khi chủ dự án đổi yêu cầu.

**Ranh giới module:**
- **BASE:** địa hình đảo, không gian ngoài trời, khu chức năng, bến và ranh giới đất-nước ngăn PLAYER.
- **INPUT:** cung cấp joystick cảm ứng qua public scene/API; BASE chỉ nhận vector để điều khiển nhân vật.
- **SHIP:** sở hữu thuyền, trạng thái lên/xuống thuyền và chuyển động phương tiện trên mặt nước.
- **MAP:** bản đồ đại dương, vùng biển, ngư trường và lựa chọn điểm câu. Không điều khiển di chuyển hòn đảo.
- **PLAYER:** tiền tệ, cấp độ, tiến trình, cửa hàng, chi phí nâng cấp và hình ảnh nhân vật chính (`res://modules/player/api/player_visual.tscn`).
- **COLLECTION:** dữ liệu cá đã bắt và bộ sưu tập; BASE chỉ trình bày dữ liệu qua API công khai.
- BASE không đọc implementation hoặc node tree nội bộ của module khác; tích hợp qua public API/signals theo kiến trúc chung.

## Checklist

- [ ] BASE-01. Thiết kế tổng thể hòn đảo tự nhiên, địa hình, bờ biển và phân khu chức năng.
- [ ] BASE-02. Xây địa hình đảo, bãi biển, đường đi và mặt bằng đi bộ một tầng; không xây tầng trên hoặc mái.
- [ ] BASE-03. Xây khu điều phối ngoài trời với tiện ích xem bản đồ và chọn ngư trường; không có điều khiển di chuyển đảo.
- [ ] BASE-04. Xây không gian đi bộ, camera khám phá và tương tác chạm với tiện ích.
- [ ] BASE-05. Xây bờ câu cá, điểm đứng câu và giao diện bắt đầu phiên câu.
- [ ] BASE-06. Xây thủy cung trưng bày cá, kết nối dữ liệu từ COLLECTION qua API.
- [ ] BASE-07. Xây xưởng trang bị, hiển thị và truy cập chức năng nâng cấp thiết bị qua PLAYER/ROD.
- [ ] BASE-08. Xây khu sinh hoạt, hồ sơ, nhiệm vụ và cửa hàng; lấy dữ liệu từ module sở hữu tương ứng.
- [ ] BASE-09. Xây các khu tiện ích và trang trí ngoài trời; không thêm hệ thống nhiên liệu hoặc sinh tồn.
- [ ] BASE-10. Tích hợp các tiện ích BASE với MAP, PLAYER, COLLECTION và hệ thống lưu theo public API; không sở hữu dữ liệu nghiệp vụ của module khác.
- [ ] BASE-11. Hoàn thiện ánh sáng, âm thanh, hiệu ứng môi trường và tối ưu trên Android.

## Điều kiện hoàn tất

- Hòn đảo có địa hình tự nhiên, đứng cố định giữa đại dương; không có hình dáng tàu.
- PLAYER chỉ đi bộ trên bề mặt đất/cầu cảng có collision và bị chặn tại mép nước; không thể đi/bơi trên biển.
- Chỉ thuyền thuộc SHIP di chuyển trên mặt nước; lên/xuống thuyền tại bến qua tương tác.
- Người chơi có thể đi bộ và truy cập các khu tiện ích đã triển khai.
- Các tiện ích hiển thị/điều khiển đúng dữ liệu qua API của module sở hữu.
- Không có cơ chế di chuyển đảo tàu, sinh tồn, thu gom tài nguyên hoặc chế tạo để sống.

## Nhật ký

- Làm mới vùng nước ven đảo: thêm đáy biển procedural chuyển màu từ cát nông sang xanh lục lam và xanh sâu, cụm đá ngầm/cỏ biển, tăng cụm cây tán rộng trên đảo; shader nước xanh ngọc có độ trong cao ở vùng gần bờ và giảm dần ở vùng sâu. Chờ chủ dự án kiểm tra hình ảnh, độ trong và hiệu năng trên Android; không đánh dấu checklist khi chưa xác nhận.

- Đã mở rộng `base_island_overview.tscn`: đảo tự nhiên, bờ cát/vách đá, lối đi và bốn khu tiện ích; bổ sung cầu dẫn có collision xuống bến MARINA với ba vị trí neo trực quan, đèn bến, console cho các khu chức năng, ghế khu sinh hoạt và sàn câu cá FISHING PIER. Các hạng mục checklist vẫn chờ chủ dự án kiểm tra trên Android; berth ID/API và tương tác gameplay chưa được triển khai.
- Chuyển joystick đi bộ sang scene công khai của INPUT; BASE chỉ nhận tín hiệu vector từ component dùng chung. Chưa xác nhận trên Android.
- Thay địa hình trụ và các khối cầu trang trí không đạt yêu cầu bằng mesh địa hình tam giác procedural: mặt đảo phẳng để đi bộ, sườn cát chuyển tiếp, vách đá nhiều lớp và chân đảo chìm; giữ nguyên bố cục tiện ích, bến và sàn câu cá. Chưa xác nhận hình ảnh/collision trên Android.
- Làm lại đường bờ thành 8 vòng địa hình bất quy tắc: thảm cỏ, đất lộ thiên, cát khô, cát ướt, vách đá và chân đá chìm; tăng số mặt tam giác và chuyển màu biển sang xanh teal sáng hơn. Giữ mặt đỉnh phẳng và collision hiện tại. Chờ chủ dự án xác nhận hình ảnh trên Android.
- Ảnh Android cho thấy phần mặt địa hình giữa đảo không hiển thị, trong khi các dải bờ vẫn xuất hiện. Tắt back-face culling trên vật liệu địa hình để kiểm tra/fix khả năng mặt tam giác bị loại theo hướng winding; chưa xác nhận sau sửa trên Android.
- Chủ dự án chốt quy tắc di chuyển: PLAYER chỉ đi trên đất/cỏ/cát/lối đi/cầu cảng có collision; không được đi hoặc bơi trên nước. Chỉ thuyền thuộc SHIP được di chuyển trên mặt nước. BASE chịu trách nhiệm ranh giới collision đất-nước và bến tiếp cận; SHIP sở hữu điều khiển thuyền và lên/xuống thuyền. Đây là ràng buộc thiết kế bắt buộc cho mọi task sau.

- Thêm nút `RA KHƠI` chỉ hiện khi PLAYER cách bến tối đa 8 m; nút mở public scene MAP. BASE có public scene để MAP quay về đảo. Thuyền hiện xuất hiện tại Bến Cảng của MAP, chưa có thuyền neo vật lý ở berth BASE hoặc berth ID. Chưa kiểm tra Android.
- Bổ sung camera orbit cho PLAYER trên đảo: vuốt nửa phải màn hình để xoay ngang/dọc, joystick nửa trái tiếp tục điều khiển di chuyển. Chờ chủ dự án xác nhận trên Android; BASE-04 vẫn chưa hoàn tất.
- Đảo chiều xử lý vuốt ngang camera (`camera_yaw -= drag.relative.x`) để camera quay theo hướng kéo tay; giữ nguyên trục vuốt dọc.
- Tách quyền sở hữu hình ảnh nhân vật chính sang PLAYER (`res://modules/player/api/player_visual.tscn`); BASE giữ `CharacterBody3D`, collision, vị trí, di chuyển và camera bám theo. Chưa kiểm tra trên Android.
- Thiết kế lại địa hình đảo BASE (Phần 1): tăng độ bất quy tắc tự nhiên của đường bờ biển (60 phân đoạn, nhiều tần số sóng), phân tầng rõ mặt cỏ phẳng đi bộ (`y = 3.82`, bán kính tối thiểu `12.25` khớp `IslandPhysics`), sườn đất/đá chuyển tiếp, bãi cát sáng rộng, cát ướt ngang mực nước (`y ~ -3.95`) và nền đá ngập nước (`y = -4.85` đến `-6.4`). Giữ nguyên collision, bến, sàn câu cá và các khu chức năng. Chưa kiểm tra trên Android.

- Bổ sung public berth contract cho MARINA berth 02: marker neo thuyền world-space (tọa độ `(29, -4.2, 4.7)`, hướng `90°`), marker điểm xuống an toàn trên cầu cảng `(29, -3.35, 0)`, kiểm tra vùng tương tác 8 m và xác thực yêu cầu boarding trước khi phát signal. BASE chỉ cung cấp dữ liệu/điểm tiếp cận; SHIP vẫn sở hữu trạng thái thuyền. Chờ tích hợp SHIP và xác nhận trên Android.

- Hoàn thiện UI tương tác berth phía BASE: nút `RA KHƠI` và `LÊN THUYỀN` dùng `BaseAPI.is_player_near_berth()` để xác định vùng hiển thị; thao tác boarding lấy điểm an toàn từ `BaseAPI` và gọi `request_boarding()`, bỏ tọa độ kiểm tra hardcode trong UI. Chờ kết nối signal với SHIP và kiểm tra Android.

- Bổ sung API bàn giao camera cho tích hợp BASE ↔ SHIP: `BaseAPI.set_player_camera_active(bool)` gọi public controller API để bật/tắt `FollowCamera.current`; không thay đổi quyền sở hữu camera hoặc logic của SHIP. Chờ GameRoot kết nối luồng boarding/disembark và kiểm tra trên Android.

- Thêm public composition scene `base_root.tscn` và `BaseIslandRoot.get_public_api()` để GameRoot lấy facade BASE qua hợp đồng công khai; `BaseAPI` ghi nhận trạng thái handoff và ẩn tương tác bến khi người chơi đang ở trên thuyền. Chờ tích hợp GameRoot và kiểm tra Android.

- UPDATE-07 (BASE, prerequisite): thêm `BasePlayerFishingBridge` trong scene `PlayerCharacter` và adapter `BaseFishingAnglerSource` triển khai hợp đồng `FishingAnglerSource`. `BaseAPI.create_fishing_angler_source()` tạo nguồn câu bờ; adapter cung cấp vị trí `RodGripMarker` world-space, hướng mặt world-space và chuyển tiếp tension/pose/charge/look/one-shot qua public methods của `PlayerVisual`. Nguồn báo unavailable khi PLAYER đang handoff. Chưa kết nối luồng bắt đầu/kết thúc phiên câu và chưa kiểm tra Android; UPDATE-07 chưa hoàn tất.
