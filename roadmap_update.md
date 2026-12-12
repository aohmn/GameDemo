# ROADMAP_UPDATE — THUYỀN ĐẬU BẾN, LÊN/XUỐNG VÀ CÂU CÁ TRÊN BỜ

**Trạng thái:** Thiết kế đã chốt, chưa triển khai đầy đủ.  
**Mục tiêu:** Thuyền luôn có vị trí neo tại bến MARINA; người chơi chủ động lên/xuống thuyền bằng nút tương tác; câu cá được cả khi đứng trên bờ và khi ở trên thuyền.  
**Nền tảng:** Godot 4.8, Android landscape, touch-first.

## 1. Thiết kế đã chốt

- Thuyền của người chơi mặc định neo/đậu tại berth được chỉ định ở bến MARINA trên đảo BASE.
- Không để thuyền xuất hiện trôi nổi ngoài biển khi người chơi đang ở căn cứ.
- Khi PLAYER đi bộ đến gần thuyền đang neo, hiển thị nút **LÊN THUYỀN**.
- Chạm **LÊN THUYỀN** sẽ chuyển trạng thái từ BASE sang SHIP: đưa nhân vật đến vị trí lên thuyền an toàn trên boong, bàn giao quyền điều khiển và chuyển SHIP sang trạng thái onboard.
- Khi đang ở trên thuyền tại bến, hiển thị nút **XUỐNG THUYỀN**. Chạm nút sẽ đưa nhân vật về điểm xuống thuyền hợp lệ trên cầu cảng/đất liền và trả quyền điều khiển về BASE.
- Không cho phép xuống thuyền giữa biển. Khi thuyền chưa cập bến hoặc không có điểm xuống an toàn, không hiển thị/không chấp nhận thao tác xuống thuyền.
- Khi ở trên thuyền, người chơi tiếp tục có thể đi bộ trên boong và chuyển sang chế độ lái theo hệ thống SHIP hiện có.
- Người chơi có thể bắt đầu câu cá trực tiếp từ bờ tại các vị trí bờ câu cá hợp lệ của BASE, không bắt buộc phải lên thuyền.
- Người chơi cũng có thể bắt đầu câu cá trên thuyền như luồng hiện tại.
- Câu cá trên bờ và trên thuyền dùng chung gameplay FISHING: cùng vòng lặp cast, phao, dây, cá, tension, HUD, kết quả và dữ liệu trang bị ROD. Không tạo hai bộ gameplay câu cá riêng.
- Điểm xuất phát dây/phao và hướng quăng phải lấy từ người câu đang hoạt động: vị trí đầu cần trên tay và hướng mặt world-space. Không mặc định lấy từ mũi thuyền.
- Giữ nguyên camera và điều khiển camera hiện tại. Không tự ý thêm camera, gesture hoặc thay đổi thông số camera ngoài task được duyệt.

## 2. Hành vi mong muốn

### 2.1. Ở căn cứ và lên thuyền
1. Thuyền được hiển thị tại berth MARINA đã định danh và ở trạng thái neo.
2. PLAYER đi bộ trên đảo/cầu cảng bằng controller BASE.
3. Khi PLAYER đến gần đúng thuyền/berth có thể lên, UI hiển thị nút **LÊN THUYỀN**.
4. Khi người chơi chạm nút, BASE và SHIP thực hiện handoff qua public API; không truy cập node tree của nhau.
5. SHIP xác nhận boarding, đưa nhân vật đến vị trí đứng an toàn trên boong và chuyển sang trạng thái onboard.
6. Nút tương tác chuyển thành **XUỐNG THUYỀN** khi thuyền đang neo tại bến và có điểm xuống hợp lệ.

### 2.2. Ở trên thuyền
1. Người chơi có thể đi bộ trên boong trong vùng an toàn bằng joystick hiện tại.
2. Người chơi có thể chuyển sang lái thuyền theo chế độ DRIVE/WALK hiện có.
3. Khi thuyền rời bến, không cho phép disembark xuống biển.
4. Khi thuyền quay về và cập đúng berth, cho phép **XUỐNG THUYỀN**.
5. Khi xác nhận xuống thuyền, SHIP trả trạng thái điều khiển cho BASE; nhân vật xuất hiện trên điểm đất/cầu cảng an toàn.

### 2.3. Câu cá trên bờ
1. PLAYER đứng trên đất/cầu cảng tại vị trí câu cá hợp lệ.
2. UI hiển thị nút **CÂU CÁ** khi ở trong vùng tương tác của điểm câu; ẩn khi rời vùng hoặc không đủ điều kiện.
3. FISHING bắt đầu phiên câu bằng nguồn người câu trên bờ do BASE cung cấp qua hợp đồng public API.
4. Vị trí đầu cần và hướng mặt nhân vật được dùng làm origin/direction cho cast.
5. Kết thúc hoặc thoát phiên câu phải trả quyền điều khiển về BASE, không để joystick hoặc trạng thái nhân vật bị kẹt.

### 2.4. Câu cá trên thuyền
1. Khi người chơi đang onboard và ở chế độ đi bộ trên boong, có thể bắt đầu phiên câu như luồng câu cá hiện tại.
2. FISHING lấy đầu cần, hướng mặt và gửi tension qua public API của SHIP.
3. Cơ chế câu cá hiện tại được giữ nguyên; không làm hỏng khả năng câu cá trên thuyền đang có.

## 3. Phân chia quyền sở hữu module

### BASE — đảo, bờ câu cá và điểm lên/xuống trên đất
- Sở hữu địa hình, bờ biển, cầu cảng, điểm câu cá trên bờ và vị trí an toàn để PLAYER đứng.
- Cung cấp berth ID/điểm tiếp cận và điểm xuống thuyền trên đất qua public API.
- Quản lý controller đi bộ trên đảo và việc tạm dừng/khôi phục controller khi handoff.
- Hiển thị tương tác **LÊN THUYỀN**, **XUỐNG THUYỀN** và **CÂU CÁ** theo trạng thái/vùng tương tác nhận qua API.
- Không sở hữu thuyền, trạng thái onboard hoặc gameplay câu cá.
- Không truy cập node tree/implementation nội bộ SHIP hoặc FISHING.

### SHIP — thuyền, neo đậu và trạng thái onboard
- Sở hữu scene, vị trí, chuyển động, trạng thái neo đậu và trạng thái onboard/ashore của thuyền.
- Đặt thuyền mặc định tại berth MARINA do BASE định danh; không tự dựng bến hoặc địa hình.
- Sở hữu xác nhận/hủy boarding và disembark; chỉ xác nhận xuống thuyền khi có berth/điểm xuống hợp lệ.
- Khi onboard, sở hữu điều khiển đi bộ trên boong và điều khiển lái thuyền theo chế độ hiện có.
- Cung cấp public API lấy vị trí đầu cần trên tay nhân vật, hướng mặt world-space, nhận tension và pose câu cá.
- Không sở hữu gameplay câu cá hoặc logic địa hình BASE.

### FISHING — gameplay câu cá dùng chung nhiều nguồn người câu
- Tiếp tục sở hữu toàn bộ vòng lặp và mô phỏng câu cá.
- Tách phụ thuộc trực tiếp ShipVessel khỏi lõi phiên câu bằng một hợp đồng nguồn người câu công khai, đủ cung cấp:
  - trạng thái nguồn/cần câu sẵn sàng;
  - vị trí đầu cần world-space;
  - hướng mặt world-space;
  - nhận tension và phản hồi pose/animation nếu nguồn hỗ trợ.
- Hỗ trợ hai nguồn triển khai: nguồn trên thuyền do SHIP cung cấp và nguồn trên bờ do BASE cung cấp.
- Giữ tương thích luồng câu cá trên thuyền hiện tại trong suốt quá trình chuyển đổi.
- Giữ nguyên gameplay, HUD, vật lý, thông số cá và tương tác ROD; không nhân đôi hệ thống theo từng môi trường.
- Không phụ thuộc trực tiếp implementation hoặc node tree BASE/SHIP.

### PLAYER — hình ảnh nhân vật
- Tiếp tục sở hữu public visual scene và animation API của nhân vật.
- Không sở hữu CharacterBody3D, vị trí thế giới hoặc controller đi bộ trên đảo.
- Bổ sung pose/animation chỉ khi thiếu và theo task riêng; không tự thay đổi cấu trúc public visual scene.

### ROD — dữ liệu và hình ảnh trang bị
- Tiếp tục sở hữu dữ liệu, loadout, chỉ số và public RodAPI/RodVisual.
- Cả nguồn câu trên bờ và trên thuyền phải hiển thị cần đang trang bị gắn đúng vào tay nhân vật.
- FISHING tiếp tục lấy chỉ số trang bị qua RodAPI; không sao chép dữ liệu trang bị vào BASE hoặc SHIP.

## 4. Thứ tự triển khai đề xuất

Mỗi task Builder phải giới hạn trong một module; tích hợp liên module thực hiện bằng các task riêng theo public API. Không đánh dấu checklist hoàn thành trước khi chủ dự án xác nhận trên Android.

- [ ] **UPDATE-01 — SHIP:** Hoàn thiện trạng thái neo mặc định và spawn thuyền tại berth MARINA được BASE định danh.
- [ ] **UPDATE-02 — SHIP:** Hoàn thiện trạng thái sẵn sàng boarding/disembark và public API xác nhận chuyển trạng thái; giữ nguyên DRIVE/WALK.
- [ ] **UPDATE-03 — BASE:** Hoàn thiện điểm tiếp cận bến, vị trí xuống thuyền an toàn và tín hiệu/yêu cầu boarding qua public API.
- [ ] **UPDATE-04 — BASE:** Hoàn thiện UI nút **LÊN THUYỀN** theo khoảng cách và trạng thái thuyền.
- [ ] **UPDATE-05 — BASE + SHIP (tích hợp theo task riêng):** Kết nối handoff BASE ↔ SHIP; lên thuyền đặt nhân vật lên boong, xuống thuyền trả nhân vật về cầu cảng.
- [ ] **UPDATE-06 — FISHING:** Thiết kế và triển khai hợp đồng nguồn người câu độc lập với ShipVessel; giữ adapter/đường tương thích cho câu cá trên thuyền.
- [ ] **UPDATE-07 — BASE:** Cung cấp nguồn người câu trên bờ qua public API, gồm đầu cần, hướng mặt và phản hồi tension/pose cần thiết.
- [ ] **UPDATE-08 — BASE:** Bật tương tác **CÂU CÁ** tại các điểm bờ câu cá hợp lệ; quản lý bắt đầu/kết thúc phiên và trả quyền điều khiển.
- [ ] **UPDATE-09 — FISHING:** Kết nối nguồn người câu trên bờ với cùng gameplay hiện có; xác nhận không ảnh hưởng nguồn SHIP.
- [ ] **UPDATE-10 — ROD/PLAYER:** Chỉ bổ sung tích hợp hiển thị cần trên tay/pose nhân vật ở bờ nếu public visual hiện tại chưa đáp ứng; không tạo bản sao trang bị.
- [ ] **UPDATE-11 — TÍCH HỢP:** Rà soát lifecycle, chuyển trạng thái, hủy phiên, mất nguồn, rời vùng tương tác và các hợp đồng API BASE ↔ SHIP ↔ FISHING ↔ ROD/PLAYER.
- [ ] **UPDATE-12 — ANDROID:** Chủ dự án kiểm tra thuyền neo tại bến, lên/xuống thuyền, cấm xuống giữa biển, đi bộ/lái thuyền, câu cá trên bờ và câu cá trên thuyền.

## 5. Hợp đồng tích hợp bắt buộc

- Tuân thủ ARCHITECTURE.md: giao tiếp liên module qua public API, public signals, EventBus hoặc ID/snapshot; không truy cập node tree/implementation module khác.
- BASE sở hữu bến, điểm đứng trên đất, bờ câu cá và controller đi bộ trên đảo.
- SHIP sở hữu thuyền, berth đang chiếm, trạng thái onboard/ashore và chuyển động trên nước.
- FISHING sở hữu phiên câu và gameplay; không để FISHING phụ thuộc cứng vào ShipVessel.
- ROD sở hữu dữ liệu/trang bị; PLAYER sở hữu hình ảnh nhân vật.
- Payload signal chỉ dùng ID, primitive, enum hoặc snapshot bất biến; không truyền Node reference.
- Nguồn người câu phải cung cấp dữ liệu world-space nhất quán. Hướng forward của PlayerVisual là local -Z; adapter chịu trách nhiệm chuyển sang world-space và chuẩn hóa trước khi FISHING sử dụng.
- Khi đổi nguồn câu hoặc kết thúc phiên, phải reset tension về 0 và giải phóng trạng thái/đầu vào đang giữ.
- Không cho phép xuống thuyền khi đang ở ngoài vùng cập bến hợp lệ.
- Không tạo dependency vòng BASE ↔ SHIP ↔ FISHING.
- Không thay đổi camera hiện tại, cân bằng cá, HP, tension, thời lượng đấu hoặc phần thưởng trong roadmap này.

## 6. Ngoài phạm vi

- Không thêm bơi/lặn hoặc cho PLAYER đi trên mặt nước.
- Không cho phép xuống thuyền giữa biển.
- Không tạo hệ thống câu cá riêng cho bờ và thuyền.
- Không thay đổi vật lý lái thuyền, camera hoặc joystick hiện tại nếu không có task riêng.
- Không thêm camera góc nhìn thứ nhất, camera sau lưng, camera orbit hoặc gesture mới.
- Không thay đổi cân bằng loài cá, trang bị, kinh tế hoặc tiến trình.
- Không đánh dấu checklist hoàn thành chỉ vì code đã được tạo; chỉ xác nhận sau khi chủ dự án kiểm tra Android.

## 7. Điều kiện hoàn tất

- Thuyền mặc định neo đúng berth tại bến MARINA.
- Đến gần thuyền tại bến có nút **LÊN THUYỀN**; chạm nút đưa nhân vật lên boong và chuyển quyền điều khiển sang SHIP.
- Khi thuyền cập bến, có nút **XUỐNG THUYỀN**; chạm nút đưa nhân vật về điểm đất an toàn và trả quyền điều khiển về BASE.
- Không thể xuống thuyền giữa biển hoặc tại vị trí không an toàn.
- Người chơi có thể câu cá từ bờ tại điểm câu hợp lệ mà không cần lên thuyền.
- Người chơi vẫn câu cá được trên thuyền bằng gameplay hiện tại.
- Hai môi trường dùng chung một hệ thống FISHING, RodAPI và dữ liệu cá.
- Không mất input, mắc kẹt trạng thái onboard/ashore hoặc để tension khác 0 sau khi kết thúc/chuyển nguồn.
- Mọi checklist chỉ được đánh dấu hoàn thành sau xác nhận Android.

## Nhật ký quyết định

- Chủ dự án chốt: thuyền neo/đậu tại bến MARINA.
- Chủ dự án chốt: có nút **LÊN THUYỀN** và **XUỐNG THUYỀN**.
- Chủ dự án chốt: câu cá được cả trên thuyền và trên bờ.
- Chủ dự án chốt: câu cá trên bờ và trên thuyền dùng chung gameplay FISHING; khác nhau ở nguồn cung cấp vị trí/hướng người câu.
- Thiết kế cũ về đi bộ trên boong, giữ hướng mặt khi dừng và quăng theo hướng mặt nhân vật tiếp tục được giữ trong phạm vi SHIP/FISHING.
- Tiến độ UPDATE-01 (SHIP): thêm public API neo theo berth ID và transform do BASE cung cấp; SHIP khóa chuyển động DRIVE khi neo và có API nhả neo. Chưa tích hợp caller BASE nên chưa đạt spawn tại bến; UPDATE-01 tiếp tục ở trạng thái chưa hoàn tất.


- Tiến độ UPDATE-04 (BASE): UI `RA KHƠI`/`LÊN THUYỀN` lấy vùng tương tác và điểm cầu cảng từ BaseAPI thay vì tự tính bằng tọa độ hardcode; thao tác nút gọi `BaseAPI.request_boarding()`. Chưa nối consumer SHIP và chưa xác nhận Android; UPDATE-04 chưa đánh dấu hoàn tất.


- Tích hợp GameRoot: project khởi chạy qua `scenes/game_root.tscn`; GameRoot nạp public scene BASE/SHIP, neo thuyền theo berth BASE, nối boarding/disembark và chuyển quyền camera/điều khiển qua public API. Chưa xác nhận luồng MAP quay về GameRoot và chưa kiểm tra Android; UPDATE-05 chưa hoàn tất.


- Tiến độ UPDATE-06 (FISHING): thêm hợp đồng public `FishingAnglerSource` cho trạng thái sẵn sàng, đầu cần world-space, hướng mặt, tension và hook pose/animation; thêm `ShipFishingAnglerSource` adapter chỉ gọi public ShipVessel API. FishingSession nhận source qua `setup_with_source()`, giữ `setup(boat)` để tương thích; core đổi tên anchor từ boat sang source position. Chưa kiểm tra Android và chưa có adapter BASE; UPDATE-06 chưa đánh dấu hoàn tất.
